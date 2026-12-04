# Antes de empezar: el mapa de nombres

Al buscar sobre persistencia en Java aparecen muchos nombres: JDBC, ORM, JPA, Jakarta, Hibernate, HQL, Spring Data... No son competidores entre sí: **cada uno es una cosa de un tipo distinto**. Este apartado sirve para colocarlos. No hace falta memorizarlo: vuelve aquí cuando un nombre te despiste.

## 1. La pregunta clave: ¿qué tipo de cosa es?

| Tipo | Qué significa | Ejemplos |
|---|---|---|
| **Concepto** | Una idea o técnica. No se instala | Persistencia, ORM, DAO |
| **Especificación** | Un contrato: dice qué debe existir, no lo hace | JDBC, Jakarta Persistence |
| **Implementación** | Librería que cumple el contrato | Hibernate, MySQL Connector/J |
| **Framework por encima** | Usa lo anterior para que escribas menos | Spring Data JPA |

!!! tip "Analogía"
    El carné de conducir fija qué debe saber hacer cualquier coche con sus mandos (**especificación**). Cada fabricante construye su coche (**implementación**). El piloto automático va montado encima de un coche concreto (**framework**).

## 2. El mapa completo

```mermaid
flowchart TB
    APP["Tu aplicación Java"]
    SD["Spring Data JPA<br/>repositorios"]
    JPA["Jakarta Persistence<br/>especificación: EntityManager"]
    HIB["Hibernate ORM<br/>implementación y API propia: Session"]
    JDBC["JDBC<br/>API estándar de Java"]
    DRV["Driver<br/>MySQL Connector/J"]
    BD[("MySQL")]

    APP -->|"opción A"| SD --> JPA
    APP -->|"opción B"| JPA
    JPA -->|"la implementa"| HIB
    APP -->|"opción C: nativo"| HIB
    HIB --> JDBC
    APP -->|"opción D: SQL a mano"| JDBC
    JDBC --> DRV --> BD
```

Todos los caminos acaban en **JDBC**. Un ORM no lo sustituye: lo usa por ti.

??? question "Si uso Hibernate, ¿sigo necesitando el driver de MySQL?"
    Sí. Hibernate genera el SQL, pero quien habla con MySQL es el driver, a través de JDBC.

## 3. El estándar y sus tres nombres

En el mapa, la pieza central es la especificación. Es también la que más nombres ha tenido, así que empezamos por ella.

| Nombre que verás | Paquete en el código | Época |
|---|---|---|
| **JPA** (*Java Persistence API*) | `javax.persistence` | Desde 2006, hasta la versión 2.2 |
| **Jakarta Persistence** | `javax.persistence` | La 2.2, ya con el nuevo nombre |
| **Jakarta Persistence 3.x** | `jakarta.persistence` | La actual en Hibernate 6 y 7 |

Es **el mismo estándar**. Java EE pasó a la Fundación Eclipse, se rebautizó como Jakarta EE y en la versión 3.0 cambiaron los paquetes. En el habla diaria se sigue diciendo "JPA".

Otras implementaciones del estándar: **EclipseLink** y **OpenJPA**.

!!! warning "`javax` y `jakarta` no se mezclan"
    Con Hibernate 6 o 7, un `import javax.persistence.Entity` de un tutorial antiguo no sirve. (`javax.sql`, de JDBC, no ha cambiado de nombre.)

## 4. Hibernate: una herramienta, dos formas de usarla

Debajo de la especificación está quien hace el trabajo. Aquí nace buena parte de la confusión.

**Hibernate ORM** es a la vez:

- una **implementación** de Jakarta Persistence, y
- una librería con **API propia**, anterior al estándar. Es lo que llamamos **Hibernate nativo**.

| Para... | Hibernate nativo | Jakarta Persistence |
|---|---|---|
| Configurar | `hibernate.cfg.xml` | `persistence.xml` |
| Fabricar | `SessionFactory` | `EntityManagerFactory` |
| Trabajar | `Session` | `EntityManager` |
| Confirmar | `Transaction` | `EntityTransaction` |
| Importar | `org.hibernate...` | `jakarta.persistence...` |

!!! info "Por qué se confunden"
    En el Hibernate actual, `Session` **es también** un `EntityManager` (lo extiende). Por eso una `Session` admite `persist`, `find` o `merge`.

### El mapeo es otra decisión

Decir cómo una clase se corresponde con una tabla se puede hacer de dos maneras:

| Forma | Dónde se escribe |
|---|---|
| **Anotaciones** (`@Entity`, `@Id`, `@Column`) | En la propia clase Java |
| **XML** (`*.hbm.xml` de Hibernate, `orm.xml` del estándar) | En ficheros aparte |

"Nativo" **no significa** "con XML": una `Session` puede trabajar con clases anotadas. Las anotaciones de `jakarta.persistence` son del estándar; las de `org.hibernate.annotations`, solo de Hibernate.

??? question "Veo `@Entity` de `jakarta.persistence` y `session.persist(c)`. ¿Qué es?"
    Hibernate nativo (se usa `Session`) con mapeo mediante anotaciones estándar.

## 5. Los lenguajes de consulta

Con cualquiera de los dos caminos, tarde o temprano querrás preguntar por datos. También aquí hay varios nombres.

| Nombre | Se escribe sobre... | De quién es |
|---|---|---|
| **SQL** | Tablas y columnas | Base de datos |
| **JPQL** | Entidades y atributos | Jakarta Persistence |
| **HQL** | Entidades y atributos | Hibernate. Incluye JPQL y añade más |
| **Criteria API** | Objetos Java, sin cadenas de texto | Jakarta Persistence (Hibernate la amplía) |

## 6. Lo que se construye encima

Hasta ahora hemos hablado de lo imprescindible. En proyectos reales suele aparecer una capa más.

| Nombre | Qué es |
|---|---|
| **Spring Framework / Spring Boot** | Framework de aplicaciones. No es un ORM |
| **Spring Data JPA** | Genera repositorios sobre JPA. En Spring Boot usa Hibernate por defecto |
| **Jakarta Data** | Especificación estándar para repositorios |
| **Panache** | Capa de Quarkus que simplifica el uso de Hibernate |

??? question "¿Spring Data JPA sustituye a Hibernate?"
    No. Va encima: tú declaras repositorios y por debajo sigue trabajando una implementación de JPA.

## 7. Parientes y falsos amigos

Quedan nombres que suenan relacionados y conviene no confundir con lo anterior.

| Nombre | Qué es en realidad |
|---|---|
| **Hibernate Validator** | Valida datos (`@NotNull`, `@Size`). No es el ORM |
| **Hibernate Search / Envers** | Búsqueda de texto / historial de cambios |
| **MyBatis** | Tú escribes el SQL y él convierte los resultados en objetos |
| **jOOQ** | Construye SQL con código Java |
| **HikariCP** | *Pool* de conexiones: las reutiliza |
| **H2** | Una base de datos ligera, útil para pruebas |
| **Entity Framework, SQLAlchemy** | ORM de otros lenguajes (.NET, Python) |

## 8. Descifra un proyecto o un tutorial

Con todos los nombres colocados, ya puedes diagnosticar cualquier código que encuentres. Mira primero qué objeto usa.

```mermaid
flowchart TB
    Q{"¿Qué objeto usa<br/>para trabajar?"}
    Q -->|"JpaRepository"| A["Spring Data JPA"]
    Q -->|"EntityManager"| B["Jakarta Persistence"]
    Q -->|"Session"| C["Hibernate nativo"]
    Q -->|"PreparedStatement"| D["JDBC"]
```

Señales de que es **antiguo**:

| Si ves... | Hoy |
|---|---|
| `javax.persistence` | `jakarta.persistence` |
| `session.save()`, `update()`, `delete()` | `persist()`, `merge()`, `remove()` (en Hibernate 7 ya no existen) |
| `session.get()` | `find()` |
| `<artifactId>mysql-connector-java</artifactId>` | `mysql-connector-j` |
| `groupId` `org.hibernate` para `hibernate-core` | `org.hibernate.orm` |

## 9. Qué usamos en esta unidad

| Pieza | Elección |
|---|---|
| Especificación | Jakarta Persistence 3.2 |
| Implementación | Hibernate ORM 7.1 |
| Base de datos y driver | MySQL con Connector/J |
| Primer contacto | Hibernate nativo, para ver el mecanismo |
| Camino principal | `EntityManager`, anotaciones y JPQL |

Los proyectos de herencia usan versiones anteriores (Hibernate 6.4 y Jakarta Persistence 3.1). A fecha de diciembre de 2026 hay versiones de Hibernate más nuevas que la 7.1: no cambies la de un proyecto sin probarlo.

## 10. Comprueba el mapa

??? question "1. Clasifica: Hibernate, Jakarta Persistence, ORM, Spring Data JPA."
    Implementación, especificación, concepto y framework por encima.

??? question "2. ¿Se puede usar Jakarta Persistence sin ninguna implementación?"
    No. Define las reglas, pero no ejecuta nada.

??? question "3. Un compañero dice: «No uso Hibernate, uso JPA». ¿Qué le preguntarías?"
    Qué implementación tiene el proyecto. Puede que sea Hibernate trabajando por debajo.

??? question "4. ¿JPQL consulta tablas?"
    No: consulta entidades y atributos. Hibernate lo traduce a SQL.
