# 6.2. Tipos de PostgreSQL

!!! abstract "Al terminar este apartado sabrás"
    Crear y utilizar tipos enumerados, tipos compuestos y arrays en PostgreSQL, consultarlos y modificarlos con SQL, y decidir cuándo conviene usarlos. Criterios **RA4 c) y d)** y primera parte de **RA4 e) y f)**.

!!! example "Descarga para este apartado"
    - [`ejemplos-tipos` (ZIP)](../descargas/ut6/02-tipos/ejemplos-tipos.zip): script `ejemplos-tipos.sql` con todos los ejemplos del apartado
    - [`biblioteca-datos` (ZIP)](../descargas/ut6/biblioteca-datos.zip): tablas y datos de la biblioteca, necesarios para ejecutarlos

En el apartado anterior vimos que el modelo objeto-relacional permite acercar los datos a los objetos. Aquí lo comprobamos con las tres herramientas que más se utilizan en PostgreSQL: los **enumerados**, los **tipos compuestos** y los **arrays**. Los ejemplos usan las tablas de la biblioteca que cargaste en [Preparar el equipo](00-instalacion.md).

![Tipos de PostgreSQL que aparecen en la tabla socios](img/tipos-postgresql.svg)

## 1. El esquema de la biblioteca

Esta es la definición de las tablas `socios` y `libros`. Observa las columnas que usan tipos propios o listas:

```sql
CREATE TYPE estado_socio AS ENUM ('activo', 'sancionado', 'baja');
CREATE TYPE direccion    AS (calle text, ciudad text, cp text);

CREATE TABLE socios (
    id         integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre     text         NOT NULL,
    estado     estado_socio NOT NULL DEFAULT 'activo',
    domicilio  direccion,
    telefonos  text[]       NOT NULL DEFAULT '{}'
);

CREATE TABLE libros (
    codigo     text    PRIMARY KEY,
    titulo     text    NOT NULL,
    anio       integer NOT NULL,
    ejemplares integer NOT NULL CHECK (ejemplares >= 0),
    generos    text[]  NOT NULL DEFAULT '{}',
    detalles   jsonb   NOT NULL DEFAULT '{}'
);
```

`GENERATED ALWAYS AS IDENTITY` hace que la base de datos asigne el `id` automáticamente, y `CHECK` impone una condición que todas las filas deben cumplir. La columna `detalles` la estudiamos en el [apartado 6.3](03-jsonb.md).

Para ejecutar los ejemplos, abre `psql` en la carpeta de [`ejemplos-tipos` (ZIP)](../descargas/ut6/02-tipos/ejemplos-tipos.zip) y ejecuta `\i ejemplos-tipos.sql`, o bien:

```bash
psql -h localhost -U alumno -d biblioteca -f ejemplos-tipos.sql
```

Los bloques que modifican datos terminan con `ROLLBACK`, que deshace los cambios, así que puedes repetirlos sin estropear los datos.

## 2. Tipos enumerados

Un **enumerado** es un tipo cuyos valores pertenecen a una lista fija. El estado de un socio solo puede ser `activo`, `sancionado` o `baja`.

```sql
CREATE TYPE estado_socio AS ENUM ('activo', 'sancionado', 'baja');
```

Se usa como cualquier otro tipo en una columna. Con `enum_range` se ve la lista de valores y con una condición normal se filtra:

```sql
SELECT enum_range(NULL::estado_socio) AS valores;
SELECT nombre, estado FROM socios WHERE estado = 'activo' ORDER BY id;
```

```text
         valores
--------------------------
 {activo,sancionado,baja}

   nombre    | estado
-------------+--------
 Ana Ruiz    | activo
 Luis Pérez  | activo
 Pablo Núñez | activo
```

La ventaja principal es que **la base de datos vigila los valores**. Un valor que no está en la lista se rechaza:

```sql
INSERT INTO socios (nombre, estado) VALUES ('Prueba', 'castigado');
```

```text
ERROR:  invalid input value for enum estado_socio: "castigado"
```

Otra característica importante es que los valores **tienen un orden: el de su declaración**, no el alfabético. Por eso `ORDER BY estado` muestra primero los activos, luego los sancionados y por último los de baja, y se pueden comparar:

```sql
SELECT nombre, estado FROM socios WHERE estado >= 'sancionado' ORDER BY id;
```

```text
  nombre   |   estado
-----------+------------
 Marta Gil | sancionado
 Sara León | baja
```

Los enumerados son adecuados cuando la lista es **corta y estable**. Se pueden añadir valores con `ALTER TYPE ... ADD VALUE`, pero no se pueden quitar fácilmente. Si la lista cambia a menudo o los valores necesitan atributos propios (una descripción, un color), es mejor una tabla aparte referenciada con una clave ajena.

## 3. Tipos compuestos

Un **tipo compuesto** agrupa varios campos con nombre bajo un solo tipo. Es lo más parecido a un objeto con atributos: la dirección de un socio tiene calle, ciudad y código postal.

```sql
CREATE TYPE direccion AS (calle text, ciudad text, cp text);
```

Para **insertar** un valor compuesto se usa `ROW(...)`, con los campos en el orden en que se declararon, y se convierte al tipo con `::direccion`:

```sql
INSERT INTO socios (nombre, domicilio)
VALUES ('Elena Mora', ROW('Calle Olmo 9', 'Leganés', '28911')::direccion)
RETURNING id, nombre, domicilio;
```

```text
 id |   nombre   |           domicilio
----+------------+--------------------------------
  6 | Elena Mora | ("Calle Olmo 9",Leganés,28911)
```

`RETURNING` devuelve los valores de la fila insertada, y es la forma de conocer el `id` que ha generado la base de datos. Fíjate en cómo PostgreSQL muestra el valor: entre paréntesis y con los campos separados por comas.

Para **leer** un campo hay que escribir la columna entre paréntesis y después el punto y el nombre del campo:

```sql
SELECT nombre, (domicilio).ciudad, (domicilio).cp
FROM socios
WHERE (domicilio).ciudad = 'Madrid'
ORDER BY id;
```

```text
  nombre   | ciudad |  cp
-----------+--------+-------
 Ana Ruiz  | Madrid | 28013
 Marta Gil | Madrid | 28028
 Sara León | Madrid | 28012
```

Los paréntesis son obligatorios. Sin ellos, PostgreSQL interpreta que `domicilio` es el nombre de una tabla:

```text
ERROR:  missing FROM-clause entry for table "domicilio"
```

Para **modificar** un solo campo, se escribe en la parte izquierda del `SET`, **sin paréntesis**:

```sql
UPDATE socios SET domicilio.cp = '28014' WHERE id = 1;
```

```text
  nombre  |           domicilio
----------+--------------------------------
 Ana Ruiz | ("Calle Mayor 5",Madrid,28014)
```

Los tipos compuestos tienen limitaciones: no pueden llevar restricciones por campo (como `NOT NULL`) y no se pueden relacionar con otras tablas mediante claves ajenas. Son adecuados para datos que **pertenecen a una única fila** y siempre se usan juntos, como una dirección o unas coordenadas. Si el dato tiene vida propia o se comparte entre filas, es mejor una tabla.

## 4. Arrays

Un **array** es una lista de valores del mismo tipo guardada en una sola columna. Se declara añadiendo `[]` al tipo: `text[]` es una lista de textos. Así se guardan los géneros de un libro o los teléfonos de un socio sin crear tablas auxiliares.

Un array se escribe como texto entre llaves, `'{novela,realismo}'`, o con la función `ARRAY[...]`. Los índices **empiezan en 1**, no en 0:

```sql
SELECT titulo, generos[1] AS primero, cardinality(generos) AS cuantos
FROM libros ORDER BY codigo LIMIT 4;
```

```text
       titulo        | primero | cuantos
---------------------+---------+---------
 Marianela           | novela  |       2
 La Regenta          | novela  |       2
 Los pazos de Ulloa  | novela  |       2
 Fortunata y Jacinta | novela  |       2
```

`cardinality` devuelve el número de elementos. Para **buscar** dentro de un array hay dos operaciones habituales:

| Operación | Significado |
|---|---|
| `'filosofía' = ANY (generos)` | Algún elemento del array es igual a ese valor |
| `generos @> ARRAY['novela', 'realismo']` | El array contiene todos esos valores |

```sql
SELECT titulo FROM libros WHERE 'filosofía' = ANY (generos);
SELECT titulo FROM libros WHERE generos @> ARRAY['novela', 'realismo'] ORDER BY codigo;
```

```text
 titulo
--------
 Niebla

       titulo
---------------------
 Marianela
 La Regenta
 Fortunata y Jacinta
 Misericordia
```

Para **trabajar con cada elemento como si fuera una fila** se usa `unnest`. Con él se puede, por ejemplo, contar cuántos libros hay de cada género:

```sql
SELECT unnest(generos) AS genero, count(*) AS libros
FROM libros GROUP BY genero ORDER BY libros DESC, genero;
```

```text
   genero    | libros
-------------+--------
 novela      |      8
 realismo    |      4
 filosofía   |      1
 naturalismo |      1
 posguerra   |      1
```

Para **modificar** un array se usan funciones que devuelven un array nuevo, y se asigna el resultado a la columna. No se cambian elementos sueltos:

```sql
UPDATE libros SET generos = array_append(generos, 'clásico') WHERE codigo = 'L001';
UPDATE libros SET generos = array_remove(generos, 'realismo') WHERE codigo = 'L001';
SELECT codigo, generos FROM libros WHERE codigo = 'L001';
```

```text
 codigo |     generos
--------+------------------
 L001   | {novela,clásico}
```

Un array vacío se escribe `'{}'`. Fíjate en la tabla de socios: Marta Gil no tiene teléfonos, y su `cardinality(telefonos)` vale 0.

Los arrays resultan cómodos para **listas pequeñas de valores simples** que se leen y se guardan siempre juntas. Tienen límites claros: no se puede crear una clave ajena sobre sus elementos, y si cada elemento necesita atributos propios (un teléfono con su tipo y su fecha de alta), o hay que buscar con mucha frecuencia por ellos, es mejor una tabla aparte.

## 5. Otros mecanismos que conviene conocer

PostgreSQL ofrece más herramientas de este tipo que no desarrollaremos, pero que te encontrarás en proyectos reales:

- **Dominios** (`CREATE DOMAIN`): un tipo base con una restricción que se reutiliza en varias tablas. Por ejemplo, un `codigo_postal` que siempre debe tener cinco cifras:

    ```sql
    CREATE DOMAIN codigo_postal AS text CHECK (VALUE ~ '^[0-9]{5}$');
    ```

    Si se intenta guardar `'2801'`, la base de datos responde con `value for domain codigo_postal violates check constraint`. El script del apartado incluye este ejemplo.
- **Herencia de tablas** (`INHERITS`): una tabla hija hereda las columnas de la padre. Es una característica propia de PostgreSQL que casi no se usa en proyectos nuevos.
- **Tipos de rango** (por ejemplo `daterange`): representan intervalos y son útiles en reservas y calendarios.

## 6. Cuándo usar tipos propios

La pregunta práctica es siempre si un dato debe ir en una columna con tipo propio o en una tabla relacionada.

| Situación | Opción recomendada |
|---|---|
| Lista corta y fija de valores permitidos (estados, tipos) | Enumerado |
| Grupo de campos que siempre se usan juntos y pertenecen a una fila | Tipo compuesto |
| Lista pequeña de valores simples, sin atributos propios | Array |
| Datos con identidad propia, compartidos o con muchas relaciones | Tabla aparte |
| Lista de valores que cambia mucho o se consulta continuamente | Tabla aparte |

En proyectos de empresa pesan además otros factores: los **informes** y las herramientas externas suelen entender mejor las columnas simples que los tipos propios, y los **ORM** necesitan configuración adicional para mapearlos (lo veremos en 6.6). Usa tipos propios cuando aporten claridad o seguridad, no por usarlos.

## 7. Laboratorio

Abre `psql` y ejecuta, una a una, las órdenes de [`ejemplos-tipos` (ZIP)](../descargas/ut6/02-tipos/ejemplos-tipos.zip).

1. Intenta insertar un socio con estado `'castigado'`. Lee el error con atención.
2. Escribe una consulta que muestre los socios de Madrid con el teléfono principal (el primero del array). ¿Qué sale para los que no tienen teléfonos?
3. Cambia con un `UPDATE` la ciudad de Luis Pérez a `'Madrid'` modificando solo ese campo. Después deshaz el cambio.
4. Obtén cuántos socios tienen cada estado, ordenados por estado. ¿En qué orden salen?

## 8. Comprueba lo aprendido

1. ¿Qué ventaja tiene un enumerado frente a una columna de texto con valores libres? ¿Y qué inconveniente?
2. ¿Por qué hay que escribir `(domicilio).ciudad` con paréntesis?
3. ¿Qué diferencia hay entre `= ANY (generos)` y `@>`?
4. ¿Cómo sabes cuántos elementos tiene un array? ¿Cuál es el índice del primero?
5. Una empresa quiere guardar los teléfonos de sus clientes, con el tipo de cada uno (móvil o fijo) y la fecha en que se dieron de alta. ¿Usarías un array? ¿Por qué?

## Práctica guiada

Descarga **[Práctica: tipos propios de PostgreSQL (ZIP)](../descargas/ut6/practicas/practica-01-tipos.zip)**. Incluye el enunciado en PDF y la plantilla del script.
