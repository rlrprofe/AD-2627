# 5.7. Actividades y descargas

En este apartado tienes reunidas las actividades de consolidación, las prácticas guiadas y todos los proyectos de la unidad.

## Secuencia de trabajo

El orden recomendado es el de los apartados, porque cada uno se apoya en el anterior.

| Paso | Trabajo | Criterios |
|---|---|---|
| 1 | Modelo documental y preparación del equipo | RA5 a |
| 2 | `mongosh`, colecciones, documentos y diseño | RA5 d, e |
| 3 | Conexión desde Java | RA5 b |
| 4 | CRUD y colecciones desde Java | RA5 d, e |
| 5 | Consultas | RA5 c |
| 6 | Componente de acceso a datos e integración | RA6 g |

## Actividades

Resuélvelas por tu cuenta: usa los proyectos para consultar cómo se hace cada operación, no para copiarlos.

1. **Investigación.** Elige una base de datos NoSQL que no sea MongoDB y resume en una página su modelo, un caso de uso y una ventaja y un inconveniente frente a una relacional.
2. **Diseño.** Una tienda guarda pedidos con cliente, dirección de envío y varias líneas (producto, cantidad y precio). Escribe un documento de ejemplo y justifica qué embebes y qué referencias.
3. **Consola.** Crea una colección `peliculas` con cinco documentos que tengan un array y un documento embebido. Escribe una consulta que use cada uno.
4. **Colecciones.** Escribe un programa que muestre las colecciones de una base de datos y permita crear o borrar una por su nombre, pidiendo confirmación antes de borrar.
5. **CRUD.** Haz un menú para gestionar `peliculas`. Informa al usuario cuando una modificación o un borrado no encuentren nada.
6. **Consultas.** Añade al menú búsquedas por parte del título y por rango de años, y un recuento por género.
7. **Componente.** Reorganiza la actividad 5 con una interfaz `PeliculaDao` y una implementación para MongoDB.

## Prácticas guiadas

Cada ZIP contiene el enunciado en PDF y los recursos de partida.

| Apartado | Práctica |
|---|---|
| 5.2 Documentos y colecciones | [Descargar ZIP](../descargas/ut5/practicas/practica-02-mongosh.zip) |
| 5.4 CRUD desde Java | [Descargar ZIP](../descargas/ut5/practicas/practica-04-crud.zip) |
| 5.5 Consultas | [Descargar ZIP](../descargas/ut5/practicas/practica-05-consultas.zip) |
| 5.6 Componente | [Descargar ZIP](../descargas/ut5/practicas/practica-06-componente.zip) |

## Chuleta de MongoDB

Hoja de consulta rápida en dos caras: órdenes de `mongosh` en la primera y driver de Java en la segunda.

[Descargar la chuleta de MongoDB (PDF)](../descargas/ut5/chuleta-mongodb.pdf)

## Proyectos de ejemplo

Son completos y se pueden ejecutar tal como se descargan.

| Apartado | Proyecto | Descarga |
|---|---|---|
| 5.1 | `comparativa-modelos` (SQL y `mongosh`) | [Descargar ZIP](../descargas/ut5/01-introduccion/comparativa-modelos.zip) |
| 5.2 | `biblioteca-datos` (scripts de `mongosh`) | [Descargar ZIP](../descargas/ut5/biblioteca-datos.zip) |
| 5.3 | `mongo-conexion` | [Descargar ZIP](../descargas/ut5/03-conexion/mongo-conexion.zip) |
| 5.4 | `mongo-crud` | [Descargar ZIP](../descargas/ut5/04-crud/mongo-crud.zip) |
| 5.5 | `mongo-consultas` | [Descargar ZIP](../descargas/ut5/05-consultas/mongo-consultas.zip) |
| 5.6 | `mongo-componente` | [Descargar ZIP](../descargas/ut5/06-componente/mongo-componente.zip) |
| Anexo | `mongo-python` | [Descargar ZIP](../descargas/ut5/anexo/mongo-python.zip) |

!!! warning "Antes de ejecutar"
    Arranca MongoDB. Algunos ejemplos borran y vuelven a crear sus datos: no los uses sobre una base de datos con información que quieras conservar.
