# 4.6. Consultas JPQL, HQL y SQL nativo

!!! abstract "Al terminar este apartado sabrás"
    Consultar entidades con parámetros, ordenación, paginación y relaciones. Criterios **RA3 e), f)**.

!!! example "Descarga para este apartado"
    - [`jpa-demo-jpql-consultas-mysql` (ZIP)](../descargas/ut4/06-consultas/jpa-demo-jpql-consultas-mysql-Java21.zip) — proyecto completo, con su script SQL

## Qué problema queda por resolver

Con `find` recuperas un objeto si conoces su identificador. Pero casi nunca se conoce: se buscan "los clientes que se llaman Ana" o "los pedidos de este mes". Para eso se escriben **consultas**. Veremos en qué lenguaje, cómo se ejecutan, los casos más habituales y cuándo recurrir a SQL.

## 1. Tres lenguajes

La primera decisión es sobre qué se pregunta: sobre tus **clases** o sobre las **tablas**.

| Lenguaje | Consulta sobre | Nota |
|---|---|---|
| **JPQL** | Entidades y atributos | Estándar |
| **HQL** | Entidades y atributos | De Hibernate; amplía JPQL |
| **SQL nativo** | Tablas y columnas | Específico de la base de datos |

```sql
-- SQL                              -- JPQL
SELECT nombre FROM clientes;        SELECT c.nombre FROM Cliente c
```

!!! warning
    En JPQL se escribe el nombre de la **clase** y de los **atributos**, y se usa un alias (`c`).

## 2. Crear y ejecutar

Elegido el lenguaje, toda consulta sigue tres pasos: **crearla** indicando el tipo de resultado, **dar valor** a sus parámetros y **pedir** los resultados.

```java
List<Cliente> clientes = em
    .createQuery("SELECT c FROM Cliente c WHERE c.nombre = :nombre", Cliente.class)
    .setParameter("nombre", "Ana")
    .getResultList();
```

| Método | Resultado |
|---|---|
| `getResultList()` | Lista, vacía si no hay datos |
| `getSingleResult()` | Uno. Lanza `NoResultException` o `NonUniqueResultException` |

!!! danger "No concatenes valores"
    Usa siempre parámetros (`:nombre`): evitan la inyección y los errores de comillas.

## 3. Ejemplos habituales

Sobre esa base se añaden las necesidades más comunes: ordenar, seguir una relación, traer datos relacionados y repartir resultados en páginas. Cada una añade una sola cosa a lo anterior.

```java
// Ordenar
"SELECT c FROM Cliente c ORDER BY c.nombre ASC"

// Navegar una relación, sin escribir el JOIN
"SELECT p FROM Pedido p WHERE p.cliente.id = :id"

// Traer la colección en la misma consulta
"SELECT DISTINCT c FROM Cliente c LEFT JOIN FETCH c.pedidos"
```

Paginación:

```java
em.createQuery("SELECT c FROM Cliente c ORDER BY c.id", Cliente.class)
  .setFirstResult(10)   // salta 10
  .setMaxResults(10)    // devuelve 10
  .getResultList();
```

## 4. SQL nativo

JPQL cubre la mayoría de los casos. Cuando no llega, no hace falta abandonar el ORM: se puede enviar SQL desde el mismo `EntityManager`.

```java
Object total = em.createNativeQuery("SELECT COUNT(*) FROM clientes").getSingleResult();
```

Úsalo cuando necesites funciones propias del gestor o una consulta que JPQL no exprese bien.

!!! note "Modificaciones masivas"
    JPQL admite `UPDATE` y `DELETE` masivos, ejecutados con `executeUpdate()` dentro de una transacción. Actúan directamente en la base de datos, sin actualizar los objetos que ya tengas cargados.

## 5. Laboratorio

Ejecuta las consultas y compara cada una con el SQL que aparece en la consola: es la mejor forma de entender qué hace Hibernate por ti.

!!! example "Descarga para este apartado"
    - [`jpa-demo-jpql-consultas-mysql` (ZIP)](../descargas/ut4/06-consultas/jpa-demo-jpql-consultas-mysql-Java21.zip) — proyecto completo, con su script SQL

Ejecuta el script SQL, pon tu contraseña y lanza `mvn clean compile exec:java`. Recorre: consulta básica, parámetro, ordenación, relación, paginación, error LAZY y `JOIN FETCH`.

## 6. Comprueba lo aprendido

??? question "1. ¿Por qué falla `SELECT c FROM clientes c`?"
    `clientes` es la tabla. Hay que usar la entidad: `Cliente`.

??? question "2. Si la tabla pasa a llamarse `tbl_clientes`, ¿cambia tu JPQL?"
    No: basta con actualizar `@Table`.

??? example "Reto: productos con precio mayor o igual que un mínimo, de más caro a más barato"
    ```java
    em.createQuery("SELECT p FROM Producto p WHERE p.precio >= :minimo ORDER BY p.precio DESC",
                   Producto.class)
      .setParameter("minimo", 20.0)
      .getResultList();
    ```

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: consultas JPQL (ZIP)](../descargas/ut4/practicas/practica-06-consultas.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
