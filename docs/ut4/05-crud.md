# 4.5. CRUD y transacciones

!!! abstract "Al terminar este apartado sabrás"
    Crear, leer, modificar y borrar entidades con transacciones seguras. Criterios **RA3 d), e), g)**.

!!! example "Descarga para este apartado"
    - [`jpa-demo-crud-estados-mysql` (ZIP)](../descargas/ut4/05-crud/jpa-demo-crud-estados-mysql-Java21.zip) — proyecto completo, con `sql/01_crear_bd.sql` en `src/main/resources`

## Qué vamos a hacer

Ya sabes describir entidades, relacionarlas y reconocer sus estados. Ahora lo juntamos en las cuatro operaciones que tiene cualquier aplicación de gestión: **crear** (*Create*), **leer** (*Read*), **modificar** (*Update*) y **borrar** (*Delete*).

Seguiremos este orden: quién participa, qué plantilla se repite, cómo es cada operación, qué cambia cuando hay relaciones y cómo evitar copiar el mismo código una y otra vez.

## 1. Los elementos

En cada operación intervienen tres objetos. La clave para no equivocarse es saber cuánto vive cada uno: la fábrica dura toda la aplicación; los otros dos, solo lo que dura la tarea.

| Elemento | Función | Duración |
|---|---|---|
| `EntityManagerFactory` | Crea gestores. Es pesado | Toda la aplicación |
| `EntityManager` | Gestiona entidades y su contexto | Una operación |
| `EntityTransaction` | Confirma o deshace | Una operación |

## 2. La plantilla de trabajo

Con esos tres objetos se construye una secuencia que repetirás en toda escritura. Primero se abre el gestor; después, dentro del `try`, se inicia la transacción, se hace el trabajo y se confirma. Si algo falla, `catch` deshace los cambios y vuelve a lanzar el error para que no pase desapercibido. `finally` cierra el gestor en cualquier caso.

```java
EntityManager em = JPAUtil.getEmf().createEntityManager();
EntityTransaction tx = em.getTransaction();
try {
    tx.begin();
    // operaciones
    tx.commit();
} catch (RuntimeException e) {
    if (tx.isActive()) tx.rollback();
    throw e;
} finally {
    em.close();
}
```

```mermaid
sequenceDiagram
    participant P as Programa
    participant EM as EntityManager
    participant BD as MySQL
    P->>EM: begin()
    P->>EM: persist, find, remove
    P->>EM: commit()
    EM->>BD: sincroniza y confirma
    P->>EM: close()
```

## 3. Las cuatro operaciones

Lo único que cambia de un caso a otro es lo que se escribe en el hueco `// operaciones` de la plantilla. Fíjate en el estado en que queda el objeto en cada pestaña: es lo que viste en [4.3](03-estados.md).

=== "Create"

    ```java
    em.persist(new Cliente("Ana", "ana@demo.es"));  // transient -> managed
    ```

=== "Read"

    ```java
    Cliente c = em.find(Cliente.class, 1L);         // null si no existe
    ```

=== "Update"

    Hay dos situaciones distintas. Si cargas el objeto en la misma transacción, está *managed* y basta con cambiarlo:

    ```java
    Cliente c = em.find(Cliente.class, 1L);
    c.setNombre("Nuevo nombre");                    // dirty checking: UPDATE al confirmar
    ```

    Si el objeto llega de fuera, porque se cargó con un `EntityManager` que ya se cerró, está *detached* y hay que usar `merge`:

    ```java
    Cliente gestionado = em.merge(clienteDetached); // el managed es el objeto devuelto
    ```

=== "Delete"

    ```java
    Cliente c = em.find(Cliente.class, 1L);
    if (c != null) em.remove(c);
    ```

Crear, modificar y borrar requieren transacción. El momento exacto del `INSERT` depende de la generación del id (ver [4.3](03-estados.md)).

## 4. Relaciones en el CRUD

Los ejemplos anteriores usan un objeto aislado. En una aplicación real, un cliente tiene pedidos, y cada operación puede afectar a más de una tabla. Antes de ejecutar, pregúntate: ¿qué debe pasar con lo relacionado?

- Con `cascade = PERSIST` o `ALL`, al guardar el cliente se guardan sus pedidos.
- Sin cascada de borrado, eliminar un padre con hijos produce un error de integridad referencial.
- En N-M no conviene borrar en cascada: se eliminarían datos que otros comparten.

## 5. Reducir código repetido

A estas alturas la plantilla se habría copiado en cada método. Como solo cambia la parte central, se puede escribir una vez y recibir esa parte como parámetro, mediante una expresión lambda.

El [proyecto final](07-desarrollo.md) encapsula la plantilla una sola vez:

```java
protected <T> T inTransaction(Function<EntityManager, T> work) {
    EntityManager em = JPAUtil.getEmf().createEntityManager();
    EntityTransaction tx = em.getTransaction();
    try {
        tx.begin();
        T result = work.apply(em);
        tx.commit();
        return result;
    } catch (RuntimeException ex) {
        if (tx.isActive()) tx.rollback();
        throw ex;
    } finally {
        em.close();
    }
}
```

## 6. Laboratorio

Comprueba todo lo anterior en un programa que recorre las operaciones una a una.

!!! example "Descarga para este apartado"
    - [`jpa-demo-crud-estados-mysql` (ZIP)](../descargas/ut4/05-crud/jpa-demo-crud-estados-mysql-Java21.zip) — proyecto completo, con `sql/01_crear_bd.sql` en `src/main/resources`

1. Ejecuta `src/main/resources/sql/01_crear_bd.sql`. Borra la base `demo_jpa_crud_estados` si ya existe y la crea de nuevo.
2. Pon tu usuario y contraseña en `persistence.xml` (viene con `root`).
3. `mvn clean compile exec:java`
4. El programa recorre ocho escenarios: alta, lectura, *dirty checking*, detached sin y con `merge`, error LAZY, acceso LAZY correcto y borrado. En cada uno, compara el mensaje con el SQL que muestra la consola.

En Linux es habitual que `root` no pueda entrar con contraseña: usa otro usuario con permisos sobre esa base de datos.

## 7. Comprueba lo aprendido

??? question "1. Dos cambios en una transacción; el segundo falla y haces `rollback`. ¿Qué queda guardado?"
    Ninguno. Con dos transacciones distintas, el primero sí quedaría.

??? question "2. ¿Qué devuelve `find` si el id no existe?"
    `null`.

??? question "3. ¿Se puede hacer `remove` de una entidad detached?"
    No. Primero hay que obtener una gestionada, con `find` o `merge`.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: CRUD y transacciones (ZIP)](../descargas/ut4/practicas/practica-05-crud.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
