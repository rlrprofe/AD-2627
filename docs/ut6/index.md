# UT6. Bases de datos objeto-relacionales y orientadas a objetos

En las unidades anteriores hemos trabajado con ficheros (UT1), con bases de datos relacionales mediante JDBC (UT2) y un ORM (UT4), con componentes de acceso a datos (UT3) y con una base de datos documental (UT5). Cada modelo tiene sus puntos fuertes, y en una empresa es habitual encontrarse varios a la vez.

En esta unidad estudiamos un modelo intermedio: las bases de datos **objeto-relacionales**. Mantienen todo lo bueno del modelo relacional (tablas, SQL, claves, transacciones) y le añaden **tipos de datos propios**, **listas** y **documentos JSON**, que acercan los datos a los objetos que manejamos en Java. Trabajaremos con **PostgreSQL**, una de las bases de datos más utilizadas en el mundo empresarial. También veremos qué son las bases de datos **orientadas a objetos** y por qué se usan poco.

La unidad termina construyendo un **componente de acceso a datos** que ofrece una única interfaz y dos implementaciones: una con **JDBC** y otra con **Hibernate**.

!!! info "Resultados de aprendizaje"
    - **RA4 completo (5 % del módulo):** desarrolla aplicaciones que gestionan la información almacenada en bases de datos objeto relacionales y orientadas a objetos valorando sus características y utilizando los mecanismos de acceso incorporados. Se trabajan los **CE a), b), c), d), e), f), g) y h)**.
    - **RA6, CE f):** programa componentes que gestionan información almacenada en bases de datos objeto relacionales y orientadas a objetos.

## Contenidos de la programación

Antes de empezar, sigue los pasos de **[Preparar el equipo](00-instalacion.md)**.

| Bloque | Qué aprenderemos |
|---|---|
| [6.1. Introducción](01-introduccion.md) | Modelo objeto-relacional, bases de datos orientadas a objetos y comparación con otros modelos |
| [6.2. Tipos de PostgreSQL](02-tipos.md) | Enumerados, tipos compuestos y arrays |
| [6.3. Documentos JSON con JSONB](03-jsonb.md) | Consultar y modificar documentos dentro de una tabla |
| [6.4. Persistencia con JDBC](04-jdbc.md) | Conexión, objetos simples y objetos estructurados |
| [6.5. Transacciones](05-transacciones.md) | Operaciones con varios pasos y acceso concurrente |
| [6.6. Componente con Hibernate](06-componente.md) | Interfaz, dos implementaciones, pruebas y documentación |
| [6.7. Actividades y descargas](07-actividades.md) | Prácticas y proyectos |

Como material de consulta tienes la [chuleta de PostgreSQL (PDF)](../descargas/ut6/chuleta-postgresql.pdf) y el [glosario](10-glosario.md).

Cada apartado con código termina con una **práctica guiada** descargable: enunciado en PDF y recursos de partida. Tienes todas reunidas en [Actividades y descargas](07-actividades.md).

## Criterios de evaluación

Estos son los criterios de la unidad y el apartado en el que se trabaja cada uno.

| CE | Criterio de evaluación | Apartado |
|---|---|---|
| **RA4 a)** | Se han valorado las ventajas e inconvenientes de utilizar bases de datos que almacenan objetos. | 6.1 |
| **RA4 b)** | Se ha establecido y cerrado conexiones. | 6.4 |
| **RA4 c)** | Se ha gestionado la persistencia de objetos simples. | 6.2 y 6.4 |
| **RA4 d)** | Se ha gestionado la persistencia de objetos estructurados. | 6.2, 6.3 y 6.4 |
| **RA4 e)** | Se han desarrollado aplicaciones que efectúan consultas sobre las bases de datos. | 6.2, 6.3, 6.4 y 6.6 |
| **RA4 f)** | Se han modificado los objetos almacenados. | 6.2, 6.3, 6.4 y 6.6 |
| **RA4 g)** | Se han gestionado las transacciones. | 6.5 |
| **RA4 h)** | Se han probado y documentado las aplicaciones desarrolladas. | 6.6 |
| **RA6 f)** | Se han programado componentes que gestionan información almacenada en bases de datos objeto relacionales y orientadas a objetos. | 6.6 |

## Evaluación

La UT6 se evalúa con **prueba objetiva (40 %)** y **práctica o prácticas (60 %)**, según la programación. El RA4 representa el **5 % de la calificación del módulo**. Los criterios a), b), c) y d) pesan un **25 % cada uno** dentro del RA. Los criterios e), f), g) y h) se trabajan y se integran en las prácticas de la unidad.

Las condiciones concretas de la práctica se comunicarán en clase y en el aula virtual.

## Mapa de la unidad

El recorrido va de lo conceptual a lo práctico. Utilizaremos como hilo conductor la **biblioteca** de las unidades anteriores, para que puedas comparar los mismos datos en distintos modelos. Las prácticas guiadas usan un segundo caso, un **gimnasio**, para que apliques lo aprendido a datos nuevos.

```text
Qué es una base de datos objeto-relacional (6.1)
                │
                ▼
Tipos propios: enumerados, compuestos y arrays (6.2)
                │
                ▼
Documentos JSON dentro de una tabla (6.3)
                │
                ▼
Conexión y persistencia de objetos con JDBC (6.4)
                │
                ▼
Transacciones y concurrencia (6.5)
                │
                ▼
Componente de acceso a datos: JDBC y Hibernate (6.6)
```

## Cómo utilizar estos apuntes

Avanza en orden, porque cada apartado se apoya en el anterior. En cada uno, lee primero la explicación, ejecuta después el ejemplo, **cambia algo** y comprueba qué ocurre. Termina con las preguntas y la práctica guiada.

Los ejemplos de SQL se ejecutan con `psql`, la consola de PostgreSQL. Los ejemplos Java están planteados para **JDK 21** y **Maven**, y necesitan **PostgreSQL 14 o superior**.

## Materiales de ejemplo

Cada apartado incluye sus descargas: scripts SQL y proyectos Maven completos.

[Consulta el índice de proyectos y descargas](07-actividades.md).
