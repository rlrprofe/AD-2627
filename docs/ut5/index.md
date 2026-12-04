# UT5. Bases de datos documentales

En las unidades anteriores hemos guardado la información en **ficheros** (UT1), en **bases de datos relacionales mediante JDBC** (UT2) y mediante un **ORM** (UT4), y hemos aprendido a organizar el acceso a datos en **componentes** (UT3). En todos los casos con base de datos, los datos se repartían en tablas relacionadas.

En esta unidad cambiamos de modelo. En una **base de datos documental**, cada elemento se guarda como un **documento**: una estructura parecida a un objeto JSON que puede contener listas y otros documentos. Aprenderemos qué aporta este modelo, cuándo conviene y cómo trabajar con él desde Java utilizando **MongoDB**.

!!! info "Resultados de aprendizaje"
    - **RA5 completo (20 % del módulo):** desarrolla aplicaciones que gestionan la información almacenada en bases de datos documentales nativas evaluando y utilizando clases específicas. Se trabajan los **CE a), b), c), d) y e)**.
    - **RA6, CE g):** programa componentes que gestionan información almacenada en bases de datos documentales nativas.

## Contenidos de la programación

Antes de empezar, sigue los pasos de **[Preparar el equipo](00-instalacion.md)**.

| Bloque | Qué aprenderemos |
|---|---|
| [5.1. Introducción](01-introduccion.md) | Bases de datos NoSQL, tipos, productos y comparación con las relacionales |
| [5.2. Documentos y colecciones](02-documentos.md) | Estructura de los datos, consola `mongosh` y diseño de documentos |
| [5.3. Conexión desde Java](03-conexion.md) | Driver oficial, URI de conexión y control de errores |
| [5.4. CRUD desde Java](04-crud.md) | Gestión de colecciones y documentos |
| [5.5. Consultas](05-consultas.md) | Filtros, orden, paginación y agregación |
| [5.6. Componente de acceso a datos](06-componente.md) | Interfaz, DAO, servicio y pruebas |
| [5.7. Actividades y descargas](07-actividades.md) | Prácticas y proyectos |

Como material de consulta tienes la [chuleta de MongoDB (PDF)](../descargas/ut5/chuleta-mongodb.pdf), el [glosario](10-glosario.md) y un [anexo sobre Python](09-anexo-python.md).

Cada apartado con código termina con una **práctica guiada** descargable: enunciado en PDF y recursos de partida. Tienes todas reunidas en [Actividades y descargas](07-actividades.md).

## Criterios de evaluación

Estos son los criterios de la unidad y el apartado en el que se trabaja cada uno.

| CE | Criterio de evaluación | Apartado |
|---|---|---|
| **RA5 a)** | Se han valorado las ventajas e inconvenientes de utilizar bases de datos documentales nativas. | 5.1 |
| **RA5 b)** | Se ha establecido la conexión con la base de datos. | 5.3 |
| **RA5 c)** | Se han desarrollado aplicaciones que efectúan consultas sobre el contenido de la base de datos. | 5.5 |
| **RA5 d)** | Se han añadido y eliminado colecciones de la base de datos. | 5.2 y 5.4 |
| **RA5 e)** | Se han desarrollado aplicaciones para añadir, modificar y eliminar documentos de la base de datos. | 5.2 y 5.4 |
| **RA6 g)** | Se han programado componentes que gestionan información almacenada en bases de datos documentales nativas. | 5.6 |

## Evaluación

La UT5 se evalúa con **prueba objetiva (40 %)** y **práctica o prácticas (60 %)**, según la programación. El RA5 representa el **20 % de la calificación del módulo**. Sus cinco criterios tienen el mismo peso dentro del RA (20 % cada uno).

Las condiciones concretas de la práctica se comunicarán en clase y en el aula virtual.

## Mapa de la unidad

El recorrido va de lo conceptual a lo práctico. Utilizaremos como hilo conductor la **biblioteca** de la UT4, para que puedas comparar los mismos datos en tablas y en documentos.

```text
Qué es una base de datos documental (5.1)
                │
                ▼
Documentos y colecciones en la consola (5.2)
                │
                ▼
Conexión desde Java (5.3)
                │
                ├── Crear, modificar y borrar (5.4)
                └── Consultar y resumir (5.5)
                          │
                          ▼
        Componente de acceso a datos (5.6)
```

## Cómo utilizar estos apuntes

Avanza en orden, porque cada apartado se apoya en el anterior. En cada uno, lee primero la explicación, ejecuta después el ejemplo, **cambia algo** y comprueba qué ocurre. Termina con las preguntas y la práctica guiada.

Los ejemplos Java están planteados para **JDK 21** y **Maven**.

## Materiales de ejemplo

Cada apartado incluye sus descargas: scripts para la consola y proyectos Maven completos.

[Consulta el índice de proyectos y descargas](07-actividades.md).
