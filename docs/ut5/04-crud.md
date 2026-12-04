# 5.4. CRUD y colecciones desde Java

!!! abstract "Al terminar este apartado sabrás"
    Crear y borrar colecciones e insertar, leer, modificar y borrar documentos desde Java. Criterios **RA5 d) y e)**.

!!! example "Descarga para este apartado"
    - [`mongo-crud` (ZIP)](../descargas/ut5/04-crud/mongo-crud.zip): proyecto completo; usa la base `biblioteca_demo_crud`, que borra al empezar

Ya sabes abrir una conexión. Ahora realizarás desde Java las mismas operaciones que hiciste en `mongosh`. Los nombres de los métodos coinciden casi siempre, de modo que lo nuevo es cómo se construyen los documentos, los filtros y los cambios.

![Operaciones CRUD sobre una colección](img/crud.svg)

## 1. Gestionar colecciones

El objeto `MongoDatabase` permite crear colecciones y consultar cuáles existen. Para borrar una, primero se obtiene y después se llama a `drop()`.

```java
db.createCollection("temporal");                  // crear

for (String nombre : db.listCollectionNames()) {  // listar
    System.out.println(nombre);
}

db.getCollection("temporal").drop();              // borrar
```

Si la colección ya existe con las mismas opciones, las versiones actuales del servidor no dan error ni la cambian. No cuentes con ello para saber si es nueva: consulta antes `listCollectionNames()`.

## 2. La clase `Document`

En Java, un documento se representa con la clase **`Document`**. Funciona como un `Map` que conserva el orden de los campos: cada entrada tiene un nombre y un valor.

La correspondencia entre la notación JSON y Java es esta:

| En JSON | En Java |
|---|---|
| `{ ... }` | `new Document(...)` |
| `"campo": valor` | `.append("campo", valor)` |
| `[ ... ]` | `List.of(...)` |
| Documento embebido | Un `Document` dentro de otro |

Para construir el libro se encadenan llamadas a `append`:

```java
Document libro = new Document("titulo", "Niebla")
        .append("ejemplares", 4)
        .append("generos", List.of("novela"))
        .append("autor", new Document("nombre", "Miguel de Unamuno"));
```

Para leer sus valores se usan métodos que indican el tipo esperado:

```java
String titulo = libro.getString("titulo");
int ejemplares = libro.getInteger("ejemplares");
List<String> generos = libro.getList("generos", String.class);
Document autor = libro.get("autor", Document.class);
```

!!! warning "Campos que faltan"
    Como el esquema es flexible, un campo puede no existir. `getString` devuelve entonces `null`, y asignar a un `int` el resultado de `getInteger` provoca un error. Puedes indicar un valor por defecto: `libro.getInteger("ejemplares", 0)`.

## 3. Insertar documentos

`insertOne` guarda un documento. Si no tiene `_id`, el driver genera un `ObjectId`, que puedes recuperar del **objeto resultado**.

```java
InsertOneResult resultado = libros.insertOne(libro);
ObjectId id = resultado.getInsertedId().asObjectId().getValue();
```

Para insertar varios se pasa una lista:

```java
libros.insertMany(List.of(doc1, doc2));
```

El `ObjectId` se muestra al usuario como un texto de 24 caracteres (`id.toHexString()`). Para volver a buscar con ese texto hay que reconstruir el objeto: `new ObjectId(texto)`.

## 4. Leer documentos

Para indicar qué documentos se quieren se construye un **filtro** con la clase `Filters`. `Filters.eq` (*equals*, igual a) es el más habitual.

`find` no devuelve directamente una lista, sino un objeto `FindIterable` que va entregando los resultados. Puedes pedir el primero con `first()` o recorrerlos todos con un bucle `for`.

```java
Document uno = libros.find(Filters.eq("_id", id)).first();   // null si no existe

for (Document d : libros.find()) {
    System.out.println(d.toJson());
}
```

El método `toJson()` convierte el documento en texto, útil para ver su contenido mientras desarrollas.

## 5. Modificar documentos

Una modificación necesita un filtro y la descripción del cambio. Los cambios se construyen con la clase `Updates`, cuyos métodos corresponden a los operadores de la consola: `set` es `$set`, `inc` es `$inc` y `push` es `$push`. Con `combine` se aplican varios a la vez.

```java
UpdateResult r = libros.updateOne(
        Filters.eq("_id", id),
        Updates.combine(Updates.set("anio", 1914),
                        Updates.inc("ejemplares", -1)));
```

El objeto `UpdateResult` informa de lo sucedido:

```java
r.getMatchedCount();    // cuántos documentos cumplían el filtro
r.getModifiedCount();   // cuántos han cambiado realmente
```

### Sustituir un documento entero

`replaceOne` no cambia campos sueltos: **sustituye el documento completo** y solo conserva el `_id`. Los campos que no incluyas desaparecen.

```java
libros.replaceOne(Filters.eq("_id", id), documentoNuevo);
```

## 6. Borrar documentos

El borrado solo necesita el filtro, y el resultado indica cuántos documentos se han eliminado.

```java
DeleteResult r = libros.deleteOne(Filters.eq("_id", id));
System.out.println(r.getDeletedCount());   // 0 si no había ninguno

libros.deleteMany(Filters.eq("ejemplares", 0));
```

!!! danger "El filtro vacío"
    `deleteMany(new Document())` borra **todos** los documentos de la colección.

## 7. Evitar valores repetidos

Un **índice** es una estructura auxiliar que la base de datos mantiene para localizar documentos sin revisar la colección entera. Además, un **índice único** impide que un valor se repita. El campo `_id` ya tiene uno; para el ISBN hay que crearlo.

```java
libros.createIndex(Indexes.ascending("isbn"), new IndexOptions().unique(true));
```

A partir de ese momento, intentar insertar un ISBN existente lanza `MongoWriteException`. Se comprueba la categoría del error para distinguir este caso de otros:

```java
try {
    libros.insertOne(new Document("isbn", "222"));
} catch (MongoWriteException e) {
    if (e.getError().getCategory() == ErrorCategory.DUPLICATE_KEY) {
        System.out.println("Ese ISBN ya existe");
    } else {
        throw e;
    }
}
```

## 8. Resumen de operaciones

La tabla relaciona lo que ya conoces de la consola con su equivalente en Java.

| Operación | `mongosh` | Java |
|---|---|---|
| Insertar | `insertOne`, `insertMany` | Los mismos |
| Leer | `find`, `findOne` | `find(filtro)`, `find(filtro).first()` |
| Modificar | `updateOne`, `updateMany` | Los mismos, con `Updates` |
| Sustituir | `replaceOne` | `replaceOne` |
| Borrar | `deleteOne`, `deleteMany` | Los mismos |
| Borrar colección | `db.c.drop()` | `db.getCollection("c").drop()` |

## 9. Recorrido por el proyecto

El proyecto [`mongo-crud` (ZIP)](../descargas/ut5/04-crud/mongo-crud.zip) realiza las operaciones en orden, cada una en su propio método:

| Método | Qué demuestra |
|---|---|
| `colecciones` | Crear y listar colecciones |
| `insertar` | `insertOne`, `insertMany` y el `ObjectId` generado |
| `leer` | Buscar por `_id` y recorrer todos |
| `modificar` | `updateOne`, `updateMany` y sus contadores |
| `sustituir` | `replaceOne` |
| `claveRepetida` | Índice único y control del error |
| `borrar` | `deleteOne` y `deleteMany` |
| `borrarColeccion` | Eliminar una colección |

## 10. Laboratorio

Ejecuta el proyecto [`mongo-crud` (ZIP)](../descargas/ut5/04-crud/mongo-crud.zip) con `mvn -q clean compile exec:java` y relaciona cada bloque de la salida con su método. Antes de leer los pasos 4 y 7 de la salida, **escribe tu predicción** de las cifras que van a aparecer.

## 11. Comprueba lo aprendido

1. ¿Qué devuelve `find(filtro).first()` si no hay coincidencias? ¿Qué pasa si llamas a `toJson()` sobre ese resultado?
2. ¿En qué se diferencian `updateOne` con `$set` y `replaceOne`?
3. ¿Cómo sabe tu programa que un borrado no ha encontrado nada?
4. ¿Para qué sirve un índice único?

## Práctica guiada

Descarga **[Práctica: CRUD de socios desde Java (ZIP)](../descargas/ut5/practicas/practica-04-crud.zip)**. Incluye el enunciado en PDF y el proyecto de partida.
