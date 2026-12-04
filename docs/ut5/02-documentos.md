# 5.2. Documentos y colecciones

!!! abstract "Al terminar este apartado sabrás"
    Describir cómo organiza MongoDB los datos, crear y borrar colecciones, trabajar con documentos desde `mongosh` y decidir cómo diseñarlos. Criterios **RA5 d) y e)**.

!!! example "Descarga para este apartado"
    - [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip): `datos.js` (8 libros), `ejemplos-mongosh.js` y `modelado.js`

Antes de programar conviene manejar la base de datos directamente. Así se ven con claridad los conceptos y se comprueba el resultado de cada orden sin depender de código Java.

## 1. Cómo se organizan los datos

MongoDB ordena la información en cuatro niveles, cada uno contenido en el anterior:

![Servidor, bases de datos, colecciones, documentos y campos](img/jerarquia.svg)

| Nivel | Qué es | En la biblioteca |
|---|---|---|
| **Servidor** | El programa `mongod` en marcha | `localhost:27017` |
| **Base de datos** | Contenedor de colecciones de una aplicación | `biblioteca_docs` |
| **Colección** | Grupo de documentos del mismo tipo | `libros`, `socios` |
| **Documento** | Un elemento concreto | Un libro |
| **Campo** | Un dato del documento, con nombre y valor | `titulo: "Niebla"` |

## 2. El documento

El documento es la pieza básica. Conviene distinguir cómo lo escribimos nosotros y cómo lo guarda el servidor.

### 2.1. JSON: la forma de escribirlo

Los documentos se escriben con la notación **JSON** que trabajaste en la UT1. Recuerda sus reglas:

- Un objeto va entre llaves `{ }` y contiene pares `"nombre": valor`, separados por comas.
- Una lista (*array*) va entre corchetes `[ ]`.
- Los textos van entre comillas; los números, `true`, `false` y `null`, sin ellas.

![Partes de un documento](img/documento.svg)

En `mongosh` se permite, además, escribir los nombres de campo sin comillas: `{ titulo: "Niebla" }`.

### 2.2. BSON: la forma de guardarlo

Internamente MongoDB convierte cada documento a **BSON** (*Binary JSON*). Es un formato binario, más rápido de recorrer, que añade tipos que JSON no tiene.

| Tipo | Ejemplo en `mongosh` | Observación |
|---|---|---|
| Texto (*string*) | `"Niebla"` | |
| Entero | `1914` | |
| Decimal | `19.95` | Para dinero existe `Decimal128` |
| Booleano | `true` | |
| Fecha | `ISODate("2026-12-04")` | Tipo propio de BSON |
| Array | `["novela", "realismo"]` | |
| Documento embebido | `{ nombre: "Ana" }` | |
| Identificador | `ObjectId("...")` | Tipo propio de BSON |

### 2.3. El campo `_id`

Todo documento tiene un campo **`_id`** que lo identifica y no puede repetirse dentro de su colección; equivale a la clave primaria. Puedes asignarlo tú (`"L001"`) o dejar que MongoDB genere un **`ObjectId`**, un identificador de 12 bytes que incluye la fecha de creación y se muestra como 24 caracteres.

!!! warning "Mayúsculas y tipos"
    `titulo` y `Titulo` son campos distintos, y el número `1914` no es igual al texto `"1914"`.

## 3. La consola `mongosh`

`mongosh` es el cliente de consola de MongoDB. Entiende **JavaScript**, por eso las órdenes tienen forma de llamadas a métodos. La palabra `db` representa la base de datos en la que estás trabajando, y `db.libros` su colección `libros`.

```text
db . libros . find ( { anio: 1914 } )
 │     │       │            │
 │     │       │            └─ filtro: qué documentos
 │     │       └─ operación
 │     └─ colección
 └─ base de datos actual
```

Para moverte por el servidor utiliza estas órdenes:

| Orden | Qué hace |
|---|---|
| `show dbs` | Lista las bases de datos |
| `use biblioteca_docs` | Cambia a esa base de datos |
| `db` | Muestra en cuál estás |
| `show collections` | Lista las colecciones |
| `exit` | Sale |

Una base de datos **no se crea** al hacer `use`: aparece cuando guardas algo en ella.

## 4. Cargar los datos de ejemplo

El fichero `datos.js` contiene las órdenes que insertan los 8 libros de la biblioteca. Está en [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip). Descomprime el ZIP y, desde esa carpeta y con el servidor arrancado, ejecútalo:

```bash
mongosh datos.js
```

Si instalaste en tu carpeta personal, usa la ruta completa: `~/mongo/mongosh-*/bin/mongosh datos.js`.

Debe mostrar `Libros cargados: 8`. Puedes ejecutarlo las veces que quieras para volver al estado inicial. Después entra en `mongosh`, escribe `use biblioteca_docs` y mira un documento con `db.libros.findOne()`.

## 5. Crear y borrar colecciones

Una colección se puede crear de forma **explícita**, con una orden, o **implícita**, al insertar en ella el primer documento. La forma explícita permite indicar opciones, como las reglas de validación.

```javascript
db.createCollection("socios")   // crear
show collections                // comprobar
db.socios.drop()                // borrar la colección y todos sus documentos
```

!!! danger "Borrados"
    `drop()` y `db.dropDatabase()` no piden confirmación ni se pueden deshacer. Comprueba con `db` dónde estás antes de usarlos.

## 6. Trabajar con documentos

Las cuatro operaciones básicas se conocen como **CRUD**: *Create, Read, Update, Delete* (crear, leer, modificar y borrar).

![Operaciones CRUD sobre una colección](img/crud.svg)

### 6.1. Insertar

`insertOne` añade un documento e `insertMany` una lista de ellos.

```javascript
db.libros.insertOne({ _id: "L999", titulo: "Libro de prueba", ejemplares: 1 })

db.libros.insertMany([
  { titulo: "Otro", ejemplares: 2 },
  { titulo: "Uno más", ejemplares: 0 }
])
```

El servidor responde indicando que ha aceptado la operación y el identificador asignado:

```text
{ acknowledged: true, insertedId: 'L999' }
```

### 6.2. Consultar

Para leer se utiliza un **filtro**: un documento que describe las condiciones que deben cumplir los resultados. Un filtro vacío devuelve todo.

```javascript
db.libros.find()                          // todos
db.libros.findOne({ _id: "L006" })        // uno, o null si no existe
db.libros.find({ ejemplares: 0 })         // los que no tienen ejemplares
db.libros.find({ anio: { $gt: 1900 } })   // anio mayor que 1900
db.libros.countDocuments()                // cuántos hay
```

Las palabras que empiezan por `$`, como `$gt` (*greater than*, mayor que), son **operadores**. Los estudiarás en el apartado 5.5.

### 6.3. Modificar

Una modificación necesita dos documentos: el **filtro** (qué cambiar) y la **actualización** (cómo cambiarlo), expresada con operadores.

```javascript
db.libros.updateOne({ _id: "L999" }, { $set: { anio: 2026 } })
db.libros.updateOne({ _id: "L999" }, { $inc: { ejemplares: 1 } })
db.libros.updateMany({ ejemplares: 0 }, { $set: { agotado: true } })
```

| Operador | Efecto |
|---|---|
| `$set` | Asigna un valor (crea el campo si no existe) |
| `$unset` | Elimina un campo |
| `$inc` | Suma una cantidad (negativa para restar) |
| `$push` | Añade un elemento a un array |
| `$addToSet` | Añade un elemento solo si no está |
| `$pull` | Quita elementos de un array |

La respuesta indica cuántos documentos cumplían el filtro (`matchedCount`) y cuántos han cambiado (`modifiedCount`).

### 6.4. Borrar

Para borrar documentos basta con el filtro.

```javascript
db.libros.deleteOne({ _id: "L999" })
db.libros.deleteMany({ ejemplares: 0 })
```

`updateOne` y `deleteOne` actúan sobre el **primer** documento que cumple el filtro; las variantes `Many`, sobre todos.

!!! warning "Mira siempre la respuesta"
    Modificar o borrar cuando nada cumple el filtro **no produce ningún error**. Revisa `matchedCount` o `deletedCount`.

## 7. Diseñar documentos

En una base relacional el diseño parte de las entidades y la normalización. En una documental la pregunta principal es otra: **¿cómo se van a leer y modificar los datos?** Para relacionar información hay dos estrategias.

![Embeber el autor en el libro frente a referenciar libro y socio desde el préstamo](img/embeber-referenciar.svg)

### 7.1. Embeber

El dato relacionado se guarda **dentro** del documento. Se lee todo de una vez y se modifica de forma atómica.

```json
{ "_id": "L006", "titulo": "Niebla",
  "autor": { "nombre": "Miguel de Unamuno", "pais": "España" },
  "generos": ["novela", "filosofía"] }
```

### 7.2. Referenciar

El documento guarda el `_id` de otro, de forma parecida a una clave ajena. Cada dato está una sola vez, pero para reunirlos hace falta otra consulta o la etapa `$lookup` (apartado 5.5).

```json
{ "_id": "P001", "libro_id": "L006", "socio_id": "S001",
  "fecha": "2026-12-01", "devuelto": false }
```

MongoDB **no comprueba** que una referencia apunte a un documento existente: es tarea de tu programa.

### 7.3. Cómo decidir

Estas preguntas orientan la elección:

| Pregunta | Si la respuesta es sí… |
|---|---|
| ¿Se leen casi siempre juntos? | Embeber |
| ¿La parte no tiene sentido sin el todo? | Embeber |
| ¿El dato lo comparten muchos documentos y cambia? | Referenciar |
| ¿La lista puede crecer sin límite? | Referenciar |
| ¿Se consulta por sí mismo? | Referenciar |

| Relación | Ejemplo en la biblioteca | Decisión habitual |
|---|---|---|
| Uno a uno | Socio y su dirección | Embeber |
| Uno a pocos | Libro y sus géneros | Embeber (array) |
| Uno a muchos | Libro y sus préstamos | Referenciar |
| Muchos a muchos | Socios y libros prestados | Colección intermedia con referencias |

Además, un documento no puede superar los **16 MB**.

### 7.4. Validar la estructura

La flexibilidad no obliga a aceptar cualquier cosa. Al crear una colección se pueden indicar reglas con `$jsonSchema`:

```javascript
db.createCollection("socios_validados", {
  validator: { $jsonSchema: {
    required: ["nombre", "email"],
    properties: {
      nombre: { bsonType: "string" },
      email:  { bsonType: "string", pattern: "@" }
    }
  } }
})

db.socios_validados.insertOne({ nombre: "Ana" })   // se rechaza: falta el email
```

El segundo comando produce el error `Document failed validation`. El fichero `modelado.js`, incluido en [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip), reúne ejemplos de las dos estrategias y de la validación.

## 8. Laboratorio

Dedica un rato a experimentar: los datos se pueden recargar siempre que quieras. Los tres ficheros que se usan están en [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip).

1. Carga los datos con `datos.js`.
2. Copia de una en una las órdenes de `ejemplos-mongosh.js`. Antes de pulsar Intro, escribe qué crees que va a responder.
3. Ejecuta `mongosh modelado.js` y lee el script junto a su salida.
4. Si tienes Compass, localiza allí los documentos que has creado.

## 9. Comprueba lo aprendido

1. ¿Qué ocurre al insertar en una colección que no existe?
2. ¿Qué diferencia hay entre `deleteOne({})` y `deleteMany({})`? ¿Y entre `deleteMany({})` y `drop()`?
3. Un `updateOne` responde `matchedCount: 1, modifiedCount: 0`. ¿Qué puede haber pasado?
4. Los comentarios de una publicación, ¿los embeberías o los referenciarías? ¿De qué depende?
5. ¿Para qué sirve el campo `_id`?

## Práctica guiada

Descarga **[Práctica: socios y préstamos con mongosh (ZIP)](../descargas/ut5/practicas/practica-02-mongosh.zip)**. Incluye el enunciado en PDF y los datos de partida.
