# 5.6. Componente de acceso a datos

!!! abstract "Al terminar este apartado sabrás"
    Encapsular el acceso a MongoDB en un componente con interfaz, probarlo e integrarlo en una aplicación. Criterio **RA6 g)**.

!!! example "Descarga para este apartado"
    - [`mongo-componente` (ZIP)](../descargas/ut5/06-componente/mongo-componente.zip): aplicación por capas completa

En los ejemplos anteriores el código de MongoDB estaba junto a `main`. Eso sirve para aprender una operación, pero en una aplicación real mezclar menú, reglas y acceso a datos hace que cualquier cambio afecte a todo y que sea difícil probar cada parte.

## 1. Qué vamos a construir

Como viste en la UT3, un **componente** es una pieza de software con una función clara, que ofrece sus operaciones a través de un **contrato** y oculta cómo las realiza. Nuestro componente gestionará libros, y la aplicación se organizará en capas:

![Menú, servicio, interfaz DAO y sus dos implementaciones](img/capas.svg)

| Paquete | Clases | Responsabilidad |
|---|---|---|
| `model` | `Libro`, `Autor` | Representar los datos |
| `dao` | `LibroDao`, `MongoLibroDao`, `MemoriaLibroDao` | Guardar y recuperar |
| `service` | `LibroService` | Validar y aplicar reglas |
| `ui` | `Menu` | Pedir datos y mostrar resultados |
| `util` | `MongoUtil` | Crear la conexión |

La regla es que **cada capa solo conoce la de debajo**, y que de MongoDB solo saben `MongoLibroDao`, `MongoUtil` y la clase que arranca la aplicación.

## 2. El modelo

Las clases del modelo representan los datos del problema. Se escriben como **`record`**: un tipo de clase para datos en la que Java genera automáticamente el constructor, los métodos de lectura (`titulo()`, `autor()`), `equals`, `hashCode` y `toString`.

```java
public record Autor(String nombre, String pais) { }

public record Libro(String codigo, String titulo, int anio, Autor autor,
                    List<String> generos, int ejemplares) { }
```

Observa que `Libro` contiene un `Autor` y una lista de géneros: la misma forma que tiene el documento.

## 3. El contrato

El patrón **DAO** (*Data Access Object*, objeto de acceso a datos) reúne en un objeto las operaciones de persistencia. La **interfaz** declara qué se puede hacer, sin decir cómo.

```java
public interface LibroDao {
    boolean crear(Libro libro);
    Optional<Libro> buscarPorCodigo(String codigo);
    List<Libro> listar();
    List<Libro> buscarPorAutor(String nombreAutor);
    boolean cambiarEjemplares(String codigo, int ejemplares);
    boolean borrar(String codigo);
}
```

Tres decisiones de diseño:

- **No aparece nada de MongoDB**: ni `Document` ni `Filters`.
- El DAO **devuelve objetos y valores**, no imprime. Mostrar es tarea del menú.
- Los métodos comunican el resultado: `false` si no se pudo hacer, y `Optional<Libro>`, un contenedor que puede estar vacío, cuando puede no haber libro.

## 4. De objeto a documento

Con el ORM de la UT4, Hibernate traducía entre objetos y filas. Aquí escribimos nosotros la traducción, y la dejamos en un único lugar: dos métodos privados de `MongoLibroDao`.

```java
private Document aDocumento(Libro l) {
    return new Document("_id", l.codigo())
            .append("titulo", l.titulo())
            .append("anio", l.anio())
            .append("autor", new Document("nombre", l.autor().nombre())
                    .append("pais", l.autor().pais()))
            .append("generos", l.generos())
            .append("ejemplares", l.ejemplares());
}
```

El método `aLibro(Document d)` hace el camino inverso. Si mañana cambia la estructura del documento, solo habrá que tocar estos dos métodos.

## 5. La implementación con MongoDB

Cada método del contrato se resuelve con las operaciones que ya conoces. El constructor recibe la base de datos desde fuera, de modo que el DAO no decide a qué servidor conectarse.

```java
public class MongoLibroDao implements LibroDao {

    private final MongoCollection<Document> libros;

    public MongoLibroDao(MongoDatabase db) {
        this.libros = db.getCollection("libros");
    }

    @Override
    public boolean borrar(String codigo) {
        return libros.deleteOne(Filters.eq("_id", codigo)).getDeletedCount() == 1;
    }
    // ... resto de métodos
}
```

Al crear, un código repetido no se propaga como excepción de MongoDB: el DAO la captura y devuelve `false`, un resultado que cualquier capa entiende.

## 6. Una implementación sin base de datos

`MemoriaLibroDao` cumple el mismo contrato guardando los libros en un `Map`. El servicio y el menú funcionan igual con cualquiera de las dos, porque solo conocen la interfaz. Se elige en una línea:

```java
LibroDao dao = new MongoLibroDao(cliente.getDatabase("biblioteca_docs"));
// LibroDao dao = new MemoriaLibroDao();
LibroService servicio = new LibroService(dao);
```

Entregar a un objeto las piezas que necesita, en lugar de que las cree él, se llama **inyección de dependencias**.

## 7. El servicio y el recorrido de un alta

El **servicio** contiene las reglas de la aplicación, como que los ejemplares no pueden ser negativos. Así la regla se cumple sea cual sea la interfaz de usuario y el almacenamiento.

El diagrama sigue un alta desde que el usuario escribe los datos:

```mermaid
sequenceDiagram
    participant M as Menu
    participant S as LibroService
    participant D as MongoLibroDao
    participant B as MongoDB
    M->>S: alta(libro)
    S->>S: valida los datos
    S->>D: crear(libro)
    D->>D: aDocumento(libro)
    D->>B: insertOne(documento)
    B-->>D: confirmación
    D-->>S: true
    S-->>M: "Libro guardado"
```

## 8. Probar el componente

La clase `PruebaLibroDao`, del proyecto [`mongo-componente` (ZIP)](../descargas/ut5/06-componente/mongo-componente.zip), recibe **cualquier** `LibroDao` y comprueba su comportamiento: que no admite códigos repetidos, que devuelve lo que se guardó o que borrar dos veces da `false`. Como el contrato es el mismo, las pruebas sirven para las dos implementaciones.

| Orden | Qué hace |
|---|---|
| `mvn -q clean compile exec:java` | Menú sobre MongoDB |
| `mvn -q compile exec:java "-Dexec.args=pruebas"` | Pruebas sobre MongoDB |
| `mvn -q compile exec:java "-Dexec.args=memoria"` | Menú sin servidor |
| `mvn -q compile exec:java "-Dexec.args=memoria pruebas"` | Pruebas sin servidor |

El menú usa la colección `libros` de `biblioteca_docs`. El alta pide un único género, y la aplicación espera documentos con la estructura de los datos de ejemplo, incluido `autor`.

## 9. Cómo estudiar el proyecto

El proyecto [`mongo-componente` (ZIP)](../descargas/ut5/06-componente/mongo-componente.zip) tiene varias clases. Este recorrido evita perderse.

1. Empieza por `LibroDao`: dice qué se puede hacer.
2. Sigue un alta desde `Menu` hasta `MongoLibroDao`, con el diagrama al lado.
3. Compara las dos implementaciones método a método.
4. Rompe a propósito un método de `MemoriaLibroDao` y observa qué prueba falla.

## 10. Comprueba lo aprendido

1. ¿Qué clases habría que cambiar para pasar de MongoDB a MySQL?
2. ¿Por qué la validación de ejemplares negativos está en el servicio y no en el menú?
3. ¿Qué ocurriría al leer un libro guardado sin el campo `autor`? ¿Cómo lo evitarías?
4. ¿Qué ventaja tiene que las pruebas reciban la interfaz y no una clase concreta?

## Práctica guiada

Descarga **[Práctica: componente de socios (ZIP)](../descargas/ut5/practicas/practica-06-componente.zip)**. Te damos la interfaz y las pruebas; tú escribes la implementación.
