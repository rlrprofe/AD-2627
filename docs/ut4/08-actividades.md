# 4.8. Actividades, proyecto y descargas

## Secuencia de actividades (15 horas)

| Sesiones orientativas | Trabajo | CE |
|---|---|---|
| 1–2 | Repaso JDBC, ORM y configuración de Maven | RA3 a, b |
| 3–4 | Mapeo XML/anotaciones y entidad `Producto` | RA3 c |
| 5–6 | Estados y relaciones | RA3 c, d |
| 7–9 | CRUD y transacciones | RA3 d, e, g |
| 10–11 | HQL/JPQL y consultas SQL nativas | RA3 e, f |
| 12–15 | Integración DAO, pruebas y práctica | RA3 a–g; RA6 e |

## Actividad 1. Mapeo

Crea una entidad `Categoria` y relaciona cada producto con una categoría. Explica cuál es el lado propietario de la relación.

??? success "Pistas y solución orientativa"
    Usa `@ManyToOne` en `Producto` y `@JoinColumn(name="categoria_id")`. Si añades la colección inversa en `Categoria`, utiliza `@OneToMany(mappedBy="categoria")`.

## Actividad 2. CRUD

Implementa alta, búsqueda por ID, actualización del precio y eliminación. Cada escritura debe confirmar o revertir su transacción.

??? success "Pistas"
    Utiliza `persist`, `find`, modificación de entidad gestionada y `remove`. En el bloque `catch`, ejecuta `rollback()` si la transacción sigue activa. Cierra el `EntityManager` en `finally`.

## Actividad 3. Consultas

Crea una consulta HQL parametrizada para filtrar por precio mínimo y una consulta SQL nativa que cuente productos.

??? success "Pistas"
    HQL: `SELECT p FROM Producto p WHERE p.precio >= :minimo`. SQL nativo: `SELECT COUNT(*) FROM productos`.

## Actividad 4. Componente ORM (RA6.e)

Integra una implementación `ProductoJpaDAO` detrás de la interfaz `ProductoDAO` de la [UT3](../ut3/08-actividades-descargas.md), sin escribir código de persistencia en el controlador.

??? success "Comprobación"
    El controlador solo conoce el servicio; el servicio utiliza la interfaz DAO; la implementación ORM utiliza `EntityManager`.

## Catálogo completo de proyectos de ejemplo

Este apartado reúne en un solo sitio los proyectos que has ido encontrando en cada página, por si necesitas volver a descargarlos.

Se ejecutan con JDK 21. La configuración válida de cada uno es la de su `persistence.xml` o `hibernate.cfg.xml`.

| Apartado | Proyecto | Descarga |
|---|---|---|
| 02-mapeo | `demo-hibernate-nativo` | [Descargar ZIP](../descargas/ut4/02-mapeo/demo-hibernate-nativo-Java21.zip) |
| 02-mapeo | `demo-jackarta-hibernate` | [Descargar ZIP](../descargas/ut4/02-mapeo/demo-jackarta-hibernate-Java21.zip) |
| 03-estados | `jpa-hibernate-estados-demo` | [Descargar ZIP](../descargas/ut4/03-estados/jpa-hibernate-estados-demo-Java21.zip) |
| 04-relaciones | `jpa-demo-relacion-1a1` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-demo-relacion-1a1-Java21.zip) |
| 04-relaciones | `jpa-demo-relacion-1aN` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-demo-relacion-1aN-Java21.zip) |
| 04-relaciones | `jpa-demo-relacion-NaN` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-demo-relacion-NaN-Java21.zip) |
| 04-relaciones | `jpa-herencia-single-table` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-herencia-single-table-Java21.zip) |
| 04-relaciones | `jpa-herencia-joined` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-herencia-joined-Java21.zip) |
| 04-relaciones | `jpa-herencia-table-per-class` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-herencia-table-per-class-Java21.zip) |
| 04-relaciones | `jpa-mappedsuperclass` | [Descargar ZIP](../descargas/ut4/04-relaciones/jpa-mappedsuperclass-Java21.zip) |
| 05-crud | `jpa-demo-crud-estados-mysql` | [Descargar ZIP](../descargas/ut4/05-crud/jpa-demo-crud-estados-mysql-Java21.zip) |
| 06-consultas | `jpa-demo-jpql-consultas-mysql` | [Descargar ZIP](../descargas/ut4/06-consultas/jpa-demo-jpql-consultas-mysql-Java21.zip) |
| 07-desarrollo | `jpa-proyecto` | [Descargar ZIP](../descargas/ut4/07-desarrollo/jpa-proyecto-Java21.zip) |

!!! warning "Antes de ejecutar"
    Cada proyecto usa su propia base de datos. Créala y pon tu usuario y contraseña en el XML de configuración. No uses una base con información importante: varios scripts la borran, y las opciones `create` y `create-drop` eliminan tablas.

## Cómo trabajar con cada proyecto

1. Lee el apartado teórico y descarga el ZIP que aparece en esa misma página.
2. Descomprime el proyecto y abre su carpeta en VS Code.
3. Revisa el `pom.xml`, el XML de configuración y las entidades antes de ejecutar.
4. Ejecuta la clase que tiene el método `main` desde el IDE (en la mayoría de proyectos también con `mvn clean compile exec:java`).
5. Compara los resultados con lo explicado en el apartado y contesta sus preguntas.

## Evaluación

Según la programación: **40 % prueba objetiva** y **60 % práctica(s)**. La práctica debe permitir evidenciar los CE del RA3 y el componente ORM del RA6.e; puede incluir comprobación individual de funcionamiento y explicación.

## Prácticas guiadas

Cada ZIP contiene el enunciado en PDF, el proyecto de partida y los scripts SQL.

| Apartado | Práctica |
|---|---|
| 4.2 Hibernate nativo | [Descargar ZIP](../descargas/ut4/practicas/practica-02-nativo.zip) |
| 4.2 Jakarta Persistence | [Descargar ZIP](../descargas/ut4/practicas/practica-02-jakarta.zip) |
| 4.3 Estados | [Descargar ZIP](../descargas/ut4/practicas/practica-03-estados.zip) |
| 4.4 Relaciones | [Descargar ZIP](../descargas/ut4/practicas/practica-04-relaciones.zip) |
| 4.4 Herencia | [Descargar ZIP](../descargas/ut4/practicas/practica-04-herencia.zip) |
| 4.5 CRUD | [Descargar ZIP](../descargas/ut4/practicas/practica-05-crud.zip) |
| 4.6 Consultas | [Descargar ZIP](../descargas/ut4/practicas/practica-06-consultas.zip) |
| 4.7 Desarrollo | [Descargar ZIP](../descargas/ut4/practicas/practica-07-desarrollo.zip) |
