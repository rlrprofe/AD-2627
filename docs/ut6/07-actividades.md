# 6.7. Actividades y descargas

En este apartado tienes reunidas las actividades de consolidación, las prácticas guiadas y todos los proyectos de la unidad.

## Secuencia de trabajo

El orden recomendado es el de los apartados, porque cada uno se apoya en el anterior.

| Paso | Trabajo | Criterios |
|---|---|---|
| 1 | Modelos de datos y preparación del equipo | RA4 a |
| 2 | Enumerados, tipos compuestos y arrays | RA4 c, d, e, f |
| 3 | Documentos JSONB | RA4 d, e, f |
| 4 | Conexión y persistencia de objetos con JDBC | RA4 b, c, d, e, f |
| 5 | Transacciones y concurrencia | RA4 g |
| 6 | Componente con JDBC y Hibernate, pruebas y documentación | RA4 e, f, h · RA6 f |

## Actividades

Resuélvelas por tu cuenta: usa los proyectos para consultar cómo se hace cada operación, no para copiarlos.

1. **Investigación.** Elige un producto de base de datos objeto-relacional que no sea PostgreSQL (por ejemplo, Oracle Database) y resume en una página qué tipos de objeto ofrece, un caso de uso y una ventaja y un inconveniente frente a PostgreSQL.
2. **Diseño.** Una tienda en línea guarda productos con nombre, precio, categoría (de una lista fija), medidas (largo, ancho y alto), etiquetas y unas características que cambian según la categoría. Indica, para cada dato, si usarías una columna simple, un enumerado, un tipo compuesto, un array, JSONB o una tabla aparte, y justifica cada decisión.
3. **Tipos propios.** Crea en `psql` la tabla `productos` del diseño anterior. Inserta cinco productos y escribe una consulta que use cada tipo: una condición sobre el enumerado, otra sobre un campo del compuesto y otra sobre el array.
4. **JSONB.** Crea una tabla `eventos` con una columna `jsonb` para el contenido de cada evento (usuario, acción y datos variables). Inserta ocho eventos con acciones distintas, y escribe una consulta que cuente cuántos hay de cada acción y otra que modifique un campo anidado.
5. **JDBC.** Escribe un programa con un menú que gestione `productos` con un DAO: alta, consulta por categoría, modificación del precio y baja. Informa al usuario cuando una modificación o un borrado no encuentren nada.
6. **Transacciones.** Una empresa tiene dos almacenes con existencias de cada producto. Programa el traspaso de unidades de uno a otro como una transacción: si no hay existencias suficientes, no debe cambiar nada. Comprueba con dos hilos que no se pueden vender las mismas unidades dos veces.
7. **Componente.** Reorganiza la actividad 5 con una interfaz `ProductoDao`, una implementación JDBC y una con Hibernate, y la clase de pruebas que sirva para las dos.
8. **Documentación.** Escribe el `README.md` del componente de la actividad 7: descripción, requisitos, configuración, cómo ejecutar y estructura. Añade Javadoc a la interfaz y genera la documentación con `mvn javadoc:javadoc`.

## Prácticas guiadas

Cada ZIP contiene el enunciado en PDF y los recursos de partida. Las prácticas utilizan un segundo caso, un **gimnasio**, para que apliques lo aprendido a datos nuevos.

| Apartado | Práctica |
|---|---|
| 6.2 Tipos de PostgreSQL | [Descargar ZIP](../descargas/ut6/practicas/practica-01-tipos.zip) |
| 6.3 JSONB | [Descargar ZIP](../descargas/ut6/practicas/practica-02-jsonb.zip) |
| 6.4 Persistencia con JDBC | [Descargar ZIP](../descargas/ut6/practicas/practica-03-jdbc.zip) |
| 6.5 Transacciones | [Descargar ZIP](../descargas/ut6/practicas/practica-04-transacciones.zip) |
| 6.6 Componente con Hibernate | [Descargar ZIP](../descargas/ut6/practicas/practica-05-componente.zip) |

## Chuleta de PostgreSQL

Hoja de consulta rápida en dos caras: tipos propios, JSONB y `psql` en la primera, y JDBC, transacciones y Hibernate en la segunda.

[Descargar la chuleta de PostgreSQL (PDF)](../descargas/ut6/chuleta-postgresql.pdf)

## Proyectos de ejemplo

Son completos y se pueden ejecutar tal como se descargan.

| Apartado | Proyecto | Descarga |
|---|---|---|
| Todos | `biblioteca-datos` (tablas y datos de la biblioteca) | [Descargar ZIP](../descargas/ut6/biblioteca-datos.zip) |
| 6.1 | `comparativa-modelos` (SQL relacional y objeto-relacional) | [Descargar ZIP](../descargas/ut6/01-introduccion/comparativa-modelos.zip) |
| 6.2 | `ejemplos-tipos` (script SQL) | [Descargar ZIP](../descargas/ut6/02-tipos/ejemplos-tipos.zip) |
| 6.3 | `ejemplos-jsonb` (script SQL) | [Descargar ZIP](../descargas/ut6/03-jsonb/ejemplos-jsonb.zip) |
| 6.4 | `jdbc-conexion` | [Descargar ZIP](../descargas/ut6/04-jdbc/jdbc-conexion.zip) |
| 6.4 | `jdbc-objetos` | [Descargar ZIP](../descargas/ut6/04-jdbc/jdbc-objetos.zip) |
| 6.5 | `jdbc-transacciones` | [Descargar ZIP](../descargas/ut6/05-transacciones/jdbc-transacciones.zip) |
| 6.6 | `biblioteca-componente` | [Descargar ZIP](../descargas/ut6/06-componente/biblioteca-componente.zip) |

!!! warning "Antes de ejecutar"
    Arranca PostgreSQL y define tu contraseña en `PG_PASSWORD`. Los scripts de la biblioteca y algunos proyectos **borran y vuelven a crear sus datos**: no los uses sobre una base de datos con información que quieras conservar.
