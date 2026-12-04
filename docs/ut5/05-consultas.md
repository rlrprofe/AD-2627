# 5.5. Consultas

!!! abstract "Al terminar este apartado sabrás"
    Filtrar, ordenar, seleccionar campos, paginar y resumir documentos. Criterio **RA5 c)**.

!!! example "Descarga para este apartado"
    - [`mongo-consultas` (ZIP)](../descargas/ut5/05-consultas/mongo-consultas.zip): quince consultas en Java y las mismas en `consultas.js`

Hasta ahora has buscado documentos por igualdad. Una aplicación real necesita preguntas más elaboradas: «los libros posteriores a 1900, ordenados por año» o «cuántos libros hay de cada autor».

## 1. Los datos de trabajo

Conviene tener a la vista los datos para **predecir** el resultado de cada consulta antes de ejecutarla. Son los 8 libros que carga `datos.js`, incluido en [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip).

| `_id` | Título | Año | Páginas | Autor | Géneros | Ejemplares |
|---|---|---|---|---|---|---|
| L001 | Marianela | 1878 | 224 | Benito Pérez Galdós | novela, realismo | 3 |
| L002 | La Regenta | 1884 | 700 | Leopoldo Alas | novela, realismo | 2 |
| L003 | Los pazos de Ulloa | 1886 | 320 | Emilia Pardo Bazán | novela, naturalismo | 1 |
| L004 | Fortunata y Jacinta | 1887 | 1100 | Benito Pérez Galdós | novela, realismo | 0 |
| L005 | Misericordia | 1897 | 300 | Benito Pérez Galdós | novela, realismo | 2 |
| L006 | Niebla | 1914 | 240 | Miguel de Unamuno | novela, filosofía | 4 |
| L007 | La tía Tula | 1921 | 180 | Miguel de Unamuno | novela | 0 |
| L008 | Nada | 1945 | 280 | Carmen Laforet | novela, posguerra | 5 |

L008 tiene además el campo `premio`.

## 2. Partes de una consulta

Una consulta puede combinar varias instrucciones, que el servidor aplica en un orden determinado:

```text
Colección ──► filtro ──► orden ──► salto ──► límite ──► proyección ──► resultado
              (cuáles)   (sort)    (skip)    (limit)    (qué campos)
```

| Parte | Pregunta que responde |
|---|---|
| Filtro | ¿Qué documentos quiero? |
| Orden | ¿En qué orden? |
| Salto y límite | ¿Qué tramo de los resultados? |
| Proyección | ¿Qué campos de cada uno? |

## 3. Filtros

En `mongosh` un filtro es un documento; en Java se construye con los métodos de `Filters`. Ambos expresan lo mismo.

### 3.1. Comparación

Permiten comparar un campo con un valor. Los nombres provienen del inglés: *greater than* (`gt`), *less than* (`lt`) y la letra `e` de *equal*.

| Condición | `mongosh` | Java |
|---|---|---|
| Igual | `{ anio: 1914 }` | `Filters.eq("anio", 1914)` |
| Distinto | `{ anio: { $ne: 1914 } }` | `Filters.ne("anio", 1914)` |
| Mayor / mayor o igual | `$gt`, `$gte` | `Filters.gt`, `Filters.gte` |
| Menor / menor o igual | `$lt`, `$lte` | `Filters.lt`, `Filters.lte` |
| Uno de varios valores | `{ anio: { $in: [1914, 1945] } }` | `Filters.in("anio", 1914, 1945)` |

### 3.2. Combinar condiciones

Con **y** (`and`) deben cumplirse todas; con **o** (`or`), al menos una.

| Condición | `mongosh` | Java |
|---|---|---|
| Y | `{ ejemplares: 0, anio: { $gt: 1900 } }` | `Filters.and(f1, f2)` |
| O | `{ $or: [ {...}, {...} ] }` | `Filters.or(f1, f2)` |

Por ejemplo, los libros publicados entre 1880 y 1890:

```java
libros.find(Filters.and(Filters.gte("anio", 1880), Filters.lte("anio", 1890)));
```

### 3.3. Texto y existencia de campos

Para buscar por una parte de un texto se usa una **expresión regular**, un patrón que describe cómo debe ser la cadena. La opción `i` hace que no se distingan mayúsculas y minúsculas, y `^` significa «al principio».

| Condición | `mongosh` | Java |
|---|---|---|
| Contiene «la» | `{ titulo: /la/i }` | `Filters.regex("titulo", "la", "i")` |
| Empieza por «M» | `{ titulo: /^M/ }` | `Filters.regex("titulo", "^M")` |
| Tiene el campo | `{ premio: { $exists: true } }` | `Filters.exists("premio")` |

### 3.4. Documentos embebidos

Para llegar a un campo situado dentro de otro documento se escribe la ruta separada por **puntos**. En `mongosh` el nombre va entonces entre comillas: `{ "autor.nombre": "..." }`.

```java
libros.find(Filters.eq("autor.nombre", "Miguel de Unamuno"));
```

### 3.5. Arrays

Una igualdad sobre un array se cumple si **alguno** de sus elementos coincide. No hace falta un bucle ni una tabla intermedia.

```java
libros.find(Filters.eq("generos", "realismo"));
```

## 4. Ordenar, proyectar y paginar

Sobre el resultado de `find` se encadenan métodos que lo transforman antes de recibirlo:

```java
libros.find()
      .sort(Sorts.descending("paginas"))
      .projection(Projections.fields(
              Projections.include("titulo", "paginas"),
              Projections.excludeId()))
      .skip(0)
      .limit(3);
```

- **Ordenar** (`sort`): `ascending` de menor a mayor y `descending` al revés.
- **Proyectar** (`projection`): elegir qué campos se devuelven. `_id` aparece siempre salvo que lo excluyas.
- **Paginar** (`skip` y `limit`): entregar los resultados por bloques. La página *n* (empezando en 1) de tamaño *t* es `skip((n - 1) * t).limit(t)`. Ordena siempre, para que las páginas sean estables.

## 5. Contar y obtener valores distintos

Cuando solo interesa cuántos hay, no es necesario traer los documentos. `distinct` devuelve los valores diferentes de un campo.

```java
long agotados = libros.countDocuments(Filters.eq("ejemplares", 0));

List<String> autores = libros.distinct("autor.nombre", String.class)
                             .into(new ArrayList<>());
```

## 6. Agregación

Las consultas anteriores devuelven documentos tal como están. Para **calcular** a partir de muchos (totales, medias, recuentos por grupo) se usa la **agregación**. Equivale a lo que en SQL haces con `GROUP BY`.

### 6.1. La tubería

Una agregación es una **tubería** (*pipeline*): una lista de **etapas** en la que la salida de cada una es la entrada de la siguiente.

![Etapas match, group y sort aplicadas a cuatro libros](img/agregacion.svg)

| Etapa | Qué hace | Equivalente en SQL |
|---|---|---|
| `$match` | Filtra documentos | `WHERE` |
| `$group` | Agrupa y calcula | `GROUP BY` con funciones |
| `$sort` | Ordena | `ORDER BY` |
| `$project` | Elige o transforma campos | `SELECT` |
| `$limit` | Limita el número | `LIMIT` |
| `$unwind` | Separa los elementos de un array | `JOIN` con la tabla de detalle |
| `$lookup` | Trae documentos de otra colección | `LEFT JOIN` |

### 6.2. Agrupar y calcular

Esta agregación cuenta los libros y suma las páginas de cada autor:

```java
libros.aggregate(List.of(
        Aggregates.group("$autor.nombre",
                Accumulators.sum("libros", 1),
                Accumulators.sum("paginas", "$paginas")),
        Aggregates.sort(Sorts.descending("libros"))
)).forEach(d -> System.out.println(d.toJson()));
```

Para entenderla:

- El primer argumento de `group` es el criterio de agrupación. En el resultado aparece en el campo `_id`.
- El signo `$` delante de un nombre significa «el valor de ese campo».
- Los **acumuladores** calculan sobre cada grupo. `sum("libros", 1)` suma 1 por documento, es decir, cuenta.

La misma consulta en la consola es:

```javascript
db.libros.aggregate([
  { $group: { _id: "$autor.nombre", libros: { $sum: 1 }, paginas: { $sum: "$paginas" } } },
  { $sort: { libros: -1 } }
])
```

### 6.3. Separar arrays

Para agrupar por género hace falta que cada documento tenga **un solo** género. `$unwind` genera una copia del documento por cada elemento del array:

```text
{ titulo: "Niebla", generos: ["novela", "filosofía"] }
                        │  $unwind
                        ▼
{ titulo: "Niebla", generos: "novela" }
{ titulo: "Niebla", generos: "filosofía" }
```

En Java se añade como una etapa más, antes de agrupar:

```java
Aggregates.unwind("$generos")
```

### 6.4. Unir colecciones

Cuando los datos están referenciados, `$lookup` busca en otra colección los documentos relacionados. Este ejemplo añade a cada préstamo los datos de su libro:

```javascript
db.prestamos.aggregate([
  { $lookup: { from: "libros", localField: "libro_id",
               foreignField: "_id", as: "libro" } }
])
```

El resultado llega en un array llamado `libro`. En Java la etapa es `Aggregates.lookup("libros", "libro_id", "_id", "libro")`. Para tener préstamos con los que probar, ejecuta antes `modelado.js` del apartado 5.2, incluido en [`biblioteca-datos` (ZIP)](../descargas/ut5/biblioteca-datos.zip), que trabaja en la base `biblioteca_modelado`.

## 7. Consultas e índices

Sin un índice, el servidor tiene que revisar **todos** los documentos para responder. Con pocos datos no se nota; con millones, sí. Conviene crear índices sobre los campos por los que se busca u ordena con frecuencia, sabiendo que cada índice ocupa espacio y hace algo más lentas las escrituras.

```javascript
db.libros.createIndex({ "autor.nombre": 1 })
db.libros.find({ "autor.nombre": "Miguel de Unamuno" }).explain()
```

El método `explain()` muestra cómo ha resuelto la consulta el servidor.

## 8. Laboratorio

El proyecto [`mongo-consultas` (ZIP)](../descargas/ut5/05-consultas/mongo-consultas.zip) ejecuta quince consultas numeradas.

!!! warning "Borra datos"
    Al empezar vacía la colección `libros` de `biblioteca_docs` y vuelve a cargar los 8 libros.

1. Elige una consulta, mira la tabla de datos y escribe qué esperas.
2. Ejecuta con `mvn -q clean compile exec:java` y compara.
3. Busca la misma consulta en `consultas.js`, incluido en el mismo ZIP, y relaciona las dos formas de escribirla.
4. Modifica tres consultas y explica los nuevos resultados.

## 9. Comprueba lo aprendido

1. ¿Cómo pides solo el título de los libros, sin `_id`?
2. ¿Qué devuelve `find(Filters.eq("generos", "novela"))` si un libro tiene tres géneros y uno es «novela»?
3. ¿Qué diferencia hay entre filtrar con `find` y con la etapa `match`?
4. En la consulta 15, ¿qué pasaría si quitaras la etapa `unwind`?
5. ¿Qué ventaja y qué coste tiene un índice?

## Práctica guiada

Descarga **[Práctica: consultas (ZIP)](../descargas/ut5/practicas/practica-05-consultas.zip)**. Incluye el enunciado en PDF con los resultados que debes obtener y el proyecto de partida.
