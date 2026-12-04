# Chuleta de MongoDB

Resumen de las órdenes de la unidad para consultar de un vistazo. Cada una se explica en su apartado.

## Arrancar

Órdenes de terminal para la instalación en la carpeta personal de Linux y para ejecutar un proyecto.

```bash
~/mongo/mongodb-linux-*/bin/mongod --dbpath ~/mongo-datos --bind_ip 127.0.0.1   # servidor
~/mongo/mongosh-*/bin/mongosh                                                   # consola
mvn -q clean compile exec:java                                                  # ejecutar un proyecto
```

## `mongosh`

Sustituye `c` por el nombre de la colección.

```javascript
show dbs
use biblioteca_docs
show collections
db.createCollection("socios")
db.socios.drop()

db.c.insertOne({ campo: valor })
db.c.insertMany([ {...}, {...} ])

db.c.find(filtro, proyeccion).sort({ campo: 1 }).skip(0).limit(10)
db.c.findOne(filtro)
db.c.countDocuments(filtro)
db.c.distinct("campo")

db.c.updateOne(filtro, { $set: { campo: valor } })
db.c.updateMany(filtro, { $inc: { campo: 1 } })
db.c.updateOne(filtro, { $push: { lista: valor } })
db.c.updateOne(filtro, { $pull: { lista: valor } })
db.c.updateOne(filtro, { $unset: { campo: "" } })
db.c.replaceOne(filtro, documento)

db.c.deleteOne(filtro)
db.c.deleteMany(filtro)

db.c.createIndex({ campo: 1 }, { unique: true })

db.c.aggregate([
  { $match: filtro },
  { $unwind: "$lista" },
  { $group: { _id: "$campo", total: { $sum: 1 } } },
  { $sort: { total: -1 } }
])
```

Filtros: `{ a: 1 }`, `{ a: { $gt: 1 } }`, `$gte`, `$lt`, `$lte`, `$ne`, `{ a: { $in: [1, 2] } }`, `{ $or: [ {...}, {...} ] }`, `{ a: /texto/i }`, `{ a: { $exists: true } }`, `{ "doc.campo": 1 }`.

## Java: conexión

Abrir, comprobar y obtener una colección.

```java
try (MongoClient cliente = MongoClients.create("mongodb://localhost:27017")) {
    MongoDatabase db = cliente.getDatabase("biblioteca_docs");
    db.runCommand(new Document("ping", 1));          // comprueba la conexión
    MongoCollection<Document> c = db.getCollection("libros");
}
```

## Java: colecciones

Se gestionan desde el objeto `MongoDatabase`.

```java
db.createCollection("nombre");
for (String n : db.listCollectionNames()) { }
db.getCollection("nombre").drop();
```

## Java: documentos

Aquí `c` es un `MongoCollection<Document>`.

```java
Document d = new Document("campo", valor).append("otro", 2);
d.getString("campo");   d.getInteger("otro");
d.getList("lista", String.class);
d.get("sub", Document.class);
d.toJson();

c.insertOne(d);
c.insertMany(List.of(d1, d2));

Document uno = c.find(filtro).first();               // null si no hay
for (Document x : c.find(filtro)) { }

c.updateOne(filtro, Updates.set("campo", valor)).getMatchedCount();
c.updateMany(filtro, Updates.inc("campo", 1)).getModifiedCount();
c.replaceOne(filtro, nuevo);
c.deleteOne(filtro).getDeletedCount();
c.deleteMany(filtro);

new ObjectId(texto);
c.createIndex(Indexes.ascending("campo"), new IndexOptions().unique(true));
```

## Java: consultas

Filtros, cambios, opciones de `find` y agregación.

```java
Filters.eq("a", 1);   Filters.ne("a", 1);   Filters.gt("a", 1);   Filters.gte("a", 1);
Filters.lt("a", 1);   Filters.lte("a", 1);  Filters.in("a", 1, 2);
Filters.and(f1, f2);  Filters.or(f1, f2);   Filters.exists("a");
Filters.regex("a", "texto", "i");           Filters.empty();

Updates.set("a", 1);  Updates.inc("a", 1);  Updates.push("l", v);
Updates.pull("l", v); Updates.unset("a");   Updates.combine(u1, u2);

c.find(filtro)
 .sort(Sorts.ascending("a"))                         // Sorts.descending, Sorts.orderBy
 .projection(Projections.fields(Projections.include("a", "b"), Projections.excludeId()))
 .skip(0)
 .limit(10);

c.countDocuments(filtro);
c.distinct("a", String.class).into(new ArrayList<>());

c.aggregate(List.of(
        Aggregates.match(filtro),
        Aggregates.unwind("$lista"),
        Aggregates.group("$campo", Accumulators.sum("total", 1)),
        Aggregates.sort(Sorts.descending("total"))));
```

## Importaciones

Las clases que se utilizan en la unidad.

```java
import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.mongodb.client.model.*;          // Filters, Updates, Sorts, Projections, Aggregates, Accumulators, Indexes
import com.mongodb.client.result.*;         // InsertOneResult, UpdateResult, DeleteResult
import com.mongodb.MongoException;
import com.mongodb.MongoTimeoutException;
import com.mongodb.MongoWriteException;
import com.mongodb.ErrorCategory;
import org.bson.Document;
import org.bson.types.ObjectId;
```
