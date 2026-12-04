# 4.4. Herencia (generalización-especialización)

!!! abstract "Al terminar este apartado sabrás"
    Elegir y aplicar una estrategia para guardar una jerarquía de clases en tablas.

**Descargas:** [single table](../descargas/ut4/04-relaciones/jpa-herencia-single-table-Java21.zip) · [joined](../descargas/ut4/04-relaciones/jpa-herencia-joined-Java21.zip) · [table per class](../descargas/ut4/04-relaciones/jpa-herencia-table-per-class-Java21.zip) · [mapped superclass](../descargas/ut4/04-relaciones/jpa-mappedsuperclass-Java21.zip)

## 1. El problema

En Java, `Alumno` y `Profesor` pueden **heredar** de `Persona`. Las bases de datos relacionales no tienen herencia. ¿Qué tablas creamos?

```mermaid
classDiagram
    class Persona {
        <<abstract>>
        Long id
        String nombre
    }
    class Alumno {
        String curso
    }
    class Profesor {
        String departamento
    }
    Persona <|-- Alumno
    Persona <|-- Profesor
```

La estrategia se indica en la **clase base** con `@Inheritance`. Los cuatro proyectos usan este mismo modelo, así que puedes compararlos.

## 2. `SINGLE_TABLE`: todo en una tabla

La primera idea es la más directa: juntar todos los atributos de todas las clases en una sola tabla y anotar en una columna de qué tipo es cada fila.

!!! example "Descarga para este apartado"
    - [`jpa-herencia-single-table` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-single-table-Java21.zip)

```java
@Entity
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
@DiscriminatorColumn(name = "tipo")
public abstract class Persona {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    protected Long id;
    protected String nombre;
}

@Entity
@DiscriminatorValue("ALUMNO")
public class Alumno extends Persona { private String curso; }
```

| id | nombre | curso | departamento | tipo |
|---|---|---|---|---|
| 1 | Ana | 2 DAM | NULL | ALUMNO |
| 2 | Luis | NULL | Informática | PROFESOR |

- **A favor:** sencilla y rápida, sin `JOIN`.
- **En contra:** muchas columnas a `NULL`, y las de las subclases no pueden ser `NOT NULL`.

## 3. `JOINED`: una tabla por clase, enlazadas

Si las columnas vacías son un problema, se puede repartir la información: lo común en una tabla y lo específico en otra, unidas por el mismo id.

!!! example "Descarga para este apartado"
    - [`jpa-herencia-joined` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-joined-Java21.zip)

```java
@Entity
@Inheritance(strategy = InheritanceType.JOINED)
public abstract class Persona { /* id, nombre */ }

@Entity @Table(name = "alumno")
public class Alumno extends Persona { private String curso; }
```

```mermaid
erDiagram
    persona ||--o| alumno : "mismo id"
    persona ||--o| profesor : "mismo id"
```

- **A favor:** modelo normalizado, sin columnas vacías.
- **En contra:** las consultas necesitan `JOIN`.

## 4. `TABLE_PER_CLASS`: una tabla completa por subclase

La tercera opción evita la unión copiando los atributos comunes en cada tabla.

!!! example "Descarga para este apartado"
    - [`jpa-herencia-table-per-class` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-table-per-class-Java21.zip)

No hay tabla `persona`: `alumno` y `profesor` repiten `nombre`.

Como los id no pueden repetirse en toda la jerarquía, **no sirve `IDENTITY`**. El proyecto usa una tabla de contadores:

```java
@Id
@GeneratedValue(strategy = GenerationType.TABLE, generator = "persona_gen")
@TableGenerator(name = "persona_gen", table = "hibernate_ids",
    pkColumnName = "gen_name", valueColumnName = "gen_value",
    pkColumnValue = "persona", allocationSize = 1)
protected Long id;
```

- **A favor:** cada tabla se consulta sin `JOIN`.
- **En contra:** datos repetidos y consultas sobre `Persona` costosas. Se usa poco.

## 5. `@MappedSuperclass`: heredar campos, no entidades

A veces no se necesita consultar "personas" en general, solo no repetir atributos en Java. Para eso existe una solución más simple.

!!! example "Descarga para este apartado"
    - [`jpa-mappedsuperclass` (ZIP)](../descargas/ut4/04-relaciones/jpa-mappedsuperclass-Java21.zip)

```java
@MappedSuperclass
public abstract class PersonaBase {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    protected Long id;
    protected String nombre;
}
```

No genera tabla propia y **no se puede consultar**: `FROM PersonaBase` no es válido. Sirve para compartir atributos comunes.

## 6. Comparativa y decisión

Con las cuatro opciones vistas, la elección depende sobre todo de cómo se van a consultar los datos.

| Estrategia | Tablas | Normalización | Consultar toda la jerarquía |
|---|---|---|---|
| `SINGLE_TABLE` | 1 | Baja | Rápido |
| `JOINED` | Base + subclases | Alta | Con `JOIN` |
| `TABLE_PER_CLASS` | Una por subclase | Baja | Con `UNION`, costoso |
| `@MappedSuperclass` | Una por subclase | Baja | No se puede |

```mermaid
flowchart TD
    A{"¿Necesitas consultar<br/>por la clase base?"} -->|No| M["@MappedSuperclass"]
    A -->|Sí| B{"¿Pocas columnas propias<br/>en las subclases?"}
    B -->|Sí| S["SINGLE_TABLE"]
    B -->|No| J["JOINED"]
```

## 7. Ejecutar los proyectos

Ejecuta al menos dos y compara las tablas que genera cada estrategia para los mismos objetos.

!!! example "Descarga para este apartado"
    - [`jpa-herencia-single-table` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-single-table-Java21.zip) — apartado 2
    - [`jpa-herencia-joined` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-joined-Java21.zip) — apartado 3
    - [`jpa-herencia-table-per-class` (ZIP)](../descargas/ut4/04-relaciones/jpa-herencia-table-per-class-Java21.zip) — apartado 4
    - [`jpa-mappedsuperclass` (ZIP)](../descargas/ut4/04-relaciones/jpa-mappedsuperclass-Java21.zip) — apartado 5

1. Ejecuta primero `src/main/resources/sql/schema.sql`: usan `hbm2ddl.auto=validate` y **no crean las tablas**.
2. Pon tu contraseña en `persistence.xml` (usuario `root`).
3. Ejecuta la clase `Main` desde el IDE.
4. Consulta las tablas en MySQL y compara dónde ha quedado cada dato.

!!! note "Antes de ejecutar"
    - Estos cuatro proyectos de herencia usan Hibernate 6.4 y Jakarta Persistence 3.1, no las versiones 7.1 y 3.2 del resto.
    - En Linux, MySQL distingue mayúsculas. Si la validación no encuentra la tabla `Persona` (proyectos *single table* y *joined*), añade `@Table(name = "persona")` a la clase `Persona`.

## 8. Comprueba lo aprendido

??? question "1. Cada subclase tiene 10 atributos obligatorios propios. ¿Qué estrategia eliges?"
    `JOINED`: permite declarar esas columnas como `NOT NULL`.

??? question "2. ¿Para qué sirve la columna discriminadora?"
    Para saber qué subclase hay que crear al leer cada fila.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: herencia (ZIP)](../descargas/ut4/practicas/practica-04-herencia.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
