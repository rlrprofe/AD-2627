# UT4. Persistencia con ORM (Hibernate)

En las unidades anteriores hemos trabajado con ficheros, JDBC y componentes de acceso a datos. Ahora aprenderemos a **guardar y recuperar objetos Java en una base de datos relacional** mediante Hibernate. En vez de escribir manualmente cada `INSERT`, `UPDATE` o `DELETE`, describiremos cómo se corresponde una clase Java con una tabla y dejaremos que el ORM gestione muchas operaciones.

!!! info "Resultados de aprendizaje"
    - **RA3 completo (20 % del módulo):** gestiona la persistencia identificando herramientas ORM y desarrollando aplicaciones que las utilizan. Se trabajan los **CE a), b), c), d), e), f) y g)**.
    - **RA6, CE e):** programa componentes que gestionan información usando mapeo objeto-relacional.

## Contenidos de la programación

Antes de empezar, lee **[el mapa de nombres](00-antes-de-empezar.md)**.

| Bloque | Qué aprenderemos |
|---|---|
| [4.1. Introducción](01-introduccion.md) · [Actividades](01-actividades-introduccion.md) | Persistencia y ORM frente a JDBC |
| 4.2. Mapeo: [nativo](02-mapeo.md) · [Práctica](02-practica-nativo.md) · [Jakarta](02-jakarta.md) | Configuración, XML y anotaciones |
| [4.3. Estados](03-estados.md) | Estados de las entidades |
| 4.4. [Relaciones](04-relaciones.md) · [Herencia](04-herencia.md) · [Ejercicios](04-ejercicios.md) | Asociaciones, herencia y carga diferida |
| [4.5. CRUD](05-crud.md) | Operaciones y transacciones |
| [4.6. Consultas](06-consultas.md) | JPQL, HQL y SQL nativo |
| [4.7. Desarrollo](07-desarrollo.md) | Aplicación por capas con DAO |
| [4.8. Actividades y descargas](08-actividades.md) | Prácticas y proyectos |

Cada apartado con código termina con una **práctica guiada** descargable: enunciado en PDF, proyecto de partida y scripts SQL. Tienes todas reunidas en [Actividades y descargas](08-actividades.md).

## Evaluación

La UT4 se evalúa con **prueba objetiva (40 %)** y **práctica o prácticas (60 %)**, según la programación. El RA3 representa el **20 % de la calificación del módulo**. Los siete CE del RA3 tienen el mismo peso dentro de ese RA (aproximadamente 14,29 % cada uno).

La práctica requerirá de un examen oral sobre la entrega realizada. 

## Cómo utilizar estos apuntes

Avanza en orden: comienza por un objeto simple, añade el mapeo, observa sus estados, realiza CRUD y finalmente integra las consultas y el componente DAO. Los fragmentos son didácticos: los **proyectos descargables** acompañan cada apartado, y el proyecto final reúne las piezas en una aplicación Maven.

!!! warning "Alcance"
    Hibernate nativo (`Session`, `SessionFactory`, XML `hbm.xml`) y Jakarta Persistence (`EntityManager`, anotaciones) son dos vías relacionadas, pero no idénticas. Se explican las dos; el proyecto integrador utiliza **Jakarta Persistence con Hibernate como proveedor**.

## Materiales de ejemplo

Esta unidad conserva la organización del curso anterior: **cada documento teórico se estudia junto a su proyecto de ejemplo**. Los apartados 4.2 a 4.7 incluyen descargas y recorridos guiados por las clases reales. En 4.4 encontrarás ejemplos independientes para cada asociación y estrategia de herencia.

[Consulta el índice de proyectos y descargas](08-actividades.md).
