# 6.3. Documentos JSON con JSONB

!!! abstract "Al terminar este apartado sabrás"
    Guardar documentos JSON en una columna de PostgreSQL, consultarlos, filtrarlos y modificarlos con SQL, y decidir cuándo conviene usar JSONB en lugar de columnas o de una base documental. Criterios **RA4 d)** y parte de **RA4 e) y f)**.

!!! example "Descarga para este apartado"
    - [`ejemplos-jsonb` (ZIP)](../descargas/ut6/03-jsonb/ejemplos-jsonb.zip): script `ejemplos-jsonb.sql` con todos los ejemplos del apartado
    - [`biblioteca-datos` (ZIP)](../descargas/ut6/biblioteca-datos.zip): tablas y datos de la biblioteca, necesarios para ejecutarlos

En la unidad anterior guardaste los libros como **documentos** en MongoDB. PostgreSQL permite hacer algo parecido dentro de una tabla relacional: una columna de tipo **`jsonb`** guarda un documento JSON completo, y el lenguaje SQL incluye operadores y funciones para consultarlo y modificarlo. Esto aporta flexibilidad sin renunciar a las claves, las transacciones y el resto de ventajas del modelo relacional.

## 1. json y jsonb

PostgreSQL tiene dos tipos para JSON:

| Tipo | Cómo guarda el documento | Cuándo usarlo |
|---|---|---|
| `json` | Como **texto**, tal y como llega | Casi nunca: solo si hay que conservar el texto exacto |
| `jsonb` | En un formato **binario** ya analizado | Casi siempre: es más rápido de consultar y admite índices |

La *b* viene de *binary*. Una consecuencia visible es que `jsonb` **normaliza** el documento: elimina los espacios sobrantes y ordena las claves (primero las más cortas y, a igual longitud, alfabéticamente):

```sql
SELECT '{"b": 1,   "a": 2}'::json AS con_json, '{"b": 1,   "a": 2}'::jsonb AS con_jsonb;
```

```text
      con_json      |    con_jsonb
--------------------+------------------
 {"b": 1,   "a": 2} | {"a": 2, "b": 1}
```

Por eso, el orden de las claves en un documento `jsonb` **no es el que escribiste**. No debes depender de él.

## 2. El documento de un libro

La tabla `libros` guarda en `detalles` los datos que no son comunes a todos los libros: el autor, con su nombre y su país, el número de páginas y, a veces, un premio. Con `jsonb_pretty` se muestra de forma legible:

```sql
SELECT jsonb_pretty(detalles) FROM libros WHERE codigo = 'L008';
```

```text
{
    "autor": {
        "pais": "España",
        "nombre": "Carmen Laforet"
    },
    "premio": "Nadal",
    "paginas": 280
}
```

Este documento tiene un documento **embebido** (`autor`) igual que los que viste en MongoDB. Solo `L008` tiene la clave `premio`: en la columna `jsonb` cada fila puede tener claves distintas.

![La misma consulta en PostgreSQL con JSONB y en MongoDB](img/jsonb-vs-mongo.svg)

## 3. Operadores para leer

Para acceder al contenido de un documento se usan operadores. Los de uso diario son estos:

| Operador | Qué hace | Resultado |
|---|---|---|
| `->` | Obtiene el valor de una clave (o de una posición de un array) | `jsonb` |
| `->>` | Igual que el anterior, pero lo devuelve como texto | `text` |
| `#>>` | Sigue una ruta de claves y devuelve texto | `text` |
| `@>` | ¿El documento **contiene** este fragmento? | `boolean` |
| `jsonb_exists(doc, 'clave')` | ¿Existe esa clave en el primer nivel? | `boolean` |

La diferencia entre `->` y `->>` es esencial: el primero conserva el tipo JSON (con las comillas en los textos) y el segundo da un texto normal sobre el que se puede comparar, ordenar o convertir. Se pueden encadenar para entrar en documentos anidados:

```sql
SELECT titulo,
       detalles -> 'autor'               AS autor_json,
       detalles -> 'autor' ->> 'nombre'  AS autor_texto,
       (detalles ->> 'paginas')::integer AS paginas
FROM libros
ORDER BY paginas DESC
LIMIT 3;
```

```text
       titulo        |                     autor_json                      |     autor_texto     | paginas
---------------------+-----------------------------------------------------+---------------------+---------
 Fortunata y Jacinta | {"pais": "España", "nombre": "Benito Pérez Galdós"} | Benito Pérez Galdós |    1100
 La Regenta          | {"pais": "España", "nombre": "Leopoldo Alas"}       | Leopoldo Alas       |     700
 Los pazos de Ulloa  | {"pais": "España", "nombre": "Emilia Pardo Bazán"}  | Emilia Pardo Bazán  |     320
```

Observa `(detalles ->> 'paginas')::integer`. Como `->>` devuelve texto, para tratar las páginas como número hay que convertirlas con `::integer`. Con una ruta, el recorrido anterior se escribe `detalles #>> '{autor,nombre}'`.

Si una clave no existe en un documento, el resultado es `NULL`, no un error. Es lo que ocurre con `premio` en `Marianela`:

```text
  titulo   | premio_json | premio_texto
-----------+-------------+--------------
 Marianela |             |
 Nada      | "Nadal"     | Nadal
```

## 4. Filtrar y agrupar

Los operadores se usan en `WHERE`, `GROUP BY` y `ORDER BY` como cualquier otra expresión.

**Por el valor de un campo:**

```sql
SELECT titulo FROM libros
WHERE detalles -> 'autor' ->> 'nombre' = 'Miguel de Unamuno'
ORDER BY codigo;
```

```text
   titulo
-------------
 Niebla
 La tía Tula
```

**Por contención.** `@>` comprueba si el documento incluye un fragmento. Es la forma más cómoda de expresar una condición con varios campos, y la que aprovechan los índices:

```sql
SELECT titulo FROM libros
WHERE detalles @> '{"autor": {"nombre": "Benito Pérez Galdós"}}'
ORDER BY codigo;
```

```text
       titulo
---------------------
 Marianela
 Fortunata y Jacinta
 Misericordia
```

**Por la existencia de una clave:**

```sql
SELECT titulo FROM libros WHERE jsonb_exists(detalles, 'premio');
```

```text
 titulo
--------
 Nada
```

!!! note "El operador `?`"
    `jsonb_exists(detalles, 'premio')` es lo mismo que `detalles ? 'premio'`, que verás en muchos ejemplos. Aquí usamos la función porque el símbolo `?` entra en conflicto con los parámetros de JDBC, como veremos en el apartado 6.4.

**Por un valor numérico**, convirtiendo antes el texto:

```sql
SELECT titulo, (detalles ->> 'paginas')::integer AS paginas
FROM libros
WHERE (detalles ->> 'paginas')::integer > 500
ORDER BY paginas;
```

```text
       titulo        | paginas
---------------------+---------
 La Regenta          |     700
 Fortunata y Jacinta |    1100
```

**Agrupando por un campo del documento.** Este cálculo mezcla columnas normales y datos del documento:

```sql
SELECT detalles -> 'autor' ->> 'nombre' AS autor,
       count(*)                          AS libros,
       sum(ejemplares)                   AS ejemplares
FROM libros
GROUP BY autor
ORDER BY libros DESC, autor;
```

```text
        autor        | libros | ejemplares
---------------------+--------+------------
 Benito Pérez Galdós |      3 |          5
 Miguel de Unamuno   |      2 |          4
 Carmen Laforet      |      1 |          5
 Emilia Pardo Bazán  |      1 |          1
 Leopoldo Alas       |      1 |          2
```

## 5. Modificar documentos

Un documento `jsonb` se modifica **construyendo uno nuevo** y guardándolo en la columna, igual que ocurría con los arrays. Hay tres operaciones básicas:

| Operación | Sintaxis | Para qué sirve |
|---|---|---|
| Cambiar o añadir en una ruta | `jsonb_set(doc, '{ruta}', 'valor')` | Cambiar un valor existente |
| Fusionar | <code>doc &#124;&#124; '{"clave": valor}'</code> | Añadir o reemplazar claves del primer nivel |
| Eliminar | `doc - 'clave'` | Quitar una clave |

Observa que el tercer argumento de `jsonb_set` es **otro JSON**: un número se escribe `'250'` y un texto con comillas dobles dentro, `'"Hola"'`.

```sql
UPDATE libros SET detalles = jsonb_set(detalles, '{paginas}', '250') WHERE codigo = 'L006';
UPDATE libros SET detalles = detalles || '{"edicion": "bolsillo"}' WHERE codigo = 'L006';
UPDATE libros SET detalles = detalles - 'premio' WHERE codigo = 'L008';
SELECT codigo, detalles FROM libros WHERE codigo IN ('L006', 'L008') ORDER BY codigo;
```

```text
 codigo |                                              detalles
--------+-----------------------------------------------------------------------------------------------------
 L006   | {"autor": {"pais": "España", "nombre": "Miguel de Unamuno"}, "edicion": "bolsillo", "paginas": 250}
 L008   | {"autor": {"pais": "España", "nombre": "Carmen Laforet"}, "paginas": 280}
```

Para cambiar un campo **anidado** se usa una ruta con varias claves. En este ejemplo, solo cambia el nombre del autor y el resto del documento se conserva:

```sql
UPDATE libros
SET detalles = jsonb_set(detalles, '{autor,nombre}', '"Miguel de Unamuno y Jugo"')
WHERE codigo = 'L006';
```

```text
                          autor
----------------------------------------------------------
 {"pais": "España", "nombre": "Miguel de Unamuno y Jugo"}
```

Las modificaciones sobre `jsonb` **sustituyen el documento entero** en la fila, aunque solo cambies un campo. Es muy cómodo, pero no es lo adecuado para documentos enormes que se modifican a menudo.

## 6. Construir documentos desde filas

También se puede hacer el camino inverso: generar JSON a partir de datos relacionales. Es útil para entregar datos a una aplicación web o a otro servicio.

```sql
SELECT jsonb_build_object('codigo', codigo, 'titulo', titulo, 'generos', generos) AS documento
FROM libros WHERE codigo = 'L006';

SELECT jsonb_agg(titulo ORDER BY codigo) AS titulos
FROM libros
WHERE detalles -> 'autor' ->> 'nombre' = 'Miguel de Unamuno';
```

```text
                                 documento
----------------------------------------------------------------------------
 {"codigo": "L006", "titulo": "Niebla", "generos": ["novela", "filosofía"]}

          titulos
---------------------------
 ["Niebla", "La tía Tula"]
```

`jsonb_build_object` crea un documento con las parejas clave–valor que se le indican, y `jsonb_agg` reúne los valores de varias filas en un array JSON.

## 7. Índices y restricciones

Consultar el contenido de un documento obliga, en principio, a leer todas las filas. Para acelerar las búsquedas con `@>` se crea un índice **GIN** sobre la columna:

```sql
CREATE INDEX idx_libros_detalles ON libros USING GIN (detalles);
```

Con pocos datos no se nota la diferencia, pero en una tabla de millones de filas es imprescindible. Como en cualquier índice, tiene un coste: ocupa espacio y hace más lentas las modificaciones.

Una columna JSON no tiene esquema, así que **la base de datos no vigila su contenido**. Se pueden añadir restricciones para recuperar algo de control. Por ejemplo, para exigir que `detalles` sea siempre un objeto:

```sql
ALTER TABLE libros ADD CONSTRAINT detalles_objeto CHECK (jsonb_typeof(detalles) = 'object');
```

Si se intenta guardar otra cosa, la base de datos rechaza la fila:

```text
ERROR:  new row for relation "libros" violates check constraint "detalles_objeto"
```

## 8. JSONB frente a MongoDB

En la unidad anterior viste el modelo documental con MongoDB. ¿Qué cambia al usar JSONB dentro de PostgreSQL?

| | JSONB en PostgreSQL | Colección en MongoDB |
|---|---|---|
| **Estructura** | Documentos dentro de una fila, junto a columnas normales | Todo son documentos |
| **Lenguaje** | SQL con operadores JSON | Lenguaje propio (`find`, `aggregate`…) |
| **Relaciones** | Claves ajenas y `JOIN` entre tablas | Referencias manuales o documentos embebidos |
| **Transacciones** | Las de PostgreSQL, sobre cualquier tabla | Disponibles, pero menos habituales |
| **Modificar un campo** | Se reescribe el documento (`jsonb_set`) | Se modifica el campo (`$set`) |
| **Escalar a muchos servidores** | Más complejo | Diseñado para ello |

La regla práctica en un proyecto real: si **la mayor parte de los datos es relacional** y solo una parte es variable, JSONB es la solución más sencilla, porque mantienes una sola base de datos. Si **todo el modelo son documentos** y se necesita escalar horizontalmente, MongoDB es más natural.

## 9. Cuándo usar JSONB

El error habitual es meter en JSON datos que deberían ser columnas. Una guía razonable:

- **Columnas normales** para los datos que todas las filas tienen, que se consultan con frecuencia o que forman relaciones: el código, el título, el año, los ejemplares.
- **JSONB** para la parte **variable o poco estructurada**: atributos que cambian según la categoría del producto, configuraciones, respuestas de servicios externos.
- No uses JSONB para evitar diseñar bien las tablas.

## 10. Laboratorio

Ejecuta las órdenes de [`ejemplos-jsonb` (ZIP)](../descargas/ut6/03-jsonb/ejemplos-jsonb.zip) y resuelve:

1. Muestra el título y el número de páginas de los libros con menos de 300 páginas.
2. Lista los libros cuyo autor se llama `Carmen Laforet`, de dos formas: con `->>` y con `@>`.
3. Añade a `L003` la clave `"edicion": "primera"` sin perder el resto del documento. Comprueba el resultado y deshaz el cambio con `ROLLBACK` si lo hiciste dentro de una transacción.
4. Escribe una consulta que muestre cuántos libros tiene cada país de autor, ordenados de más a menos.

## 11. Comprueba lo aprendido

1. ¿Qué diferencia hay entre `->` y `->>`? ¿Cuándo necesitas convertir con `::integer`?
2. ¿Por qué `jsonb` muestra las claves en un orden distinto del que escribiste?
3. ¿Qué devuelve `detalles ->> 'premio'` si el documento no tiene esa clave?
4. Quieres modificar solo las páginas de un libro. ¿Qué función usas? ¿Se modifican las demás claves?
5. Un proyecto guarda todos los datos de los clientes (nombre, correo, fecha de alta) en una única columna `jsonb`. ¿Qué problemas tendrá?

## Práctica guiada

Descarga **[Práctica: rutinas de entrenamiento con JSONB (ZIP)](../descargas/ut6/practicas/practica-02-jsonb.zip)**. Incluye el enunciado en PDF, el script con los datos y la plantilla de respuestas.
