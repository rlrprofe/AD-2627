# 4.7. Desarrollo de aplicaciones con ORM

!!! abstract "Objetivo"
    Integrar entidades, transacciones y consultas en una aplicación por capas. Criterios **RA3 a)–g)** y **RA6 e)**.

!!! example "Descarga para este apartado"
    - [`jpa-proyecto` (ZIP)](../descargas/ut4/07-desarrollo/jpa-proyecto-Java21.zip) — aplicación completa, con `sql/01_crear_bd.sql` en `src/main/resources`

## De las piezas a la aplicación

Hasta ahora cada ejemplo cabía en un `Main` o en un DAO. Una aplicación completa tiene menús, reglas y datos, y si todo se mezcla se vuelve imposible de mantener. Este apartado muestra cómo repartir lo que ya sabes: primero la organización, después la puesta en marcha y, por último, cómo leer el código.

## 1. Arquitectura

Cada capa solo habla con la siguiente. Así, un cambio en el menú no afecta a las consultas, y un cambio en las consultas no afecta al menú.

```mermaid
flowchart LR
    UI["ui<br/>menús"] --> S["service<br/>reglas"] --> D["dao<br/>EntityManager y JPQL"] --> BD[("MySQL")]
```

| Paquete | Clases |
|---|---|
| `app` | `Main` |
| `ui` | `Console` |
| `service` | `ClienteService`, `PedidoService` |
| `dao` | `DaoSupport`, `ClienteDao`, `PedidoDao` |
| `model` | `Cliente`, `Pedido` |
| `util` | `JPAUtil` |

El **componente que encapsula el acceso ORM** es la capa `dao`: las demás no necesitan conocer `EntityManager`.

## 2. Puesta en marcha

Antes de estudiar el código conviene verlo funcionar.

!!! example "Descarga para este apartado"
    - [`jpa-proyecto` (ZIP)](../descargas/ut4/07-desarrollo/jpa-proyecto-Java21.zip) — aplicación completa, con `sql/01_crear_bd.sql` en `src/main/resources`

1. Ejecuta `src/main/resources/sql/01_crear_bd.sql` (base `demo_consola_orm`). Si ya existe, la borra y la crea de nuevo con datos de ejemplo.
2. Pon tu usuario y contraseña en `persistence.xml` (viene con `root`; en Linux puede que necesites otro usuario con permisos sobre esa base).
3. `mvn clean compile exec:java`

El proyecto usa `hbm2ddl.auto=validate`: sin el script, no arranca.

## 3. Cómo estudiarlo

Con la aplicación en marcha, no leas los ficheros al azar. Sigue el camino que recorre una petición, desde el arranque hasta la base de datos.

1. `Main`: arranque y menús.
2. `DaoSupport`: `inTransaction` y `withoutTransaction`.
3. `ClienteDao`: consultas y `JOIN FETCH`.
4. `ClienteService`: comprobación de correo duplicado.
5. Sigue un alta desde el menú hasta la base de datos y explícala.

Para ver el SQL mientras la sigues, pon `hibernate.show_sql` a `true` en `persistence.xml`. Está desactivado para que no se mezcle con los menús.

## 4. Retos

Cuando entiendas el recorrido, amplíalo. En cada reto, decide primero **en qué capa** va el cambio.

??? question "1. ¿Qué ventaja tiene `DaoSupport`?"
    La gestión de transacciones y cierre está en un solo sitio.

??? example "2. Añade la búsqueda de clientes por parte del nombre"
    En el DAO, con `LIKE :texto` y `setParameter("texto", "%" + t + "%")`; después, el método en el servicio y la opción en el menú.

??? example "3. Valida que el nombre no esté vacío"
    La regla va en el servicio, no en la vista ni en el DAO.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: aplicación de préstamos (ZIP)](../descargas/ut4/practicas/practica-07-desarrollo.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
