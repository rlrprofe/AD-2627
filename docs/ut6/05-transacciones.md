# 6.5. Transacciones

!!! abstract "Al terminar este apartado sabrás"
    Agrupar varias operaciones en una transacción con JDBC, confirmar o deshacer los cambios, rechazar operaciones que incumplen las reglas del negocio y evitar errores cuando varios usuarios modifican los mismos datos a la vez. Criterio **RA4 g)**.

!!! example "Descarga para este apartado"
    - [`jdbc-transacciones` (ZIP)](../descargas/ut6/05-transacciones/jdbc-transacciones.zip): proyecto Maven con las demostraciones y el servicio de préstamos

Prestar un libro de la biblioteca no es una sola operación. Hay que **registrar el préstamo** y **descontar un ejemplar**. Si el programa registra el préstamo y falla antes de descontar, los datos quedan incoherentes: hay un libro prestado que sigue contando como disponible. Las **transacciones** existen para impedirlo.

## 1. Qué es una transacción

Una **transacción** es un grupo de operaciones que la base de datos trata como una unidad indivisible: o se realizan **todas** o no se realiza **ninguna**. Se resume con las propiedades **ACID**:

| Propiedad | Significado | En el préstamo |
|---|---|---|
| **A**tomicidad | Todo o nada | O se registra el préstamo y se descuenta el ejemplar, o ninguna de las dos cosas |
| **C**onsistencia | Los datos siempre cumplen las reglas | Nunca hay ejemplares negativos |
| **A**islamiento (*isolation*) | Una transacción no ve los cambios a medias de otra | Dos socios que piden a la vez no se confunden |
| **D**urabilidad | Lo confirmado no se pierde | Tras confirmar, el préstamo sigue ahí aunque se apague el servidor |

Una transacción empieza, se hacen las operaciones y termina de una de dos formas: **`COMMIT`**, que confirma todos los cambios, o **`ROLLBACK`**, que los deshace todos.

![Una transacción termina con COMMIT o con ROLLBACK](img/transaccion.svg)

## 2. Transacciones en JDBC

Por defecto, una conexión JDBC trabaja en modo **autocommit**: cada orden SQL es su propia transacción y se confirma en cuanto se ejecuta. Para agrupar varias órdenes hay que desactivarlo, y entonces es el programa quien decide cuándo confirmar o deshacer:

| Método | Efecto |
|---|---|
| `conn.setAutoCommit(false)` | Empieza una transacción: los cambios quedan pendientes |
| `conn.commit()` | Confirma todos los cambios pendientes |
| `conn.rollback()` | Deshace todos los cambios pendientes |

El esquema que se repite en todos los métodos que usan transacciones es este:

```java
try (Connection conn = Conexion.abrir()) {
    conn.setAutoCommit(false);            // empieza la transacción
    try {
        // ... varias órdenes SQL ...
        conn.commit();                    // todo ha ido bien: se confirma
    } catch (Exception e) {
        conn.rollback();                  // algo ha fallado: se deshace todo
        throw e;                          // y se comunica el error
    }
}
```

La clave está en el `catch`: cualquier excepción provoca el `rollback`, y se vuelve a lanzar para que el llamante sepa que la operación no se ha hecho. **Nunca captures el error y sigas como si nada.**

## 3. Sin transacción y con transacción

Para ver la diferencia, el proyecto [`jdbc-transacciones` (ZIP)](../descargas/ut6/05-transacciones/jdbc-transacciones.zip) prueba la misma operación de dos maneras. Se presta el libro `L004`, que no tiene ejemplares (`ejemplares = 0`). El `INSERT` del préstamo funcionará, pero el `UPDATE` que descuenta un ejemplar fallará, porque dejaría `-1` y la tabla tiene la restricción `CHECK (ejemplares >= 0)`.

**Sin transacción** (modo autocommit), cada orden se confirma sola. Cuando el `UPDATE` falla, el `INSERT` ya está guardado:

```text
== 3. Sin transacción: el fallo deja datos incoherentes ==
La base de datos rechaza el descuento (SQLState 23514)
Préstamos antes: 5 · después: 6  <- se ha guardado un préstamo de un libro sin ejemplares
```

**Con transacción**, el fallo provoca el `rollback` y el `INSERT` se deshace:

```java
public static void prestar(int socioId, String codigo) throws SQLException {
    try (Connection conn = Conexion.abrir()) {
        conn.setAutoCommit(false);
        try {
            // INSERT INTO prestamos ...
            // UPDATE libros SET ejemplares = ejemplares - 1 ...
            conn.commit();
        } catch (SQLException e) {
            conn.rollback();                             // deshace también el INSERT
            throw e;
        }
    }
}
```

```text
== 4. Con transacción: el rollback lo deshace ==
La base de datos rechaza el descuento (SQLState 23514)
Préstamos antes: 5 · después: 5  <- el INSERT se ha deshecho
```

El `SQLState 23514` indica que se ha incumplido un `CHECK`. Fíjate en que la propia base de datos ha impedido el dato incorrecto. Pero sin transacción, la otra mitad de la operación se había guardado. Las restricciones de la tabla protegen cada fila; **solo la transacción protege el conjunto**.

!!! note "Los identificadores no se recuperan"
    Tras un `rollback`, el número que usó la secuencia del `id` no se reutiliza: el siguiente préstamo tendrá un identificador mayor y habrá un "hueco". Es el comportamiento normal de las columnas generadas, y no debes depender de que los `id` sean consecutivos.

## 4. Reglas de negocio

Las condiciones propias de la aplicación (un socio sancionado no puede pedir libros) se comprueban **dentro de la transacción**, antes de modificar nada. Cuando una no se cumple, el servicio lanza una excepción propia, `PrestamoRechazadoException`, y la transacción se deshace. Es un tipo de error distinto de `SQLException`: no es un fallo técnico, sino una petición que no se puede atender.

```java
public int prestar(int socioId, String codigo) throws SQLException, PrestamoRechazadoException {
    try (Connection conn = Conexion.abrir()) {
        conn.setAutoCommit(false);
        try {
            int id = prestar(conn, socioId, codigo);   // comprueba las reglas y modifica
            conn.commit();
            return id;
        } catch (Exception e) {
            conn.rollback();
            throw e;
        }
    }
}
```

El orden de las comprobaciones es: el socio existe y está activo, el libro existe, quedan ejemplares. Solo después se inserta el préstamo y se descuenta el ejemplar. Este es el resultado de un préstamo correcto, su devolución y tres peticiones rechazadas:

```text
== 1. Un préstamo correcto y su devolución ==
Ejemplares de L006 antes: 4
Préstamo 6 concedido. Ejemplares ahora: 3
Préstamo devuelto. Ejemplares ahora: 4

== 2. Reglas de negocio: se rechaza y no cambia nada ==
Socio 3 pide L006 -> rechazado: El socio 3 está sancionado
Socio 1 pide L004 -> rechazado: No quedan ejemplares de L004
Socio 9 pide L006 -> rechazado: El socio 9 no existe
Préstamos antes: 5 · después: 5
```

El número del préstamo (`6`) depende de las ejecuciones anteriores. Observa también que la **devolución** es otra transacción: marca el préstamo como devuelto y suma el ejemplar, y ambas cosas se confirman o se deshacen juntas.

## 5. Acceso concurrente

Una aplicación real atiende a muchos usuarios a la vez. Aunque cada operación sea una transacción, hay un problema que las transacciones por sí solas no resuelven. Imagina que **dos socios piden a la vez el último ejemplar** de un libro:

1. El socio A lee que quedan 1 ejemplar.
2. El socio B lee que queda 1 ejemplar (A aún no ha descontado nada).
3. A registra su préstamo y escribe `ejemplares = 0`.
4. B registra su préstamo y escribe `ejemplares = 0`.

Los dos han actuado con datos correctos *en el momento en que los leyeron*, pero hay **dos préstamos para un único ejemplar**. Es un error de concurrencia, y es de los más difíciles de detectar, porque solo aparece cuando las peticiones coinciden en el tiempo.

El proyecto lo reproduce con dos hilos que piden a la vez el único ejemplar de `L003`, con una pausa artificial dentro de la transacción para que el solapamiento ocurra siempre. El resultado **sin bloqueo**:

```text
== 5. Dos socios piden a la vez el último ejemplar de L003 ==
Ejemplares de L003 al empezar: 1
Sin bloqueo: concedidos 2, rechazados 0 · préstamos de L003 sin devolver: 2 · ejemplares ahora: 0
```

Se han concedido dos préstamos, y el inventario dice `0`. Los datos son incoherentes aunque no ha fallado ninguna orden SQL.

![Sin bloqueo, dos clientes consiguen la última plaza; con FOR UPDATE, el segundo espera](img/concurrencia-bloqueo.svg)

## 6. Solución: bloquear la fila

`SELECT ... FOR UPDATE` lee la fila y la **bloquea** hasta que termine la transacción. Cualquier otra transacción que intente leer esa fila con `FOR UPDATE` (o modificarla) **espera** a que se libere. Así, el segundo socio no lee hasta que el primero haya terminado, y ve el valor ya actualizado:

```java
private static final String SQL_LIBRO_BLOQUEADO =
        "SELECT ejemplares FROM libros WHERE codigo = ? FOR UPDATE";
```

El servicio de préstamos lee los ejemplares con esa consulta y, a continuación, hace el `INSERT` y el `UPDATE`. Con el bloqueo, el resultado es el correcto:

```text
Con FOR UPDATE: concedidos 1, rechazados 1 · préstamos de L003 sin devolver: 1 · ejemplares ahora: 0
```

Se concede un préstamo y el otro se rechaza, porque cuando el segundo socio lee, ya no quedan ejemplares. El bloqueo se libera solo con el `commit` o el `rollback`, por lo que **la transacción debe ser lo más corta posible**: cuanto más dura, más tiempo esperan los demás.

Hay otras técnicas que resuelven el mismo problema. Una es hacer la comprobación y la modificación en una sola orden atómica:

```sql
UPDATE libros SET ejemplares = ejemplares - 1 WHERE codigo = ? AND ejemplares > 0;
```

Si `executeUpdate` devuelve `1`, se ha conseguido el ejemplar; si devuelve `0`, no quedaban. Otra es subir el **nivel de aislamiento** de la transacción (`SERIALIZABLE`), con lo que PostgreSQL detecta los conflictos y obliga a repetir una de las transacciones. El nivel que usa PostgreSQL por defecto, `READ COMMITTED`, es suficiente para los ejemplos de este curso.

## 7. Buenas prácticas

Estas pautas se aplican en cualquier proyecto de empresa:

- Una transacción debe ser **corta**: no esperes datos del usuario ni hagas llamadas lentas mientras está abierta.
- Las comprobaciones de las reglas del negocio van **dentro** de la transacción, antes de modificar nada.
- Cada operación abre su transacción en una **conexión propia**: nunca compartas una conexión con transacción entre hilos.
- Siempre `rollback` si hay error y **comunica el fallo** al llamante.
- Cuando dos transacciones bloquean filas en orden contrario pueden quedarse esperándose mutuamente (*deadlock*). PostgreSQL lo detecta y cancela una de ellas con un error. La prevención más sencilla es bloquear siempre en el mismo orden.

## 8. Ejecutar el proyecto

Descarga [`jdbc-transacciones` (ZIP)](../descargas/ut6/05-transacciones/jdbc-transacciones.zip) y ejecútalo con `mvn -q clean compile exec:java`. Al terminar **restaura los datos** que ha modificado, así que se puede repetir. Los cinco bloques de salida corresponden a las secciones de este apartado.

## 9. Laboratorio

Los errores de concurrencia solo se entienden provocándolos. Trabaja sobre [`jdbc-transacciones` (ZIP)](../descargas/ut6/05-transacciones/jdbc-transacciones.zip).

1. Ejecuta el proyecto y localiza el `commit` y el `rollback` en el código de cada bloque.
2. Escribe tu predicción antes de ejecutar: ¿cuántos préstamos habrá tras el bloque 3? ¿Y tras el bloque 4?
3. En `PrestamoService`, quita ` FOR UPDATE` de la consulta y ejecuta. ¿Qué cambia en el último bloque?
4. Abre dos terminales con `psql`. En la primera, `BEGIN; SELECT * FROM libros WHERE codigo = 'L003' FOR UPDATE;` En la segunda, ejecuta lo mismo. ¿Qué ocurre? Termina la primera con `COMMIT;` y observa la segunda.

## 10. Comprueba lo aprendido

1. ¿Qué significa que una transacción sea atómica? Pon un ejemplo distinto del de los libros.
2. ¿Qué hace `setAutoCommit(false)` y qué ocurre si olvidas llamar a `commit`?
3. ¿Por qué no basta con la restricción `CHECK (ejemplares >= 0)` para proteger el préstamo?
4. Explica con tus palabras qué hace `FOR UPDATE` y qué ocurre con la segunda transacción.
5. ¿Por qué una transacción larga es un problema en una aplicación con muchos usuarios?

## Práctica guiada

Descarga **[Práctica: reservas de clases con transacciones (ZIP)](../descargas/ut6/practicas/practica-04-transacciones.zip)**. Incluye el enunciado en PDF y el proyecto de partida.
