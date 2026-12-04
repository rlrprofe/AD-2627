# 4.3. Clases persistentes y estados

!!! abstract "Al terminar este apartado sabrás"
    - Qué es una clase persistente y qué es el contexto de persistencia.
    - Reconocer los estados de una entidad y predecir qué SQL se ejecutará.
    - Evitar los dos errores clásicos: cambios que no se guardan y `LazyInitializationException`.

**Descargas:** [proyecto `jpa-hibernate-estados-demo`](../descargas/ut4/03-estados/jpa-hibernate-estados-demo-Java21.zip)

En este apartado usamos **Jakarta Persistence** (`EntityManager`). Con `Session` los estados significan lo mismo.

## La pregunta de este apartado

Fíjate en este código: modifica una fila **sin llamar a ningún método de actualización**.

```java
tx.begin();
Cliente c = em.find(Cliente.class, 1L);
c.setEmail("nuevo@demo.es");   // no hay ningún "update"
tx.commit();                   // y aun así la fila cambia
```

Funciona porque `c` está **gestionado** por Hibernate. Pero ¿qué significa eso? ¿Ocurre lo mismo con cualquier objeto? La respuesta está en la **relación entre cada objeto y Hibernate**, que cambia con el tiempo. Vamos a seguir esa vida del objeto: primero quién lo vigila, después sus estados y, por último, los problemas que aparecen cuando deja de estar vigilado.

## 1. Clase normal y clase persistente

Para hablar de estados, antes hay que saber qué objetos pueden tenerlos.

Una **clase persistente** es una clase Java que el ORM sabe guardar y recuperar, porque tiene un **mapeo** (anotaciones o `hbm.xml`).

Con anotaciones, necesita como mínimo:

- La anotación `@Entity`.
- Un identificador marcado con `@Id`.
- Un constructor sin argumentos, `public` o `protected`.
- No estar declarada como `final`.

Esta es la clase que usaremos en los ejemplos:

```java
@Entity
@Table(name = "clientes")
public class Cliente {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nombre;
    private String email;

    protected Cliente() { }   // lo exige JPA

    public Cliente(String nombre, String email) {
        this.nombre = nombre;
        this.email = email;
    }

    // getters y setters
}
```

Que la clase sea persistente no guarda nada por sí solo:

```java
Cliente c = new Cliente("Ana", "ana@demo.es");  // solo en memoria
em.getTransaction().begin();
em.persist(c);                                  // ahora el ORM lo gestiona
em.getTransaction().commit();                   // queda confirmado en la BD
```

!!! warning "Error conceptual típico"
    "He creado el objeto, ¿por qué no está en la base de datos?" Porque **crear un objeto no es persistirlo**.

## 2. El contexto de persistencia

Que una clase sea persistente no significa que todos sus objetos estén controlados. Solo lo están los que se encuentran en un lugar concreto.

Ese lugar es el **contexto de persistencia**: el espacio de memoria en el que el `EntityManager` guarda las entidades que está **vigilando**. De ellas recuerda cómo estaban y detecta qué cambia. Puedes preguntar si un objeto está dentro con `em.contains(objeto)`.

!!! tip "Analogía"
    Es como un documento compartido abierto: lo que cambias mientras está abierto y se confirma, queda. Una copia descargada ya no se sincroniza.

## 3. Los estados

Según esté o no en ese contexto, y tenga o no fila en la base de datos, un objeto se encuentra en una de cuatro situaciones. El diagrama muestra qué operación provoca cada paso; después los recorremos uno a uno con el mismo `Cliente`.

```mermaid
stateDiagram-v2
    [*] --> Transient : new
    Transient --> Managed : persist()
    [*] --> Managed : find() o consulta
    Managed --> Detached : close, detach, clear, rollback
    Detached --> Managed : merge (devuelve una copia)
    Managed --> Removed : remove()
    Removed --> Managed : persist()
    Removed --> [*] : commit
```

| Estado | ¿Lo vigila el ORM? | ¿Tiene fila en la BD? | ¿Se guardan los cambios? |
|---|---|---|---|
| **Transient** (nuevo) | No | No | No |
| **Managed** (gestionado; Hibernate lo llama también *persistent*) | Sí | Sí, o la tendrá al confirmar | Sí, al confirmar |
| **Detached** (separado) | No | Sí | No |
| **Removed** (eliminado) | Sigue en el contexto, pendiente de borrar | Hasta que se confirma | La fila se borra |

!!! note
    `merge` no es un estado: es la **operación** que lleva los datos de un objeto separado a uno gestionado.
    Con un objeto *removed*, `em.contains()` devuelve `false`, aunque la fila exista hasta que se confirme.

En los ejemplos, `em` es un `EntityManager` abierto y `tx` es su transacción (`em.getTransaction()`).

### 3.1. Transient

Es un objeto recién creado que Hibernate todavía no conoce.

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

Ese envío de los cambios a la base de datos se llama ***flush***. Ocurre normalmente al hacer `commit`, y a veces antes, por ejemplo antes de ejecutar una consulta afectada por esos cambios.

**Sin transacción confirmada no hay cambio:**

```java
Cliente c = em.find(Cliente.class, 1L);
c.setNombre("Nombre nuevo");
em.close();                // no hay UPDATE
```

### 3.4. Detached

Es un objeto que **estuvo** gestionado y ya no lo está. Su fila sigue en la base de datos, pero Hibernate ha dejado de vigilarlo.

```java
Cliente c = em.find(Cliente.class, 1L);
em.close();                               // c pasa a detached
c.setNombre("Cambio fuera de contexto");  // el ORM no se entera
```

También se separan los objetos con `em.detach(c)` (solo ese), `em.clear()` (todos) o al hacer `rollback`. El `rollback` deshace los cambios en la base de datos, pero **no** devuelve los atributos del objeto Java a su valor anterior.

### 3.5. Volver a gestionar: `merge`

Para guardar los cambios de un objeto separado se usa `merge`:

```java
EntityManager em = JPAUtil.getEmf().createEntityManager();
em.getTransaction().begin();
Cliente gestionado = em.merge(c);   // c SIGUE detached
em.getTransaction().commit();       // UPDATE si hay diferencias
em.close();
```

Qué hace `merge`:

1. Localiza el cliente con el mismo id (si no está en el contexto, lanza un `SELECT`).
2. Copia sobre él **todos** los valores de `c`, incluidos los que sean `null`.
3. Devuelve ese objeto gestionado.

!!! danger "Regla de oro"
    Después de `merge`, usa **el objeto que devuelve**, no el original. Y no uses `persist` con un objeto separado: provoca una excepción.

### 3.6. Removed

```java
tx.begin();
Cliente c = em.find(Cliente.class, id);  // remove exige una entidad gestionada
em.remove(c);
tx.commit();                             // DELETE confirmado
```

Si pasas a `remove` un objeto separado, se lanza `IllegalArgumentException`. Cárgalo antes con `find`, como en el ejemplo.

## 4. El problema clásico: carga diferida

Ya sabes que un objeto separado no guarda cambios. Tiene además otra limitación, que es probablemente el error que más verás: tampoco puede ir a buscar datos que le faltan.

Las relaciones entre entidades se estudian en el [apartado 4.4](04-relaciones.md). Por ahora basta saber que un `Cliente` puede tener una lista de pedidos que se guarda en otra tabla. Si esa relación es **LAZY** (perezosa), los pedidos no se cargan hasta que se usan, y para cargarlos hace falta el contexto abierto.

```java
Cliente c = em.find(Cliente.class, id);
em.close();
c.getPedidos().size();   // LazyInitializationException
```

Soluciones, de más a menos recomendable:

1. Pedir los datos en la consulta con `JOIN FETCH`:

    ```java
    Cliente c = em.createQuery(
            "SELECT c FROM Cliente c LEFT JOIN FETCH c.pedidos WHERE c.id = :id", Cliente.class)
        .setParameter("id", id)
        .getSingleResult();
    em.close();
    c.getPedidos().size();   // funciona: ya estaban cargados
    ```

2. Acceder a la colección **antes** de cerrar el `EntityManager`.
3. Cambiar a `EAGER`: funciona, pero carga datos aunque no se necesiten. No es la solución por defecto.

## 5. ¿Qué pasa si...? (haz tu apuesta antes de abrir)

Comprueba que puedes predecir el comportamiento sin ejecutar nada. Esa es la habilidad que se busca.

??? question "A. `new Cliente()`, `setNombre()`, fin del programa"
    Nada en la base de datos: estaba *transient*.

??? question "B. `begin()`, `find()`, `setNombre()`, `commit()` sin llamar a ningún método de guardado"
    Se ejecuta un `UPDATE` por *dirty checking*.

??? question "C. `find()`, `close()`, `setNombre()`"
    No se guarda: estaba *detached*.

??? question "D. Con `c` separado: `begin()`, `x = em.merge(c)`, `c.setNombre(otro)`, `commit()`"
    El nombre nuevo no se guarda: `c` sigue *detached*; el gestionado es `x`.

??? question "E. ¿Por qué no dejar un `EntityManager` abierto durante toda la aplicación de consola?"
    El contexto crece sin parar, se trabaja con datos que pueden estar desactualizados y, tras un error, queda en un estado poco fiable.

## 6. Laboratorio: `jpa-hibernate-estados-demo`

Ahora verifica tus predicciones con la consola delante.

!!! example "Descarga para este apartado"
    - [`jpa-hibernate-estados-demo` (ZIP)](../descargas/ut4/03-estados/jpa-hibernate-estados-demo-Java21.zip) — proyecto completo, con su script SQL

1. Crea la base de datos con `src/main/resources/demo_jpa_estados.sql`.
2. Pon tu usuario y contraseña de MySQL en `persistence.xml` (viene con `root`).
3. Ejecuta: `mvn clean compile exec:java`

!!! warning "Ten en cuenta"
    - El script **borra** la base `demo_jpa_estados` si ya existe y la crea de nuevo.
    - Con `create-drop`, las tablas se crean al arrancar y se borran al terminar: observa el resultado en la consola, no en Workbench.
    - En Linux es habitual que `root` no pueda entrar con contraseña. En ese caso usa otro usuario con permisos sobre `demo_jpa_estados`.

El programa recorre seis escenarios y, con líneas `[ESTADO]`, muestra en qué estado está el objeto en cada momento. Antes de ejecutar cada uno, **anota qué SQL esperas** y compáralo con la consola.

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
