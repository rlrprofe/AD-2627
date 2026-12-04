# 4.2. Mapeo con Jakarta Persistence

!!! abstract "Al terminar este apartado sabrás"
    - Distinguir la especificación (Jakarta Persistence) de su implementación (Hibernate).
    - Configurar `persistence.xml`.
    - Mapear entidades con anotaciones.

    Criterios de evaluación: **RA3 a), b), c)**.

**Descargas:** [proyecto `demo-jackarta-hibernate`](../descargas/ut4/02-mapeo/demo-jackarta-hibernate-Java21.zip)

## De dónde venimos

Ya sabes guardar objetos con Hibernate usando `Session` y ficheros XML. El inconveniente es que ese código **solo sirve para Hibernate**. En este apartado resolverás el mismo problema con las reglas del **estándar**, que es como trabajan la mayoría de proyectos actuales. El recorrido es paralelo al anterior: vocabulario, dependencias, configuración, entidad y arranque.

## 1. Vocabulario

Antes de escribir código conviene separar tres nombres que se usan casi como sinónimos y no lo son.

- **Jakarta Persistence**: la especificación estándar. Paquete `jakarta.persistence.*`.
- **JPA**: su nombre histórico (*Java Persistence API*). Se sigue usando a diario.
- **Hibernate**: la implementación que hace el trabajo. Aquí actúa como **proveedor**.

```mermaid
flowchart TB
    APP["Tu código"] --> API["Jakarta Persistence<br/>EntityManager, @Entity"]
    API --> HIB["Hibernate (proveedor)"]
    HIB --> JDBC["JDBC"] --> BD[("MySQL")]
```

## 2. Equivalencias con lo que ya sabes

La buena noticia es que no se empieza de cero: cada pieza del apartado anterior tiene su pareja en el estándar. Cambian los nombres y el lugar donde se escribe el mapeo, pero la idea es la misma.

| Hibernate nativo | Jakarta Persistence |
|---|---|
| `hibernate.cfg.xml` | `META-INF/persistence.xml` |
| `SessionFactory` | `EntityManagerFactory` |
| `Session` | `EntityManager` |
| `Transaction` | `EntityTransaction` |
| `*.hbm.xml` | Anotaciones en las clases |

Reglas de uso: el `EntityManagerFactory` se crea **una vez**; cada `EntityManager` se usa para una operación y se **cierra**; toda escritura va dentro de una transacción.

## 3. Dependencias

Empezamos, como antes, por las librerías. Se añade la API del estándar (las interfaces y anotaciones que usará tu código) junto a Hibernate, que las implementa, y el driver de MySQL.

```xml
<dependency>
    <groupId>org.hibernate.orm</groupId>
    <artifactId>hibernate-core</artifactId>
    <version>7.1.11.Final</version>
</dependency>
<dependency>
    <groupId>jakarta.persistence</groupId>
    <artifactId>jakarta.persistence-api</artifactId>
    <version>3.2.0</version>
</dependency>
<dependency>
    <groupId>com.mysql</groupId>
    <artifactId>mysql-connector-j</artifactId>
    <version>8.4.0</version>
</dependency>
```

## 4. `persistence.xml`

Este fichero ocupa el lugar de `hibernate.cfg.xml`: dice a qué base de datos conectarse y qué clases se gestionan. Agrupa todo en una **unidad de persistencia** con nombre, que después usaremos desde Java.

Su ubicación es obligatoria: `src/main/resources/META-INF/persistence.xml`.

```xml
<persistence xmlns="https://jakarta.ee/xml/ns/persistence" version="3.0">
  <persistence-unit name="tiendaPU" transaction-type="RESOURCE_LOCAL">
    <provider>org.hibernate.jpa.HibernatePersistenceProvider</provider>

    <class>com.example.model.Cliente</class>
    <class>com.example.model.Producto</class>
    <class>com.example.model.Pedido</class>

    <properties>
      <property name="jakarta.persistence.jdbc.driver" value="com.mysql.cj.jdbc.Driver"/>
      <property name="jakarta.persistence.jdbc.url"
                value="jdbc:mysql://localhost:3306/tienda_orm_jackarta?useSSL=false&amp;allowPublicKeyRetrieval=true&amp;serverTimezone=Europe/Madrid"/>
      <property name="jakarta.persistence.jdbc.user" value="tienda_user"/>
      <property name="jakarta.persistence.jdbc.password" value="CAMBIAR_PASSWORD"/>
      <property name="hibernate.hbm2ddl.auto" value="update"/>
      <property name="hibernate.show_sql" value="true"/>
      <property name="hibernate.format_sql" value="true"/>
    </properties>
  </persistence-unit>
</persistence>
```

| Elemento | Para qué sirve |
|---|---|
| `persistence-unit name` | Nombre que se usa en Java para crear la fábrica |
| `RESOURCE_LOCAL` | Las transacciones las controla tu código |
| `provider` | Qué implementación se usa |
| `class` | Entidades registradas |

## 5. Una entidad con anotaciones

En el fichero anterior registramos la clase `Cliente`. Ahora hay que explicar cómo se guarda, y esta vez no habrá un XML aparte: las instrucciones se escriben **sobre la propia clase**.

Una **entidad** es una clase que se persiste: 1 clase ↔ 1 tabla, 1 objeto ↔ 1 fila. Necesita `@Entity`, un `@Id` y un constructor sin argumentos (`public` o `protected`).

```java
@Entity
@Table(name = "clientes",
       uniqueConstraints = @UniqueConstraint(name = "UK_clientes_email", columnNames = "email"))
public class Cliente {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(nullable = false, length = 100)
    private String nombre;

    @Column(nullable = false, length = 120)
    private String email;

    public Cliente() { }

    public Cliente(String nombre, String email) {
        this.nombre = nombre;
        this.email = email;
    }
    // getters y setters
}
```

| Anotación | Significado | Si no se pone |
|---|---|---|
| `@Entity` | Clase persistente | La clase no se mapea |
| `@Table(name=...)` | Nombre de la tabla | Se deriva del nombre de la entidad |
| `@Id` | Clave primaria | Error: es obligatoria |
| `@GeneratedValue` | El valor se genera solo | Debes asignarlo tú |
| `@Column` | Nombre, `nullable`, `length`, `unique` | Valores por defecto |
| `@Transient` | Atributo que **no** se guarda | Se guarda |

??? question "¿Qué cambiarías si la columna se llamase `descripcion` y el atributo `nombre`?"
    Añadir `@Column(name = "descripcion")` al atributo. No hace falta renombrarlo.

## 6. Relaciones (adelanto)

Las anotaciones también describen cómo se conectan las entidades. Compara este ejemplo con el XML de `Pedido` del apartado anterior: dice exactamente lo mismo.

```java
@Entity
@Table(name = "pedidos")
public class Pedido {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(nullable = false)
    private Date fecha;

    @Column(nullable = false)
    private double total;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "cliente_id", nullable = false)
    private Cliente cliente;

    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(name = "pedidos_productos",
        joinColumns = @JoinColumn(name = "pedido_id"),
        inverseJoinColumns = @JoinColumn(name = "producto_id"))
    private Set<Producto> productos = new HashSet<>();
}
```

!!! note "Fechas"
    El proyecto usa `java.util.Date` con `@Temporal`, que está obsoleto desde Jakarta Persistence 3.2. En código nuevo usa `LocalDate` o `LocalDateTime`, sin anotación.

Se explican en [4.4](04-relaciones.md).

## 7. Arranque y patrón de trabajo

Con la unidad configurada y las entidades anotadas, falta ponerlo en marcha. Primero se crea la fábrica, una sola vez, con el nombre de la unidad (`tiendaPU`). Después, cada operación abre su `EntityManager`, trabaja dentro de una transacción y lo cierra. El bloque `finally` asegura el cierre aunque algo falle.

```java
public class JPAUtil {
    private static EntityManagerFactory emf;

    public static EntityManagerFactory getEntityManagerFactory() {
        if (emf == null) emf = Persistence.createEntityManagerFactory("tiendaPU");
        return emf;
    }

    public static void close() {
        if (emf != null) emf.close();
    }
}
```

```java
EntityManager em = JPAUtil.getEntityManagerFactory().createEntityManager();
EntityTransaction tx = em.getTransaction();
try {
    tx.begin();
    em.persist(new Cliente("Ana", "ana@demo.es"));
    tx.commit();
} catch (RuntimeException e) {
    if (tx.isActive()) tx.rollback();
    throw e;
} finally {
    em.close();
}
```

## 8. XML o anotaciones

Has visto ya las dos formas de mapear. Antes de practicar, conviene resumir cuándo te encontrarás cada una.

| | `hbm.xml` | Anotaciones |
|---|---|---|
| Dónde está el mapeo | Fichero aparte | En la propia clase |
| La clase Java | Limpia | Lleva metadatos |
| Estándar | No (propio de Hibernate) | Sí |
| Uso actual | Proyectos heredados | El habitual |

!!! tip "Dos decisiones independientes"
    La **API** (`Session` o `EntityManager`) y la **forma de mapear** (XML o anotaciones) son cosas distintas. Hibernate nativo también admite anotaciones.

## 9. Laboratorio: `demo-jackarta-hibernate`

Es la misma tienda del laboratorio nativo, así que puedes comparar fichero a fichero.

!!! example "Descarga para este apartado"
    - [`demo-jackarta-hibernate` (ZIP)](../descargas/ut4/02-mapeo/demo-jackarta-hibernate-Java21.zip) — proyecto completo, con `script_bd.sql` en `src/main/resources`

1. Descarga el ZIP y ábrelo como proyecto Maven (Java 21).
2. Ejecuta `src/main/resources/script_bd.sql` cambiando `CAMBIAR_PASSWORD`. Con MySQL 8.4 o posterior, comenta el `ALTER USER ... mysql_native_password`.
3. Pon la contraseña en `persistence.xml`.
4. Ejecuta `com.example.App`.
5. Compara con el proyecto nativo: ¿qué clases cambian y cuáles son iguales?

## 10. Comprueba lo aprendido

??? question "1. ¿Se puede usar Jakarta Persistence sin ningún proveedor?"
    No. Es una especificación: define interfaces y anotaciones, pero necesita una implementación.

??? question "2. ¿Qué tres cosas mínimas necesita una entidad?"
    `@Entity`, un `@Id` y un constructor sin argumentos.

??? example "Reto: encuentra los errores"
    ```java
    @Table(name = "productos")
    public final class Producto {
        private Integer id;
        @Column(name = "nombre")
        private String nombre;
        @Column(name = "nombre")
        private double precio;
        public Producto(String nombre, double precio) { }
    }
    ```

    ??? success "Solución"
        Falta `@Entity`; falta `@Id`; la clase no debe ser `final`; la columna `nombre` está repetida; falta el constructor sin argumentos.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: biblioteca con Jakarta Persistence (ZIP)](../descargas/ut4/practicas/practica-02-jakarta.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
