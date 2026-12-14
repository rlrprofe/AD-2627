# Acceso a Datos · 2.º DAM

[![Web del curso](https://img.shields.io/badge/web-rlrprofe.github.io%2FAD--2627-3949ab)](https://rlrprofe.github.io/AD-2627/)
[![Hecho con MkDocs Material](https://img.shields.io/badge/hecho%20con-MkDocs%20Material-526cfe)](https://squidfunk.github.io/mkdocs-material/)
![Curso 2026-2027](https://img.shields.io/badge/curso-2026--2027-00897b)

Material didáctico del módulo profesional **Acceso a Datos**, del segundo curso del ciclo formativo de grado superior de **Desarrollo de Aplicaciones Multiplataforma (DAM)**.

El módulo enseña a desarrollar aplicaciones que **almacenan, consultan, modifican y recuperan información** con distintos mecanismos de persistencia: ficheros, bases de datos relacionales con JDBC, ORM, bases de datos documentales y bases de datos objeto-relacionales.

**:point_right: Web del curso: <https://rlrprofe.github.io/AD-2627/>**

## Qué incluye

- **Teoría** explicada de forma progresiva, con el contexto antes del código y los términos técnicos aclarados.
- **Ejemplos de código** en Java 21 (y en Python para JSON y MongoDB), con esquemas y diagramas.
- **Prácticas guiadas** descargables en UT4, UT5 y UT6: enunciado en PDF, proyecto de partida y scripts SQL.
- **Proyectos de ejemplo** en formato ZIP, uno por apartado, junto al punto de la web donde se usan.
- **Actividades** de consolidación y ejercicios por unidad.
- **Material de consulta**: glosarios y chuletas en PDF (MongoDB y PostgreSQL).
- Un **anexo de Apache Maven** para los proyectos Java del módulo.

## Unidades de trabajo

| Unidad | Contenidos | RA y peso en la nota del módulo |
|---|---|---|
| **UT1 · Ficheros y formatos de intercambio de datos** | Ficheros, directorios y flujos; excepciones; serialización de objetos; JSON con `org.json`, Gson, Jackson y Python; XML con DOM, SAX y JAXB; XPath; conversión XML ↔ JSON | RA1 · 20 % |
| **UT2 · Conexión a bases de datos relacionales (JDBC)** | Drivers y conexión con MySQL; sentencias DDL y DML; `PreparedStatement` y `CallableStatement`; `ResultSet`; transacciones; buenas prácticas | RA2 · 20 % |
| **UT3 · Diseño y desarrollo de componentes de acceso a datos** | Programación orientada a componentes; arquitectura por capas (MVC + servicio + DAO); componentes para CSV y para MySQL; pruebas con JUnit 5; Javadoc; integración y empaquetado JAR | RA6 · 15 % (compartido con UT4, UT5 y UT6) |
| **UT4 · Persistencia con ORM (Hibernate)** | Introducción al ORM; Hibernate nativo y Jakarta Persistence; estados de las entidades; relaciones y herencia; CRUD y transacciones; consultas HQL, JPQL y SQL nativo; aplicación por capas | RA3 · 20 % |
| **UT5 · Bases de datos documentales** | Modelo NoSQL documental con MongoDB; `mongosh`; conexión desde Java; CRUD, consultas y agregación; componente de acceso a datos | RA5 · 20 % |
| **UT6 · Bases de datos objeto-relacionales y orientadas a objetos** | PostgreSQL: enumerados, tipos compuestos y arrays; documentos JSONB; persistencia con JDBC; transacciones y concurrencia; componente con JDBC y con Hibernate | RA4 · 5 % |
| **Anexo · Apache Maven** | Instalación, estructura, `pom.xml`, dependencias, ciclo de vida, comandos, empaquetado JAR e integración con el IDE | — |

El RA6 (componentes de acceso a datos) se trabaja de forma transversal: UT3 desarrolla sus criterios a, b, c, d, h e i; UT4 el e; UT5 el g; y UT6 el f. Cada guía de unidad detalla sus resultados de aprendizaje, criterios de evaluación e instrumentos de calificación.

### Hilos conductores

- **UT3:** una aplicación de gestión de productos que guarda los datos en un fichero CSV o en MySQL, según la implementación del DAO que se elija.
- **UT4, UT5 y UT6:** una **biblioteca** (libros, socios y préstamos), para comparar los mismos datos en tablas, en documentos y en tipos objeto-relacionales.
- **Prácticas guiadas de UT6:** un segundo caso, un **gimnasio**, para aplicar lo aprendido a datos nuevos.

## Tecnologías y requisitos

| Herramienta | Versión o nota |
|---|---|
| **JDK** | 21 |
| **Apache Maven** | Gestión de proyectos y dependencias (ver anexo) |
| **MySQL** | 8 (con 8.4 o posterior hay un ajuste de usuario, explicado en la UT4) |
| **Hibernate ORM** y **Jakarta Persistence** | 7.1 y 3.2 (los proyectos de herencia de la UT4 usan 6.4 y 3.1) |
| **MongoDB** | 8.0, con `mongosh`; MongoDB Compass es opcional |
| **PostgreSQL** | 14 o posterior; pgAdmin opcional; alternativa con Docker |
| **JUnit** | 5 |
| **JSON y XML en Java** | `org.json`, Gson, Jackson, DOM, SAX, JAXB y XPath |
| **Python** | Anexos de JSON (UT1) y de MongoDB (UT5) |

Las unidades UT4, UT5 y UT6 incluyen un apartado inicial (*Antes de empezar* o *Preparar el equipo*) con la instalación paso a paso en Linux y en Windows.

## Estructura del repositorio

```text
AD-2627/
├── mkdocs.yml            Configuración del sitio y menú de navegación (nav)
└── docs/
    ├── index.md          Portada del curso
    ├── ut1/              UT1 · ficheros y formatos de intercambio
    │   ├── 01-ficheros/ … 06-conversion/   un bloque por tema
    ├── ut2/              UT2 · JDBC
    ├── ut3/              UT3 · componentes de acceso a datos
    ├── ut4/              UT4 · ORM con Hibernate
    ├── ut5/              UT5 · MongoDB (con img/ propia)
    ├── ut6/              UT6 · PostgreSQL (con img/ propia)
    ├── anexo-maven/      Anexo de Apache Maven
    ├── descargas/        Proyectos ZIP, PDF de prácticas y teoría, scripts SQL y chuletas
    │   └── ut1/ … ut6/   organizadas por unidad y apartado
    └── images/           Imágenes y esquemas compartidos
```

La carpeta `site/`, que genera MkDocs al compilar, no se sube al repositorio (está en `.gitignore`).

## Puesta en marcha en local

Necesitas **Python 3** y **Git**. Desde PowerShell:

```powershell
git clone https://github.com/rlrprofe/AD-2627.git
cd AD-2627
pip install mkdocs-material
mkdocs serve
```

Abre <http://127.0.0.1:8000/AD-2627/>. La página se recarga sola cada vez que guardas un cambio.

Para generar solo el sitio estático, sin servidor:

```powershell
mkdocs build
```

## Cómo añadir o modificar contenido

1. Escribe o edita los archivos `.md` dentro de `docs/`.
2. Si creas una página nueva, **añádela a `nav` en `mkdocs.yml`**; si no, se publica pero no aparece en el menú.
3. Guarda los proyectos y PDF descargables en `docs/descargas/<unidad>/` y enlázalos desde la página donde se usan.
4. Guarda las imágenes en `docs/images/` o en la carpeta `img/` de la unidad.

El sitio tiene activadas estas extensiones de Markdown: bloques de aviso (`!!! info`, `!!! warning`…), secciones desplegables (`???`), pestañas (`=== "Título"`), tablas, iconos y emojis, y diagramas **Mermaid** dentro de bloques ` ```mermaid `.

## Publicación

El sitio se publica en **GitHub Pages** desde la rama `gh-pages`, que genera MkDocs. Después de subir los cambios a `main`, publica con:

```powershell
git add .
git commit -m "Descripción del cambio"
git push
mkdocs gh-deploy
```

Si GitHub rechaza el envío de `gh-pages` porque contiene cambios que no tienes en local, repite el último comando con `mkdocs gh-deploy --force`. Es seguro porque esa rama se regenera entera en cada despliegue.

La primera vez, comprueba en **Settings → Pages** que el origen es la rama `gh-pages`, carpeta `/ (root)`.

## Autoría

Material elaborado por **Ruth Lospitao Ruiz** para el curso 2026-2027.
