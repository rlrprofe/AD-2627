# 6.6. Componente de acceso a datos con Hibernate

!!! abstract "Al terminar este apartado sabrás"
    Construir un componente de acceso a datos con una interfaz y dos implementaciones (JDBC y Hibernate), mapear objetos a tablas con anotaciones, probar el componente y documentarlo. Criterios **RA4 h)** y **RA6 f)**, y consolidación de **RA4 e) y f)**.

!!! example "Descarga para este apartado"
    - [`biblioteca-componente` (ZIP)](../descargas/ut6/06-componente/biblioteca-componente.zip): componente completo con las implementaciones JDBC y Hibernate, pruebas y README

Hasta ahora has escrito acceso a datos con JDBC dentro de DAO sueltos. En una aplicación de empresa el acceso a datos se organiza como un **componente**: una pieza con un **contrato** claro (una interfaz) que oculta cómo está hecha por dentro. Eso permite cambiar la tecnología sin tocar el resto del programa y probar cada parte por separado. En este apartado lo hacemos con dos implementaciones del mismo contrato: una con **JDBC**, que ya conoces, y otra con **Hibernate**, el ORM que viste en la UT4.

## 1. Qué vamos a construir

La aplicación se organiza en capas, y cada una solo conoce la de debajo. La aplicación utiliza la interfaz `LibroDao`, y no sabe si por debajo hay JDBC o Hibernate.

![La aplicación usa la interfaz LibroDao, que tiene dos implementaciones](img/capas-componente.svg)

| Paquete | Clases | Responsabilidad |
|---|---|---|
| `model` | `Libro` | Representar los datos que ve la aplicación |
| `dao` | `LibroDao`, `AccesoDatosException` | Contrato del componente |
| `dao.jdbc` | `JdbcLibroDao` | Implementación con JDBC |
| `dao.hibernate` | `HibernateLibroDao`, `LibroEntity`, `JPAUtil` | Implementación con Hibernate |
| `service` | `LibroService` | Validar y aplicar reglas |
| (raíz) | `DaoFactory`, `Main`, `PruebaLibroDao` | Elegir la implementación y probar |
| `util` | `Conexion` | Datos de conexión |

## 2. El modelo

`Libro` es el objeto que ve la aplicación. No depende de JDBC ni de Hibernate, y es el mismo de la unidad anterior:

```java
public record Libro(String codigo, String titulo, int anio, int ejemplares,
                    List<String> generos, String detalles) { }
```

## 3. El contrato

La interfaz declara **qué** se puede hacer, sin decir cómo. Está en el paquete `dao`:

```java
public interface LibroDao {
    boolean crear(Libro libro);                       // false si ya existe ese código
    Optional<Libro> buscarPorCodigo(String codigo);
    List<Libro> listar();
    List<Libro> buscarPorGenero(String genero);
    List<Libro> buscarPorPaisDelAutor(String pais);
    boolean cambiarEjemplares(String codigo, int ejemplares);   // false si no existe
    boolean borrar(String codigo);                              // false si no existe
}
```

Algunas decisiones de diseño:

- **No aparece nada de JDBC ni de Hibernate** (ni `Connection` ni `EntityManager`). Es lo que permite sustituir una implementación por otra.
- El DAO **devuelve objetos y valores**: no imprime ni pide datos. Eso es tarea de otra capa.
- Los métodos comunican el resultado con `false` o con `Optional`, un contenedor que puede estar vacío.
- Los errores técnicos se comunican con una excepción propia, `AccesoDatosException`. Así la capa superior no necesita conocer `SQLException` ni `PersistenceException`, que cambian según la tecnología:

```java
public class AccesoDatosException extends RuntimeException {
    public AccesoDatosException(String mensaje, Throwable causa) {
        super(mensaje, causa);
    }
}
```

Es una excepción **no comprobada** (*unchecked*): no obliga a escribir `try/catch` en cada llamada, y se trata en un único punto de la aplicación. La causa original (`causa`) se conserva por si hay que depurar el fallo.

## 4. La implementación con JDBC

`JdbcLibroDao` reúne el código del [apartado 6.4](04-jdbc.md): consultas con `PreparedStatement`, arrays con `createArrayOf` y JSON con `?::jsonb`. La diferencia es que ahora **cumple el contrato**: traduce los errores a `AccesoDatosException` y devuelve `false` cuando corresponde. Por ejemplo, `crear` interpreta el código `23505` (clave duplicada) como "ya existía":

```java
@Override
public boolean crear(Libro libro) {
    try (Connection conn = Conexion.abrir();
         PreparedStatement ps = conn.prepareStatement(SQL_INSERTAR)) {
        // ... asignar los seis parámetros ...
        ps.executeUpdate();
        return true;
    } catch (SQLException e) {
        if (UNIQUE_VIOLATION.equals(e.getSQLState())) {
            return false;                       // ya existía un libro con ese código
        }
        throw error("crear el libro " + libro.codigo(), e);
    }
}
```

## 5. Hibernate y JPA

Un **ORM** (*Object-Relational Mapping*) relaciona clases Java con tablas y genera el SQL por ti. **JPA** (Jakarta Persistence) es la especificación estándar de Java para hacerlo, e **Hibernate** es su implementación más utilizada. Tu código usa las interfaces de JPA (`EntityManager`, `@Entity`), y Hibernate hace el trabajo por debajo. En las empresas es muy frecuente encontrarse Hibernate detrás de herramientas como Spring Data JPA.

### 5.1. Dependencias

Para usarlo en Maven se añaden Hibernate, la API de JPA, el driver de PostgreSQL y, para las columnas JSON, la librería Jackson:

```xml
<dependency>
    <groupId>org.hibernate.orm</groupId>
    <artifactId>hibernate-core</artifactId>
    <version>7.1.11.Final</version>
</dependency>
<dependency>
    <groupId>jakarta.persistence</groupId>
    <artifactId>jakarta.persistence-api</artifactId>
    <version>3.2.0</version>
</dependency>
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
    <version>2.19.4</version>
</dependency>
```

### 5.2. La entidad

Una **entidad** es una clase que Hibernate asocia a una tabla. Hibernate necesita una clase con constructor sin argumentos y atributos modificables, por eso no puede usar directamente el `record Libro`. Se crea `LibroEntity`, y las dos conversiones (`desde` y `aLibro`) viven en ella. El resto de la aplicación solo conoce `Libro`.

![LibroEntity se corresponde con la tabla libros](img/hibernate-mapeo.svg)

```java
@Entity
@Table(name = "libros")
public class LibroEntity {

    @Id
    private String codigo;

    private String titulo;
    private int anio;
    private int ejemplares;

    private String[] generos;                 // columna text[]

    @JdbcTypeCode(SqlTypes.JSON)
    private String detalles;                  // columna jsonb, guardada como texto

    protected LibroEntity() { }

    public static LibroEntity desde(Libro libro) { /* copia los datos */ }

    public Libro aLibro() { return new Libro(codigo, titulo, anio, ejemplares, List.of(generos), detalles); }
}
```

Las anotaciones indican el mapeo:

| Anotación | Significado |
|---|---|
| `@Entity` | Esta clase se guarda en la base de datos |
| `@Table(name = "libros")` | Tabla con la que se corresponde |
| `@Id` | Atributo que es la clave primaria |
| `@GeneratedValue(strategy = IDENTITY)` | La base de datos genera el valor de la clave (columnas `GENERATED ... AS IDENTITY`). Lo usarás en la práctica |
| `@JdbcTypeCode(SqlTypes.JSON)` | La columna es JSON: se guarda y se lee como documento |

Los atributos sin anotación se asocian a la columna con el mismo nombre. Hibernate conoce los arrays de tipos básicos, así que `String[]` se corresponde con `text[]` sin más. Los enumerados y los tipos compuestos de PostgreSQL también se pueden mapear con anotaciones específicas de Hibernate, pero requieren más configuración y no los trabajaremos.

### 5.3. La configuración

El fichero `persistence.xml` declara la **unidad de persistencia**: qué clases son entidades y cómo conectar. Está en `src/main/resources/META-INF/`.

```xml
<persistence-unit name="bibliotecaPU" transaction-type="RESOURCE_LOCAL">
    <provider>org.hibernate.jpa.HibernatePersistenceProvider</provider>
    <class>biblioteca.dao.hibernate.LibroEntity</class>
    <properties>
        <property name="jakarta.persistence.jdbc.driver" value="org.postgresql.Driver"/>
        <property name="jakarta.persistence.jdbc.url" value="jdbc:postgresql://localhost:5432/biblioteca"/>
        <property name="jakarta.persistence.jdbc.user" value="alumno"/>
        <property name="jakarta.persistence.jdbc.password" value="CAMBIAR_PASSWORD"/>

        <property name="hibernate.hbm2ddl.auto" value="none"/>
        <property name="hibernate.show_sql" value="false"/>
    </properties>
</persistence-unit>
```

Dos propiedades de Hibernate merecen explicación:

- **`hibernate.hbm2ddl.auto = none`**: Hibernate no crea ni modifica tablas. Las tablas las gestiona `01-esquema.sql`. Hibernate puede generar tablas, pero con tipos propios de PostgreSQL es preferible controlarlas tú.
- **`hibernate.show_sql`**: si lo cambias a `true`, Hibernate escribe en la consola el SQL que genera. Muy útil para aprender y para depurar.

La contraseña no debe estar escrita en el fichero. La clase `JPAUtil` crea el `EntityManagerFactory` una sola vez y **sustituye** la URL, el usuario y la contraseña por los de `Conexion` (las variables de entorno que ya conoces), de modo que las dos implementaciones usan la misma configuración:

```java
emf = Persistence.createEntityManagerFactory("bibliotecaPU", Map.of(
        "jakarta.persistence.jdbc.url", Conexion.URL,
        "jakarta.persistence.jdbc.user", Conexion.USUARIO,
        "jakarta.persistence.jdbc.password", Conexion.PASSWORD));
```

El `EntityManagerFactory` es costoso de crear, así que se crea una sola vez; al terminar el programa se cierra con `JPAUtil.cerrar()`.

## 6. `HibernateLibroDao`

Con Hibernate no se escribe SQL para las operaciones básicas. Se trabaja con un **`EntityManager`**, que representa una conversación con la base de datos. Se crea uno por operación y **siempre se cierra**.

| Operación | Código | Qué hace |
|---|---|---|
| Buscar por clave | `em.find(LibroEntity.class, codigo)` | `SELECT` por clave primaria; devuelve `null` si no existe |
| Guardar | `em.persist(entidad)` | `INSERT` al confirmar la transacción |
| Borrar | `em.remove(entidad)` | `DELETE` al confirmar la transacción |
| Modificar | cambiar un atributo de una entidad leída | `UPDATE` al confirmar |
| Consultar | `em.createQuery("SELECT l FROM LibroEntity l ORDER BY l.titulo", LibroEntity.class)` | Consulta en JPQL |

**JPQL** es un lenguaje de consultas parecido a SQL, pero escrito sobre **clases y atributos** (`LibroEntity`, `l.titulo`), no sobre tablas y columnas. Fíjate en que **modificar no necesita ninguna orden**: Hibernate vigila las entidades que ha leído y, al confirmar la transacción, detecta los cambios y genera el `UPDATE`.

```java
@Override
public boolean cambiarEjemplares(String codigo, int ejemplares) {
    return enTransaccion(em -> {
        LibroEntity libro = em.find(LibroEntity.class, codigo);
        if (libro == null) {
            return false;
        }
        libro.setEjemplares(ejemplares);   // al confirmar, Hibernate detecta el cambio y hace el UPDATE
        return true;
    });
}
```

Las operaciones que modifican datos se hacen dentro de una **transacción** (apartado 6.5). Para no repetir `begin`, `commit` y `rollback` en cada método, hay un método auxiliar que recibe el trabajo a realizar como una función:

```java
private <T> T enTransaccion(Function<EntityManager, T> trabajo) {
    EntityManager em = JPAUtil.emf().createEntityManager();
    EntityTransaction tx = em.getTransaction();
    try {
        tx.begin();
        T resultado = trabajo.apply(em);
        tx.commit();
        return resultado;
    } catch (PersistenceException e) {
        if (tx.isActive()) {
            tx.rollback();
        }
        throw new AccesoDatosException("Error de persistencia: " + e.getMessage(), e);
    } finally {
        em.close();
    }
}
```

La función `trabajo` recibe el `EntityManager` y devuelve un resultado. El esquema es el mismo que el de JDBC: se confirma si todo va bien, se deshace si hay un error y el `finally` garantiza que el `EntityManager` se cierra.

### Consultas nativas

Las búsquedas por género (array) y por país del autor (JSON) usan operadores propios de PostgreSQL (`= ANY (...)`, `->`, `->>`) que JPQL no conoce. Para esos casos se utiliza **SQL nativo**, y se pide que el resultado se convierta en entidades:

```java
private static final String SQL_POR_GENERO =
        "SELECT * FROM libros WHERE ?1 = ANY (generos) ORDER BY titulo";

List<?> filas = em.createNativeQuery(SQL_POR_GENERO, LibroEntity.class)
        .setParameter(1, genero)
        .getResultList();
```

Los parámetros de una consulta nativa se numeran: `?1` es el primero. Aquí se ve un límite de los ORM: son cómodos para las operaciones habituales, pero cuando se quieren aprovechar las funciones específicas de la base de datos hay que recurrir a SQL.

## 7. Elegir la implementación

`DaoFactory` es el único lugar donde se decide qué implementación se usa. El resto de la aplicación solo trabaja con `LibroDao`:

```java
public static LibroDao crear(String tipo) {
    return switch (tipo) {
        case "jdbc" -> new JdbcLibroDao();
        case "hibernate" -> new HibernateLibroDao();
        default -> throw new IllegalArgumentException("Implementación desconocida: " + tipo
                + " (usa jdbc o hibernate)");
    };
}
```

Cambiar de tecnología es cambiar una palabra, no reescribir la aplicación. En proyectos reales esa decisión suele tomarse con un fichero de configuración, o con un framework de inyección de dependencias como Spring.

## 8. Probar el componente

`PruebaLibroDao` recibe **cualquier** `LibroDao` y comprueba su comportamiento: que crea, que no admite códigos repetidos, que devuelve lo que se guardó, que las búsquedas por array y JSON funcionan, que modificar y borrar un libro inexistente da `false`. Como el contrato es el mismo, **las mismas pruebas sirven para las dos implementaciones**. Es la gran ventaja de programar contra una interfaz.

| Orden | Qué hace |
|---|---|
| `mvn -q compile exec:java` | Pruebas y demostración con JDBC |
| `mvn -q compile exec:java "-Dexec.args=hibernate"` | Las mismas pruebas con Hibernate |

Con JDBC, la salida es la siguiente. Con Hibernate deben aparecer las mismas líneas de pruebas:

```text
Implementación: JdbcLibroDao

== Pruebas del contrato ==
  OK    crear
  OK    no admite códigos repetidos
  OK    buscar devuelve lo guardado
  OK    listar incluye el libro
  OK    buscar por género (array)
  OK    buscar por país del autor (JSON)
  OK    buscar un género que no existe
  OK    cambiar ejemplares
  OK    cambiar ejemplares de un libro que no existe
  OK    borrar
  OK    borrar dos veces devuelve false
  OK    buscar uno borrado
Todo correcto

== Demostración con el servicio ==
Libros de filosofía:
  L006 Niebla
Libros con autor de España: 8
L008: Nada {"autor": {"pais": "España", "nombre": "Carmen Laforet"}, "premio": "Nadal", "paginas": 280}
```

Hay un detalle que explica una línea de la prueba: PostgreSQL guarda los documentos `jsonb` con las claves ordenadas y sin espacios sobrantes (apartado 6.3). Por eso la prueba escribe el JSON ya en ese formato; si no, al comparar el libro leído con el guardado el texto no coincidiría.

## 9. Documentar el componente

Probar y **documentar** son parte del trabajo (criterio RA4 h)). Un componente sin documentación solo lo entiende quien lo escribió. Hay dos niveles:

**En el código**, con comentarios **Javadoc** (`/** ... */`) en las interfaces y en las clases públicas. Explican qué hace cada método y qué devuelve, sin repetir el código:

```java
/** @return false si no existe el libro */
boolean cambiarEjemplares(String codigo, int ejemplares);
```

Con `mvn javadoc:javadoc` se genera la documentación en HTML.

**En un fichero `README.md`**, en la raíz del proyecto, que es lo primero que lee cualquiera que lo descargue. Debe contener, como mínimo:

| Sección | Contenido |
|---|---|
| Descripción | Qué hace el componente, en dos o tres frases |
| Requisitos | JDK, Maven, PostgreSQL, base de datos y scripts que hay que ejecutar |
| Configuración | Variables de entorno (sin contraseñas reales) |
| Cómo ejecutar | Órdenes exactas para ejecutar y para probar |
| Estructura | Paquetes y clases, con su responsabilidad |
| Resultado de las pruebas | Qué pruebas existen y cómo se ve su salida |

El proyecto [`biblioteca-componente` (ZIP)](../descargas/ut6/06-componente/biblioteca-componente.zip) incluye un README que puedes tomar como modelo.

## 10. JDBC frente a Hibernate

¿Cuándo se usa cada uno? En una empresa se suelen combinar:

| | JDBC | Hibernate |
|---|---|---|
| **Código** | Más largo: SQL y conversiones a mano | Más corto en las operaciones habituales |
| **Control del SQL** | Total | Se delega en Hibernate; puede hacerse más difícil de predecir |
| **Funciones de PostgreSQL** | Directas | A veces requieren SQL nativo o configuración |
| **Curva de aprendizaje** | Baja | Mayor: sesiones, estados de las entidades, configuración |
| **Cambiar de base de datos** | Hay que revisar el SQL | Mucho más fácil si no se usa SQL nativo |
| **Casos habituales** | Informes, cargas masivas, consultas complejas | Aplicaciones con muchas operaciones sobre entidades |

No hay una opción mejor en abstracto: depende del proyecto. Lo importante es que, gracias a la interfaz, **la aplicación no cambia** cuando se cambia la tecnología.

## 11. Cómo estudiar el proyecto

El proyecto [`biblioteca-componente` (ZIP)](../descargas/ut6/06-componente/biblioteca-componente.zip) tiene varias clases. Este recorrido evita perderse.

1. Empieza por `LibroDao`: dice qué se puede hacer.
2. Compara `crear` y `cambiarEjemplares` en `JdbcLibroDao` y en `HibernateLibroDao`. ¿Cuánto SQL aparece en cada una?
3. Abre `LibroEntity` y relaciona cada atributo con una columna de la tabla.
4. Sigue desde `Main` cómo `DaoFactory` elige la implementación.
5. Lee `PruebaLibroDao` y piensa por qué no menciona ninguna tecnología concreta.

## 12. Laboratorio

Trabaja sobre [`biblioteca-componente` (ZIP)](../descargas/ut6/06-componente/biblioteca-componente.zip) con PostgreSQL arrancado.

1. Ejecuta las pruebas con JDBC y con Hibernate. Comprueba que el resultado es el mismo.
2. En `persistence.xml`, cambia `hibernate.show_sql` a `true` y vuelve a ejecutar con Hibernate. Localiza qué SQL genera `cambiarEjemplares`.
3. Rompe a propósito `buscarPorGenero` en una de las implementaciones (por ejemplo, haz que devuelva siempre una lista vacía). ¿Qué prueba falla? ¿Se ve afectada la otra implementación?
4. Añade al contrato el método `contar()`, que devuelve el número de libros, e impleméntalo en las dos clases.

## 13. Comprueba lo aprendido

1. ¿Qué ventaja tiene que la aplicación dependa de la interfaz `LibroDao` y no de una clase concreta?
2. ¿Por qué `Libro` es un `record` y `LibroEntity` una clase normal?
3. En `HibernateLibroDao.cambiarEjemplares` no hay ningún `UPDATE`. ¿Cómo sabe Hibernate que debe modificar la fila?
4. ¿Por qué las búsquedas por género y por país del autor usan SQL nativo?
5. ¿Qué debe contener el `README.md` de un componente? ¿Y los comentarios Javadoc?

## Práctica guiada

Descarga **[Práctica: componente de rutinas con JDBC y Hibernate (ZIP)](../descargas/ut6/practicas/practica-05-componente.zip)**. Te damos la interfaz, la implementación JDBC y las pruebas; tú completas la implementación con Hibernate y documentas el componente.
