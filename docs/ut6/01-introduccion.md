# 6.1. Introducción a las bases de datos objeto-relacionales

!!! abstract "Al terminar este apartado sabrás"
    Explicar qué problema resuelven las bases de datos que almacenan objetos, qué es una base de datos objeto-relacional y una orientada a objetos, compararlas con la relacional y la documental, y valorar sus ventajas e inconvenientes. Criterio **RA4 a)**.

!!! example "Descarga para este apartado"
    - [`comparativa-modelos` (ZIP)](../descargas/ut6/01-introduccion/comparativa-modelos.zip): los mismos libros en el modelo relacional y en el objeto-relacional

## 1. El problema: objetos y tablas no encajan

Los programas Java trabajan con **objetos**: un socio tiene un nombre, un estado, un domicilio formado por varios campos y una lista de teléfonos. Una tabla relacional, en cambio, es plana: cada celda contiene un único valor simple y las listas se reparten en otras tablas. Pasar de un modelo al otro obliga a escribir código de conversión, y a esa diferencia se le llama **desajuste objeto-relacional** (*impedance mismatch*).

Veamos qué ocurre con un socio, que tiene un domicilio y varios teléfonos:

```java
record Socio(int id, String nombre, Direccion domicilio, List<String> telefonos) { }
```

En el modelo relacional clásico hay que repartir esta información:

- Los campos del domicilio, en columnas separadas (`calle`, `ciudad`, `cp`) o en otra tabla.
- Los teléfonos, en una tabla aparte con una clave ajena al socio.
- El estado (activo, sancionado, baja), en una columna de texto que la base de datos no vigila: nada impide guardar `'castigado'`.

Cada vez que se lee un socio hay que reunir las tablas, y cada vez que se guarda hay que repartirlo. Ese trabajo es el que los modelos de esta unidad intentan reducir.

## 2. Bases de datos objeto-relacionales

Una base de datos **objeto-relacional** es una base de datos relacional que incorpora ideas de la orientación a objetos. Sigue siendo relacional: los datos están en tablas, se consultan con SQL y se protegen con claves y transacciones. Pero admite además:

| Característica | Qué permite | Lo veremos en |
|---|---|---|
| **Tipos definidos por el usuario** | Crear tipos propios: enumerados (`estado_socio`) y compuestos (`direccion`) | 6.2 |
| **Colecciones** | Guardar una lista de valores en una columna (arrays) | 6.2 |
| **Documentos** | Guardar un documento JSON y consultar su contenido | 6.3 |
| **Funciones y operadores propios** | Ampliar el lenguaje con lógica de la propia base de datos | 6.2 y 6.3 |
| **Herencia entre tablas** | Que una tabla herede las columnas de otra | Solo se menciona |

**PostgreSQL** es el ejemplo más completo de código abierto. Otros productos, como **Oracle Database**, también ofrecen tipos de objeto, cada uno con su propia sintaxis. Lo que aprendas con PostgreSQL te sirve para entender el modelo, pero las órdenes concretas cambian entre productos.

![El mismo libro en cuatro modelos de datos](img/modelos-comparados.svg)

## 3. Bases de datos orientadas a objetos

Una base de datos **orientada a objetos** (BDOO) no usa tablas: guarda directamente los **objetos** de un programa, con sus atributos, sus referencias a otros objetos y su herencia. Cada objeto tiene una **identidad** propia, y se pueden recuperar siguiendo las referencias, como se navega entre objetos en Java.

```java
// Idea de una BDOO: se guarda el objeto tal cual y se recupera por consulta de objetos
bd.guardar(socio);
List<Socio> madrilenos = bd.consultar(Socio.class, s -> s.domicilio().ciudad().equals("Madrid"));
```

Este fragmento es solo ilustrativo: cada producto tiene su propia API. Algunos productos que se han usado son **ObjectDB** (para Java, compatible con JPA) o **db4o**, que ya no se desarrolla. Existe un estándar histórico, **ODMG**, con un lenguaje de consultas llamado **OQL**.

Aunque la idea es atractiva, su uso es hoy muy minoritario. Las razones principales:

- El ecosistema de herramientas, informes y conocimiento disponible es mucho menor que el de SQL.
- Los datos quedan muy ligados al lenguaje de programación y a la versión de las clases.
- Otras aplicaciones (informes, análisis, otros lenguajes) tienen difícil acceder a los datos.
- Los ORM, como Hibernate (UT4), ofrecen una alternativa: trabajar con objetos en Java guardándolos en una base relacional.

Por eso, en este curso las BDOO se estudian a nivel conceptual, y la parte práctica se centra en PostgreSQL.

## 4. Comparación de modelos

Ya conoces tres modelos. Esta tabla los reúne con el objeto-relacional y el orientado a objetos.

| | Relacional | Objeto-relacional | Orientado a objetos | Documental |
|---|---|---|---|---|
| **Unidad de datos** | Fila de una tabla | Fila con tipos propios | Objeto | Documento |
| **Esquema** | Fijo | Fijo, con tipos ampliables | Las clases del programa | Flexible |
| **Lenguaje** | SQL | SQL ampliado | Consultas de objetos (OQL, API propia) | El de cada producto |
| **Relaciones** | Claves ajenas | Claves ajenas y datos anidados | Referencias entre objetos | Datos embebidos o referencias |
| **Transacciones** | Sí, maduras | Sí, maduras | Depende del producto | Según el producto |
| **Presencia actual** | Dominante | Muy extendida (PostgreSQL, Oracle) | Residual | Extendida |
| **Ejemplos** | MySQL, SQL Server | PostgreSQL, Oracle Database | ObjectDB | MongoDB |

## 5. Ventajas e inconvenientes

Valorar un modelo consiste en saber **en qué situaciones ayuda** y **cuándo da problemas**.

**Bases de datos objeto-relacionales**

| Ventajas | Inconvenientes |
|---|---|
| Conservan SQL, transacciones y todo el ecosistema relacional | Cada producto implementa los tipos de forma distinta: se pierde portabilidad |
| Los datos se parecen más a los objetos del programa | Usar tipos propios puede complicar las consultas y el acceso desde algunos ORM |
| Una sola tabla puede contener lo que antes eran varias | Se puede abusar y repetir datos que convendría normalizar |
| Una misma base de datos sirve para datos tabulares y documentos | Los datos anidados son más difíciles de consultar y de comprobar que las columnas simples |

**Bases de datos orientadas a objetos**

| Ventajas | Inconvenientes |
|---|---|
| No hay conversión entre objetos y datos almacenados | Ecosistema pequeño y pocos profesionales que los conozcan |
| Navegar entre objetos relacionados es natural | Datos muy ligados a un lenguaje y a la versión de las clases |
| Cómodas para modelos con mucha herencia y estructuras complejas | Consultas y herramientas de análisis más limitadas que con SQL |

## 6. En qué se usa cada modelo

En una empresa no se elige un modelo por moda, sino según los datos y los requisitos. Algunas pautas habituales:

- **Datos con relaciones claras y que deben ser siempre coherentes** (pedidos, facturas, reservas, expedientes): modelo relacional. Es el caso general.
- **Datos relacionales con algunas partes variables o con listas** (un producto con atributos que cambian según su categoría, un cliente con varios teléfonos): modelo objeto-relacional. Se mantiene la tabla y se usa un array o una columna JSON para la parte variable.
- **Datos con estructura muy variable, o muchas lecturas de documentos completos** (catálogos, contenidos, registros de actividad): modelo documental.
- **Grandes jerarquías de objetos de un único programa**: casi siempre se resuelve con un ORM sobre una base relacional.

Un hecho importante para el mundo laboral: muchas empresas usan **PostgreSQL** como base de datos principal, y sus tipos `jsonb` y arrays hacen que en bastantes proyectos no sea necesario añadir además una base de datos documental.

## 7. Un ejemplo para comparar

El proyecto [`comparativa-modelos` (ZIP)](../descargas/ut6/01-introduccion/comparativa-modelos.zip) guarda tres libros de la biblioteca de dos formas. Cada script crea su propio esquema (`comparativa_rel` y `comparativa_or`), así que no toca tus tablas de la biblioteca.

**Modelo relacional clásico.** Para mostrar un libro con su autor y sus géneros hay que unir cuatro tablas (`libros`, `autores`, `generos` y `libro_genero`):

```sql
SELECT l.titulo, a.nombre, string_agg(g.nombre, ', ' ORDER BY g.nombre) AS generos
FROM libros l
JOIN autores a       ON a.id = l.autor_id
JOIN libro_genero lg ON lg.libro_id = l.id
JOIN generos g       ON g.id = lg.genero_id
WHERE l.id = 'L006'
GROUP BY l.titulo, a.nombre;
```

```text
 titulo |      nombre       |      generos
--------+-------------------+-------------------
 Niebla | Miguel de Unamuno | filosofía, novela
```

**Modelo objeto-relacional.** Con un tipo compuesto para el autor y un array para los géneros, una sola tabla contiene todo, y se lee con una consulta simple:

```sql
SELECT titulo, (autor).nombre AS autor, generos FROM libros WHERE id = 'L006';
```

```text
 titulo |       autor       |      generos
--------+-------------------+--------------------
 Niebla | Miguel de Unamuno | {novela,filosofía}
```

La comparación tiene su contrapartida. Si cambia el nombre de un autor, en el modelo relacional se modifica **una sola fila** (`UPDATE 1`), pero en el objeto-relacional hay que modificar **todos los libros que lo contienen** (`UPDATE 2`, porque Unamuno tiene dos libros). Es el precio de repetir datos: el modelo objeto-relacional simplifica la lectura, y el normalizado simplifica la actualización.

## 8. Laboratorio

Ejecuta los dos scripts del proyecto [`comparativa-modelos` (ZIP)](../descargas/ut6/01-introduccion/comparativa-modelos.zip) con `psql`:

```bash
psql -h localhost -U alumno -d biblioteca -f comparativa-relacional.sql
psql -h localhost -U alumno -d biblioteca -f comparativa-objeto-relacional.sql
```

1. Compara las dos consultas de lectura. ¿Cuántas tablas intervienen en cada una?
2. Fíjate en el `UPDATE` de cada script y en el número de filas que modifica. ¿A qué se debe la diferencia?
3. Añade un cuarto libro de Carmen Laforet en cada modelo. ¿En cuál tienes que escribir menos? ¿En cuál hay riesgo de escribir mal el nombre del autor?

## 9. Comprueba lo aprendido

1. ¿Qué es el desajuste objeto-relacional? Pon un ejemplo con un objeto de tu elección.
2. ¿Qué diferencia hay entre una base de datos objeto-relacional y una orientada a objetos?
3. Indica una ventaja y un inconveniente de guardar una lista de teléfonos en un array en lugar de una tabla aparte.
4. ¿Por qué las bases de datos orientadas a objetos se usan hoy poco?
5. Una empresa guarda facturas con sus líneas y necesita que los importes sean siempre coherentes. ¿Qué modelo elegirías y por qué?
