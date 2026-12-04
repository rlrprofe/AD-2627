# 4.3. Clases persistentes y estados

!!! abstract "Al terminar este apartado sabrás"
    - Qué es una clase persistente y qué es el contexto de persistencia.
    - Reconocer los estados de una entidad y predecir qué SQL se ejecutará.
    - Evitar los dos errores clásicos: cambios que no se guardan y `LazyInitializationException`.

**Descargas:** [proyecto `jpa-hibernate-estados-demo`](../descargas/ut4/03-estados/jpa-hibernate-estados-demo-Java21.zip)

En este apartado usamos **Jakarta Persistence** (`EntityManager`). Con `Session` los estados significan lo mismo.

## La pregunta de este apartado

En los ejemplos anteriores a veces bastaba cambiar un atributo para que la base de datos se actualizara, y otras veces no. La explicación está en la **relación entre cada objeto y Hibernate**, que cambia con el tiempo. Vamos a seguir esa vida del objeto: primero quién lo vigila, después sus estados y, por último, los problemas que aparecen cuando deja de estar vigilado.

## 1. Clase normal y clase persistente

Para hablar de estados, antes hay que saber qué objetos pueden tenerlos.

Una **clase persistente** es una clase Java que el ORM sabe guardar y recuperar, porque tiene un **mapeo** (anotaciones o `hbm.xml`).

```java
Cliente c = new Cliente("Ana", "ana@demo.es");  // solo en memoria
em.persist(c);                                  // ahora el ORM la gestiona
```

!!! warning "Error conceptual típico"
    "He creado el objeto, ¿por qué no está en la base de datos?" Porque **crear un objeto no es persistirlo**.

## 2. El contexto de persistencia

Que una clase sea persistente no significa que todos sus objetos estén controlados. Solo lo están los que se encuentran en un lugar concreto.

Es el espacio de memoria en el que el `EntityManager` guarda las entidades que está **vigilando**. De ellas recuerda cómo estaban y detecta qué cambia.

!!! tip "Analogía"
    Es como un documento compartido abierto: lo que cambias mientras está abierto y se confirma, queda. Una copia descargada ya no se sincroniza.

## 3. Los estados

Según esté o no en ese contexto, y tenga o no fila en la base de datos, un objeto se encuentra en una de cuatro situaciones. El diagrama muestra qué operación provoca cada paso; después los recorremos uno a uno con el mismo `Cliente`.

```mermaid
stateDiagram-v2
    [*] --> Transient : new
    Transient --> Managed : persist()
    [*] --> Managed : find() o consulta
    Managed --> Detached : close(), detach(), clear()
    Detached --> Managed : merge()
    Managed --> Removed : remove()
    Removed --> [*] : commit
```

| Estado | ¿Lo vigila el ORM? | ¿Tiene fila en la BD? | ¿Se guardan los cambios? |
|---|---|---|---|
| **Transient** (nuevo) | No | No | No |
| **Managed** (gestionado) | Sí | Sí, o la tendrá al confirmar | Sí, al confirmar |
| **Detached** (separado) | No | Sí | No |
| **Removed** (eliminado) | Sí | Hasta que se confirma | Se borra |

!!! note
    `merge` no es un estado: es la **operación** que lleva los datos de un objeto separado a uno gestionado.

### 3.1. Transient

```java
Cliente c = new Cliente("Ana", "ana@demo.es");
c.setNombre("Ana García");   // no hay SQL
```

### 3.2. De transient a managed

```java
tx.begin();
em.persist(c);
System.out.println(c.getId());  // con IDENTITY ya tiene valor
tx.commit();
```

!!! info "¿Cuándo se ejecuta el INSERT?"
    Depende de cómo se genere el id. Con `IDENTITY` (MySQL) se ejecuta **al hacer `persist`**, porque la base de datos debe dar el id. Con otras estrategias puede retrasarse hasta el `commit`. En ambos casos, solo queda confirmado con el `commit`.

### 3.3. Managed y *dirty checking*

```java
tx.begin();
Cliente c = em.find(Cliente.class, 1L);   // SELECT: queda gestionado
c.setEmail("nuevo@demo.es");              // no llamamos a ningún update
tx.commit();                              // Hibernate genera el UPDATE
```

El ORM compara el objeto con la copia que guardó al cargarlo. Si ha cambiado, genera el `UPDATE`. Es una de las grandes diferencias con JDBC.

**Sin transacción confirmada no hay cambio:**

```java
Cliente c = em.find(Cliente.class, 1L);
c.setNombre("Nombre nuevo");
em.close();                // no hay UPDATE
```

### 3.4. Detached

```java
Cliente c = em.find(Cliente.class, 1L);
em.close();                               // c pasa a detached
c.setNombre("Cambio fuera de contexto");  // el ORM no se entera
```

### 3.5. Volver a gestionar: `merge`

```java
EntityManager em = JPAUtil.getEmf().createEntityManager();
em.getTransaction().begin();
Cliente gestionado = em.merge(c);   // c SIGUE detached
em.getTransaction().commit();
em.close();
```

!!! danger "Regla de oro"
    Después de `merge`, usa **el objeto que devuelve**, no el original.

### 3.6. Removed

```java
tx.begin();
Cliente c = em.find(Cliente.class, id);  // remove exige una entidad gestionada
em.remove(c);
tx.commit();                             // DELETE confirmado
```

## 4. El problema clásico: carga diferida

Ya sabes que un objeto separado no guarda cambios. Tiene además otra limitación, que es probablemente el error que más verás: tampoco puede ir a buscar datos que le faltan.

Una relación **LAZY** no se carga hasta que se usa, y para cargarla hace falta el contexto abierto.

```java
Cliente c = em.find(Cliente.class, id);
em.close();
c.getPedidos().size();   // LazyInitializationException
```

Soluciones, de más a menos recomendable:

1. Pedir los datos en la consulta con `JOIN FETCH`:

    ```java
    em.createQuery("SELECT c FROM Cliente c LEFT JOIN FETCH c.pedidos WHERE c.id = :id", Cliente.class)
      .setParameter("id", id)
      .getSingleResult();
    ```

2. Acceder a la colección **antes** de cerrar el `EntityManager`.
3. Cambiar a `EAGER`: funciona, pero carga datos aunque no se necesiten. No es la solución por defecto.

## 5. ¿Qué pasa si...? (haz tu apuesta antes de abrir)

Comprueba que puedes predecir el comportamiento sin ejecutar nada. Esa es la habilidad que se busca.

??? question "A. `new Cliente()`, `setNombre()`, fin del programa"
    Nada en la base de datos: estaba *transient*.

??? question "B. `find()`, `setNombre()`, `commit()` sin llamar a ningún método de guardado"
    Se ejecuta un `UPDATE` por *dirty checking*.

??? question "C. `find()`, `close()`, `setNombre()`"
    No se guarda: estaba *detached*.

??? question "D. `Cliente x = em.merge(c); c.setNombre(\"Z\"); commit()`"
    El cambio a "Z" no se guarda: `c` sigue *detached*; el gestionado es `x`.

??? question "E. ¿Por qué no dejar un `EntityManager` abierto durante toda la aplicación de consola?"
    El contexto crece sin parar, se trabaja con datos que pueden estar desactualizados y, tras un error, queda en un estado poco fiable.

## 6. Laboratorio: `jpa-hibernate-estados-demo`

Ahora verifica tus predicciones con la consola delante.

!!! example "Descarga para este apartado"
    - [`jpa-hibernate-estados-demo` (ZIP)](../descargas/ut4/03-estados/jpa-hibernate-estados-demo-Java21.zip) — proyecto completo, con su script SQL

1. Crea la base de datos con `src/main/resources/demo_jpa_estados.sql`.
2. Pon tu contraseña de MySQL en `persistence.xml` (usuario `root`).
3. Ejecuta: `mvn clean compile exec:java`

!!! warning
    El proyecto usa **MySQL**, aunque su `README` hable de H2. Con `create-drop`, las tablas se borran al terminar: no lo apuntes a una base con datos.

El programa recorre seis escenarios. Antes de ejecutar cada uno, **anota qué SQL esperas** y compáralo con la consola.

| Escenario | Qué demuestra |
|---|---|
| 1 | `persist`: de transient a managed, y cuándo aparece el id |
| 2 | *Dirty checking* |
| 3 | Cambios en detached que se pierden |
| 4 | `merge` |
| 5 | `LazyInitializationException` provocada |
| 6 | `remove` y borrado en cascada de los pedidos |

??? example "Ampliación"
    Cambia el escenario 5 para que funcione usando `JOIN FETCH`.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: estados de una entidad (ZIP)](../descargas/ut4/practicas/practica-03-estados.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
