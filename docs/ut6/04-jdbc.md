# 6.4. Persistencia con JDBC

!!! abstract "Al terminar este apartado sabrás"
    Conectar un programa Java con PostgreSQL y cerrar la conexión, guardar y recuperar objetos simples y objetos estructurados (con enumerados, tipos compuestos, arrays y JSON), y consultar y modificar los datos desde Java. Criterios **RA4 b), c) y d)**, y parte de **RA4 e) y f)**.

!!! example "Descargas para este apartado"
    - [`jdbc-conexion` (ZIP)](../descargas/ut6/04-jdbc/jdbc-conexion.zip): abrir la conexión, comprobarla y tratar los errores
    - [`jdbc-objetos` (ZIP)](../descargas/ut6/04-jdbc/jdbc-objetos.zip): `LibroDao` y `SocioDao`, con todas las conversiones

En la UT2 trabajaste con **JDBC** y MySQL. JDBC es una API estándar, así que todo lo que sabes sigue siendo válido: `Connection`, `PreparedStatement`, `ResultSet`, la gestión de errores. Cambian dos cosas: el **driver** y el hecho de que ahora las columnas contienen tipos que JDBC no conoce de forma nativa (enumerados, compuestos, arrays y JSON), por lo que hay que indicar cómo convertirlos.

## 1. El driver de PostgreSQL

Un **driver** es la librería que traduce las llamadas de la API JDBC al protocolo del servidor. El de PostgreSQL se llama **pgjdbc** y se añade al proyecto como una dependencia de Maven:

```xml
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <version>42.7.15</version>
</dependency>
```

![El programa solo conoce la API JDBC; el driver habla con PostgreSQL](img/jdbc-arquitectura.svg)

Tu código solo usa las interfaces de `java.sql`. Cambiar de base de datos supone cambiar el driver y la URL, aunque el SQL específico de PostgreSQL (los tipos propios y JSON) no funcionará en otras bases de datos.

## 2. La URL de conexión

La **URL JDBC** identifica el servidor y la base de datos:

```text
jdbc:postgresql://localhost:5432/biblioteca
└──┬──┘ └───┬───┘   └───┬───┘ └─┬─┘ └───┬────┘
 protocolo driver    equipo   puerto  base de datos
```

El usuario y la contraseña se entregan aparte. La clase `Conexion` del proyecto [`jdbc-conexion` (ZIP)](../descargas/ut6/04-jdbc/jdbc-conexion.zip) concentra los tres datos en un único sitio y permite cambiarlos con variables de entorno, para que la contraseña **no esté escrita en el código**:

```java
public static final String URL =
        System.getenv().getOrDefault("PG_URL", "jdbc:postgresql://localhost:5432/biblioteca");
public static final String USUARIO =
        System.getenv().getOrDefault("PG_USER", "alumno");
public static final String PASSWORD =
        System.getenv().getOrDefault("PG_PASSWORD", "CAMBIAR_PASSWORD");

public static Connection abrir() throws SQLException {
    return DriverManager.getConnection(URL, USUARIO, PASSWORD);
}
```

`getOrDefault` devuelve el valor de la variable de entorno si existe y, si no, el valor por defecto. Al ejecutar tus proyectos tendrás que definir `PG_PASSWORD` con tu contraseña real, como hiciste en [Preparar el equipo](00-instalacion.md).

## 3. Abrir y cerrar la conexión

Abrir una conexión es costoso y consume recursos del servidor, que admite un número limitado de ellas. Por eso hay que **cerrarla siempre**, incluso cuando se produce un error. La forma segura es `try-with-resources`: Java cierra automáticamente lo que se declara entre paréntesis al terminar el bloque.

```java
try (Connection conn = Conexion.abrir()) {
    System.out.println("Conexión abierta. ¿Válida? " + conn.isValid(2));
    // ... trabajar con la base de datos ...
} catch (SQLException e) {
    System.out.println("No se pudo trabajar con la base de datos");
}
// aquí la conexión ya está cerrada
```

`isValid(2)` pregunta al servidor si la conexión funciona y espera como máximo 2 segundos. El mismo mecanismo se aplica a los `PreparedStatement` y a los `ResultSet`: todo lo que se abre se cierra, y se hace con `try-with-resources`.

!!! info "Conexiones en aplicaciones reales"
    Abrir una conexión por operación, como hacemos en estos apuntes, es suficiente para aprender. Las aplicaciones de empresa usan un **pool de conexiones** (por ejemplo, HikariCP): un conjunto de conexiones ya abiertas que se prestan y se devuelven. El código de las consultas no cambia.

## 4. Errores de conexión

Todos los fallos de JDBC se comunican con `SQLException`. Además del mensaje, contiene el **SQLState**, un código de cinco caracteres definido por el estándar SQL que identifica el tipo de error con independencia del idioma. Se obtiene con `e.getSQLState()`.

| SQLState | Significado | Qué comprobar |
|---|---|---|
| `08001` | No se puede alcanzar el servidor | ¿Está arrancado? ¿Host y puerto correctos? |
| `28P01` | Contraseña incorrecta | `PG_PASSWORD` y el usuario |
| `3D000` | La base de datos no existe | El nombre al final de la URL |
| `42P01` | La tabla no existe | ¿Has ejecutado `01-esquema.sql`? |
| `23505` | Clave duplicada | Se intenta repetir una clave única |
| `23503` | Violación de clave ajena | La fila referenciada no existe |
| `23514` | Se incumple un `CHECK` | El valor no cumple la condición de la tabla |

Los mensajes del driver son parecidos a `FATAL: password authentication failed for user "alumno"` o `Connection to localhost:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections`. Pueden variar entre versiones, pero el SQLState se mantiene. Por eso en el proyecto se traduce el código a una explicación comprensible:

```java
private static String explicar(String sqlState) {
    return switch (sqlState) {
        case "28P01" -> "usuario o contraseña incorrectos";
        case "3D000" -> "la base de datos no existe";
        case "08001", "08006" -> "no se alcanza el servidor: ¿está arrancado? ¿host y puerto correctos?";
        case "42P01" -> "la tabla no existe: ¿has ejecutado 01-esquema.sql?";
        default -> "consulta el código SQLState en la documentación de PostgreSQL";
    };
}
```

## 5. Ejecutar el proyecto de conexión

Con el servidor arrancado y `PG_PASSWORD` definida, ejecuta desde la carpeta de [`jdbc-conexion` (ZIP)](../descargas/ut6/04-jdbc/jdbc-conexion.zip):

```bash
mvn -q clean compile exec:java
```

```text
Conectando a jdbc:postgresql://localhost:5432/biblioteca como alumno
Conexión abierta. ¿Válida? true
Base de datos: biblioteca
Usuario:       alumno
Servidor:      PostgreSQL 16.15 ...
Tablas del esquema public:
  - libros
  - prestamos
  - socios
Conexión cerrada.
```

La versión del servidor será la que tengas instalada. El programa no modifica nada.

## 6. Objetos simples

Un objeto **simple** es el que se corresponde casi directamente con una fila de columnas básicas. Un `Libro` es un buen ejemplo: código, título, año y ejemplares. Para trabajar con objetos se utiliza el patrón **DAO** (UT3): una clase que reúne las operaciones de acceso a datos de un tipo de objeto y oculta el SQL al resto del programa.

```java
public record Libro(String codigo, String titulo, int anio, int ejemplares,
                    List<String> generos, String detalles) { }
```

Un `record` es una clase inmutable y compacta. Además de los datos básicos, este libro tiene una lista de géneros (un array en la base de datos) y los detalles en JSON, que aquí se guardan como texto. En el proyecto [`jdbc-objetos` (ZIP)](../descargas/ut6/04-jdbc/jdbc-objetos.zip), `LibroDao` no abre la conexión: la recibe en el constructor y no la cierra, porque quien la abre es quien decide cuándo cerrarla.

### 6.1. Guardar un objeto

Se usa siempre `PreparedStatement` con parámetros `?`, nunca se construye el SQL concatenando texto. Así se evita la **inyección de SQL**, uno de los ataques más habituales, y no hay que preocuparse de comillas ni de formatos.

```java
private static final String SQL_INSERTAR = """
        INSERT INTO libros (codigo, titulo, anio, ejemplares, generos, detalles)
        VALUES (?, ?, ?, ?, ?, ?::jsonb)
        """;

public void insertar(Libro libro) throws SQLException {
    try (PreparedStatement ps = conn.prepareStatement(SQL_INSERTAR)) {
        ps.setString(1, libro.codigo());
        ps.setString(2, libro.titulo());
        ps.setInt(3, libro.anio());
        ps.setInt(4, libro.ejemplares());
        ps.setArray(5, conn.createArrayOf("text", libro.generos().toArray(new String[0])));
        ps.setString(6, libro.detalles());
        ps.executeUpdate();
    }
}
```

Dos conversiones merecen atención:

- **El array** no se pasa como texto: se crea con `conn.createArrayOf("text", ...)`, indicando el tipo de los elementos y un array de Java con los valores.
- **El JSON** se envía como texto y se convierte con `?::jsonb` en la propia orden. Sin la conversión, PostgreSQL rechaza el valor porque un texto y un `jsonb` son tipos distintos:

    ```text
    ERROR: column "detalles" is of type jsonb but expression is of type character varying
    ```

### 6.2. Recuperar un objeto

`buscar` devuelve un `Optional`: contiene el libro si existe y está vacío si no hay ninguna fila. El método `mapear` convierte la fila actual en un objeto. Un array de PostgreSQL llega como `java.sql.Array`, y se obtiene su contenido con `getArray()`:

```java
private static Libro mapear(ResultSet rs) throws SQLException {
    Array generos = rs.getArray("generos");
    return new Libro(
            rs.getString("codigo"),
            rs.getString("titulo"),
            rs.getInt("anio"),
            rs.getInt("ejemplares"),
            List.of((String[]) generos.getArray()),
            rs.getString("detalles"));
}
```

`getArray()` devuelve un `Object`, por eso se convierte con `(String[])`. Una columna `jsonb` se lee como texto con `getString`.

## 7. Objetos estructurados

Un objeto **estructurado** contiene otros datos compuestos: un socio tiene un estado (enumerado), un domicilio (tipo compuesto) y una lista de teléfonos (array). En Java se representan con tipos que se corresponden uno a uno con los de la base de datos:

| PostgreSQL | Java | Cómo se envía |
|---|---|---|
| `estado_socio` (enumerado) | `enum EstadoSocio` | Texto, con `CAST(? AS estado_socio)` |
| `direccion` (compuesto) | `record Direccion` | Tres parámetros, con `ROW(?, ?, ?)::direccion` |
| `text[]` (array) | `List<String>` | `createArrayOf("text", ...)` |

![Conversión entre un objeto Java y una fila de PostgreSQL](img/conversion-objeto-fila.svg)

JDBC no sabe construir un enumerado ni un tipo compuesto a partir de un parámetro. El truco consiste en enviar los datos como valores simples y que **sea el propio SQL quien los convierta**. En `SocioDao.insertar`:

```java
private static final String SQL_INSERTAR = """
        INSERT INTO socios (nombre, estado, domicilio, telefonos)
        VALUES (?, CAST(? AS estado_socio), ROW(?, ?, ?)::direccion, ?)
        RETURNING id
        """;

public int insertar(Socio socio) throws SQLException {
    try (PreparedStatement ps = conn.prepareStatement(SQL_INSERTAR)) {
        ps.setString(1, socio.nombre());
        ps.setString(2, socio.estado().valorBd());
        ps.setString(3, socio.domicilio().calle());
        ps.setString(4, socio.domicilio().ciudad());
        ps.setString(5, socio.domicilio().cp());
        ps.setArray(6, conn.createArrayOf("text", socio.telefonos().toArray(new String[0])));
        try (ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt("id");
        }
    }
}
```

Fíjate en tres detalles:

- El estado se envía como texto en minúsculas (`valorBd()` convierte `ACTIVO` en `activo`), porque los valores del enumerado en la base de datos son `activo`, `sancionado` y `baja`. Sin `CAST`, PostgreSQL protesta porque un texto no es un enumerado: `column "estado" is of type estado_socio but expression is of type character varying`.
- El domicilio son **tres parámetros** dentro de `ROW(...)`, en el mismo orden en que se declararon los campos del tipo.
- La orden termina con `RETURNING id`. Como devuelve una fila, se ejecuta con `executeQuery` y se lee el `id` que la base de datos ha generado, para que el objeto sepa cuál es su identificador.

Para **leer**, los campos del tipo compuesto se piden por separado con la notación `(domicilio).campo`, y luego se reconstruye el objeto:

```java
private static final String SELECT = """
        SELECT id, nombre, estado,
               (domicilio).calle AS calle, (domicilio).ciudad AS ciudad, (domicilio).cp AS cp,
               telefonos
        FROM socios
        """;

private static Socio mapear(ResultSet rs) throws SQLException {
    Array telefonos = rs.getArray("telefonos");
    return new Socio(
            rs.getInt("id"),
            rs.getString("nombre"),
            EstadoSocio.desdeBd(rs.getString("estado")),
            new Direccion(rs.getString("calle"), rs.getString("ciudad"), rs.getString("cp")),
            List.of((String[]) telefonos.getArray()));
}
```

El estado llega como texto y se convierte de nuevo en el `enum` con `EstadoSocio.desdeBd`. Esta es la parte más habitual de un acceso a datos: **convertir entre dos modelos**, el de objetos y el de la base de datos, en un único lugar.

## 8. Consultas

El mismo patrón sirve para cualquier consulta: se prepara la orden, se asignan los parámetros y se recorre el resultado. Estas son las dos consultas especiales de `LibroDao`, una por array y otra por el contenido del documento JSON:

```java
private static final String SQL_POR_GENERO =
        "SELECT " + COLUMNAS + " FROM libros WHERE ? = ANY (generos) ORDER BY titulo";
private static final String SQL_POR_PAIS =
        "SELECT " + COLUMNAS + " FROM libros WHERE detalles -> 'autor' ->> 'pais' = ? ORDER BY titulo";
```

Las dos reciben un texto como parámetro y devuelven una lista de libros. Para no repetir código, el DAO tiene un método auxiliar que prepara, ejecuta y recorre el resultado:

```java
private List<Libro> consultaConTexto(String sql, String valor) throws SQLException {
    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, valor);
        try (ResultSet rs = ps.executeQuery()) {
            List<Libro> libros = new ArrayList<>();
            while (rs.next()) {
                libros.add(mapear(rs));
            }
            return libros;
        }
    }
}
```

!!! warning "El operador `?` y JDBC"
    En JDBC, el símbolo `?` marca un parámetro. El operador de PostgreSQL `detalles ? 'premio'` lo confunde. Hay dos soluciones: escribirlo duplicado (`??`) o, mejor, usar la función equivalente `jsonb_exists(detalles, 'premio')`, que no tiene este problema.

## 9. Modificar objetos almacenados

Las modificaciones usan `executeUpdate`, que devuelve el **número de filas afectadas**. Es la forma de saber si el objeto existía:

```java
public boolean cambiarEjemplares(String codigo, int ejemplares) throws SQLException {
    try (PreparedStatement ps = conn.prepareStatement(SQL_EJEMPLARES)) {
        ps.setInt(1, ejemplares);
        ps.setString(2, codigo);
        return ps.executeUpdate() == 1;
    }
}
```

Devuelve `true` si se ha modificado la fila y `false` si no existía el libro. Con los tipos de PostgreSQL se puede modificar **solo una parte** del objeto, sin leerlo y volver a escribirlo entero. En el DAO hay un ejemplo con cada tipo:

| Qué se modifica | Orden SQL |
|---|---|
| Un campo del compuesto | `UPDATE socios SET domicilio.ciudad = ? WHERE id = ?` |
| El enumerado | `UPDATE socios SET estado = CAST(? AS estado_socio) WHERE id = ?` |
| Añadir a un array | `UPDATE socios SET telefonos = array_append(telefonos, ?) WHERE id = ?` |
| Un campo del JSON | `UPDATE libros SET detalles = jsonb_set(detalles, '{paginas}', to_jsonb(?::integer)) WHERE codigo = ?` |

En la última, `to_jsonb(?::integer)` convierte el número recibido en un valor JSON para entregárselo a `jsonb_set`.

## 10. Ejecutar el proyecto de objetos

Descarga [`jdbc-objetos` (ZIP)](../descargas/ut6/04-jdbc/jdbc-objetos.zip) y ejecútalo como el anterior. `Main` recorre las operaciones de los dos DAO y **borra lo que crea**, así que puedes repetirlo.

```text
== Libros: objeto simple con array y JSON ==
Insertado: Libro[codigo=L009, titulo=El árbol de la ciencia, anio=1911, ejemplares=2, generos=[novela, filosofía], detalles={"autor": {"pais": "España", "nombre": "Pío Baroja"}, "paginas": 330}]
Libros de filosofía:
  L009 El árbol de la ciencia
  L006 Niebla
Número de libros de autores de España: 9
Ejemplares: 5 · detalles: {"autor": {"pais": "España", "nombre": "Pío Baroja"}, "paginas": 345}
Borrado: true · borrar otra vez: false

== Socios: objeto estructurado con enumerado, tipo compuesto y array ==
Socio guardado con id 6: Socio[id=6, nombre=Elena Mora, estado=ACTIVO, domicilio=Direccion[calle=Calle Olmo 9, ciudad=Leganés, cp=28911], telefonos=[633400500]]
Tras modificar: Socio[id=6, nombre=Elena Mora, estado=SANCIONADO, domicilio=Direccion[calle=Calle Olmo 9, ciudad=Fuenlabrada, cp=28911], telefonos=[633400500, 644500600]]
Socios sancionados:
  3 Marta Gil
  6 Elena Mora
Borrado: true
```

El identificador del socio (`id 6`) puede ser distinto en tu equipo. Lo asigna una secuencia que no retrocede al borrar filas, de modo que si ejecutas `Main` varias veces verás `7`, `8`... Las claves generadas **no se reutilizan**.

## 11. Laboratorio

Trabaja sobre [`jdbc-objetos` (ZIP)](../descargas/ut6/04-jdbc/jdbc-objetos.zip).

1. Ejecuta `Main` y relaciona cada línea de la salida con el método que la produce.
2. En `SocioDao.insertar`, quita `CAST(? AS estado_socio)` y deja solo `?`. Ejecuta y copia el error. Vuelve a dejarlo como estaba.
3. Cambia `PG_PASSWORD` por una contraseña incorrecta y ejecuta `jdbc-conexion`. ¿Qué SQLState aparece?
4. Añade a `SocioDao` un método `buscarPorCiudad(String ciudad)` que use `(domicilio).ciudad = ?`. Pruébalo desde `Main`.

## 12. Comprueba lo aprendido

1. ¿Por qué se usa `PreparedStatement` con `?` en lugar de concatenar valores en el SQL?
2. ¿Para qué sirve `try-with-resources` en las conexiones? ¿Qué ocurre si no se cierran?
3. ¿Cómo se envía un enumerado de PostgreSQL desde Java? ¿Por qué no basta con `setString`?
4. ¿Cuál es la diferencia entre `getString` y `getArray`? ¿Cuándo usas cada una?
5. ¿Cómo sabes si `UPDATE` ha modificado alguna fila?

## Práctica guiada

Descarga **[Práctica: clientes del gimnasio con JDBC (ZIP)](../descargas/ut6/practicas/practica-03-jdbc.zip)**. Incluye el enunciado en PDF y el proyecto de partida.
