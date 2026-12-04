# Práctica guiada: biblioteca con Hibernate nativo

!!! abstract "Qué vas a conseguir"
    Crear desde cero un proyecto que guarda, busca, modifica y borra libros en MySQL con `SessionFactory`, `Session` y mapeo XML, y que relaciona cada libro con su autor.

**Antes de empezar:** repasa [Hibernate nativo](02-mapeo.md). Necesitas JDK 21, Maven (o el IDE con Maven), MySQL en marcha y un usuario administrador.

| Bloque | Pasos | Tiempo orientativo |
|---|---|---|
| Preparación | 1 a 6 | 40 min |
| CRUD y transacciones | 7 a 11 | 40 min |
| Relación con autores | 12 y 13 | 30 min |
| Retos | 14 | El tiempo restante |

## Recursos

- [Práctica completa (ZIP)](../descargas/ut4/practicas/practica-02-nativo.zip): enunciado en PDF, `pom.xml`, carpetas vacías y scripts SQL.
- Scripts sueltos: [01](../descargas/ut4/02-mapeo/practica-nativo/01_crear_bd.sql) crear base de datos · [02](../descargas/ut4/02-mapeo/practica-nativo/02_tablas.sql) tabla · [03](../descargas/ut4/02-mapeo/practica-nativo/03_datos.sql) datos · [04](../descargas/ut4/02-mapeo/practica-nativo/04_autores.sql) autores · [05](../descargas/ut4/02-mapeo/practica-nativo/05_comprobaciones.sql) comprobaciones · [06](../descargas/ut4/02-mapeo/practica-nativo/06_reiniciar.sql) reiniciar

Estructura final:

```text
biblioteca-nativo/
├── pom.xml
├── sql/
└── src/main/
    ├── java/biblioteca/
    │   ├── Main.java
    │   ├── dao/LibroDao.java
    │   ├── model/Libro.java, Autor.java
    │   └── util/HibernateUtil.java
    └── resources/
        ├── hibernate.cfg.xml
        └── mappings/Libro.hbm.xml, Autor.hbm.xml
```

## Paso 1. Crear la base de datos

Hibernate guarda en una base de datos que ya debe existir, así que empezamos por ella.

En **MySQL Workbench** abre el script y ejecútalo completo. En consola, entra con `mysql -u root -p` y usa `SOURCE ruta/sql/01_crear_bd.sql;`.

Cambia antes `CAMBIAR_PASSWORD` por tu contraseña de prácticas.

[Descargar `01_crear_bd.sql`](../descargas/ut4/02-mapeo/practica-nativo/01_crear_bd.sql)

??? note "Ver 01_crear_bd.sql"
    ```sql
    -- Ejecutar con un usuario administrador (root)
    CREATE DATABASE IF NOT EXISTS biblioteca_orm
      CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    
    -- Cambia CAMBIAR_PASSWORD por tu contraseña de prácticas
    CREATE USER IF NOT EXISTS 'biblio_user'@'localhost'
      IDENTIFIED BY 'CAMBIAR_PASSWORD';
    
    GRANT ALL PRIVILEGES ON biblioteca_orm.* TO 'biblio_user'@'localhost';
    ```

## Paso 2. Crear la tabla y los datos

Con la base creada, le damos estructura y algunos datos para tener algo que leer.

Ejecuta, en este orden, `02_tablas.sql` y `03_datos.sql`.

[Descargar `02_tablas.sql`](../descargas/ut4/02-mapeo/practica-nativo/02_tablas.sql)

??? note "Ver 02_tablas.sql"
    ```sql
    SET NAMES utf8mb4;
    USE biblioteca_orm;
    
    CREATE TABLE IF NOT EXISTS libros (
      id     BIGINT AUTO_INCREMENT PRIMARY KEY,
      titulo VARCHAR(150) NOT NULL,
      isbn   VARCHAR(20)  NOT NULL UNIQUE,
      anio   INT          NOT NULL
    );
    ```

[Descargar `03_datos.sql`](../descargas/ut4/02-mapeo/practica-nativo/03_datos.sql)

??? note "Ver 03_datos.sql"
    ```sql
    SET NAMES utf8mb4;
    USE biblioteca_orm;
    
    INSERT INTO libros (titulo, isbn, anio) VALUES
      ('Don Quijote de la Mancha', 'ISBN-001', 1605),
      ('La Regenta',               'ISBN-002', 1884),
      ('Fortunata y Jacinta',      'ISBN-003', 1887);
    ```

!!! success "Punto de control"
    `SELECT * FROM biblioteca_orm.libros;` devuelve **3 libros**.

## Paso 3. Abrir el proyecto

!!! example "Descarga para esta práctica"
    - [Práctica completa (ZIP)](../descargas/ut4/practicas/practica-02-nativo.zip): enunciado, proyecto de partida y scripts SQL.

La base está lista. Pasamos a Java.

Descomprime el proyecto de partida y ábrelo como proyecto Maven. Revisa las dependencias:

??? note "pom.xml (ya incluido)"
    ```xml
    <?xml version="1.0" encoding="UTF-8"?>
    <project xmlns="http://maven.apache.org/POM/4.0.0"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
      <modelVersion>4.0.0</modelVersion>
    
      <groupId>es.dam</groupId>
      <artifactId>biblioteca-nativo</artifactId>
      <version>1.0</version>
    
      <properties>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <maven.compiler.release>21</maven.compiler.release>
      </properties>
    
      <dependencies>
        <dependency>
          <groupId>org.hibernate.orm</groupId>
          <artifactId>hibernate-core</artifactId>
          <version>7.1.11.Final</version>
        </dependency>
        <dependency>
          <groupId>com.mysql</groupId>
          <artifactId>mysql-connector-j</artifactId>
          <version>8.4.0</version>
        </dependency>
      </dependencies>
    
      <build>
        <plugins>
          <plugin>
            <groupId>org.codehaus.mojo</groupId>
            <artifactId>exec-maven-plugin</artifactId>
            <version>3.4.1</version>
            <configuration>
              <mainClass>biblioteca.Main</mainClass>
            </configuration>
          </plugin>
        </plugins>
      </build>
    </project>
    ```

??? question "¿Para qué sirve cada dependencia?"
    `hibernate-core` hace el mapeo y genera el SQL. `mysql-connector-j` es el driver que habla con MySQL.

## Paso 4. La clase y su mapeo

Hibernate necesita saber qué objeto corresponde a la tabla `libros`: la clase describe los datos y el XML, dónde se guardan.

`src/main/java/biblioteca/model/Libro.java`

```java
package biblioteca.model;

public class Libro {
    private Long id;
    private String titulo;
    private String isbn;
    private Integer anio;

    public Libro() {
        // Hibernate necesita un constructor sin argumentos
    }

    public Libro(String titulo, String isbn, Integer anio) {
        this.titulo = titulo;
        this.isbn = isbn;
        this.anio = anio;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }

    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }

    public Integer getAnio() { return anio; }
    public void setAnio(Integer anio) { this.anio = anio; }

    @Override
    public String toString() {
        return id + " - " + titulo + " (" + anio + ") " + isbn;
    }
}
```

`src/main/resources/mappings/Libro.hbm.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<hibernate-mapping>
    <class name="biblioteca.model.Libro" table="libros">
        <id name="id" column="id">
            <generator class="identity"/>
        </id>
        <property name="titulo" column="titulo" not-null="true" length="150"/>
        <property name="isbn" column="isbn" not-null="true" length="20" unique="true"/>
        <property name="anio" column="anio" not-null="true"/>
    </class>
</hibernate-mapping>
```

??? question "¿Qué parte del XML indica la tabla y cuál la clave primaria?"
    `table="libros"` en `<class>` y el elemento `<id>`. `identity` significa que el número lo genera MySQL (`AUTO_INCREMENT`).

## Paso 5. Configurar Hibernate

Falta decirle a Hibernate dónde está la base de datos y qué mapeos debe leer.

`src/main/resources/hibernate.cfg.xml` (pon tu contraseña)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<hibernate-configuration>
  <session-factory>
    <property name="hibernate.connection.url">jdbc:mysql://localhost:3306/biblioteca_orm?useSSL=false&amp;allowPublicKeyRetrieval=true&amp;serverTimezone=Europe/Madrid</property>
    <property name="hibernate.connection.username">biblio_user</property>
    <property name="hibernate.connection.password">CAMBIAR_PASSWORD</property>

    <property name="hibernate.hbm2ddl.auto">validate</property>
    <property name="hibernate.show_sql">true</property>
    <property name="hibernate.format_sql">true</property>

    <mapping resource="mappings/Libro.hbm.xml"/>
  </session-factory>
</hibernate-configuration>
```

Con `validate`, Hibernate **comprueba** que el mapeo coincide con las tablas, pero no las crea ni las cambia. Los parámetros de la URL son para el entorno local de prácticas.

## Paso 6. Probar la conexión

Antes de seguir, comprobamos que todo lo anterior encaja. Es mucho más fácil corregir errores ahora.

`src/main/java/biblioteca/util/HibernateUtil.java`

```java
package biblioteca.util;

import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

public class HibernateUtil {

    private static final SessionFactory SESSION_FACTORY =
            new Configuration().configure("hibernate.cfg.xml").buildSessionFactory();

    public static SessionFactory getSessionFactory() {
        return SESSION_FACTORY;
    }

    public static void close() {
        SESSION_FACTORY.close();
    }
}
```

`src/main/java/biblioteca/Main.java`

```java
package biblioteca;

import biblioteca.util.HibernateUtil;
import org.hibernate.Session;

public class Main {
    public static void main(String[] args) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            System.out.println("Conexión correcta");
        }
        HibernateUtil.close();
    }
}
```

Ejecuta `Main` desde el IDE o con:

```bash
mvn clean compile exec:java
```

!!! success "Punto de control"
    Aparece `Conexión correcta`. Los avisos de que `hbm.xml` está obsoleto son esperables: aquí lo usamos para ver el mapeo por separado.

| Si aparece... | Revisa |
|---|---|
| `Access denied for user` | Usuario y contraseña del paso 1 y del paso 5 |
| `Unknown database` | Que ejecutaste el script 01 |
| `Schema validation: missing table` o `missing column` | Scripts SQL y nombres del mapeo |
| `Could not locate ... hibernate.cfg.xml` o un mapeo | Que los ficheros están en `src/main/resources` |
| `Communications link failure` | Que MySQL está arrancado |

## Paso 7. Guardar un libro

La conexión funciona. Primera operación real: crear.

`src/main/java/biblioteca/dao/LibroDao.java`

```java
package biblioteca.dao;

import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

public class LibroDao {

    public void guardar(Libro libro) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Transaction tx = session.beginTransaction();
            try {
                session.persist(libro);
                tx.commit();
            } catch (RuntimeException e) {
                tx.rollback();
                throw e;
            }
        }
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        Libro libro = new Libro("Niebla", "ISBN-004", 1914);
        System.out.println("Antes de guardar, id = " + libro.getId());
        dao.guardar(libro);
        System.out.println("Después de guardar, id = " + libro.getId());

        HibernateUtil.close();
    }
}
```

!!! success "Punto de control"
    El `id` es `null` antes de guardar y tiene valor después. En consola ves un `insert`. Compruébalo también con `SELECT`.

??? question "Ejecuta el programa otra vez. ¿Qué ocurre y por qué?"
    Falla: la columna `isbn` es `UNIQUE` y `ISBN-004` ya existe.

## Paso 8. Buscar y listar

Ya hay datos que guardamos desde Java; ahora los recuperamos.

Añade a `LibroDao` estos métodos y el `import java.util.List;`:

```java
public Libro buscarPorId(Long id) {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        return session.find(Libro.class, id);
    }
}

public List<Libro> listar() {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        return session.createQuery("from Libro l order by l.id", Libro.class)
                      .getResultList();
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        System.out.println("Libro 1: " + dao.buscarPorId(1L));
        System.out.println("Libro 999: " + dao.buscarPorId(999L));
        dao.listar().forEach(System.out::println);

        HibernateUtil.close();
    }
}
```

??? question "¿Qué devuelve `find` con un id que no existe? ¿`from Libro` es SQL?"
    Devuelve `null`. No es SQL, es HQL: `Libro` es el nombre de la **clase**, no de la tabla.

## Paso 9. Modificar

Para cambiar un libro, primero se lee y después se modifica el objeto.

Añade a `LibroDao`:

```java
public void cambiarAnio(Long id, int nuevoAnio) {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        Transaction tx = session.beginTransaction();
        try {
            Libro libro = session.find(Libro.class, id);
            if (libro != null) {
                libro.setAnio(nuevoAnio); // no hace falta llamar a ningún "update"
            }
            tx.commit();
        } catch (RuntimeException e) {
            tx.rollback();
            throw e;
        }
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        System.out.println("Antes:   " + dao.buscarPorId(2L));
        dao.cambiarAnio(2L, 1885);
        System.out.println("Después: " + dao.buscarPorId(2L));

        HibernateUtil.close();
    }
}
```

??? question "No hay ningún `update` en el código. ¿Por qué se modifica la fila?"
    El objeto devuelto por `find` está gestionado por la sesión. Al hacer `commit`, Hibernate detecta el cambio (*dirty checking*) y genera el `update`.

## Paso 10. Borrar

Completamos el ciclo con la última operación.

Añade a `LibroDao`:

```java
public void borrar(Long id) {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        Transaction tx = session.beginTransaction();
        try {
            Libro libro = session.find(Libro.class, id);
            if (libro != null) {
                session.remove(libro);
            }
            tx.commit();
        } catch (RuntimeException e) {
            tx.rollback();
            throw e;
        }
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        Libro temporal = new Libro("Libro de prueba", "ISBN-999", 2026);
        dao.guardar(temporal);
        dao.borrar(temporal.getId());
        System.out.println("Tras borrar: " + dao.buscarPorId(temporal.getId()));

        HibernateUtil.close();
    }
}
```

!!! success "Punto de control"
    La última línea muestra `Tras borrar: null`.

## Paso 11. Todo o nada

Hasta ahora todo ha ido bien. Veamos qué protege la transacción cuando algo falla.

Añade a `LibroDao`:

```java
public void guardarDos(Libro primero, Libro segundo) {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        Transaction tx = session.beginTransaction();
        try {
            session.persist(primero);
            session.persist(segundo);
            tx.commit();
        } catch (RuntimeException e) {
            tx.rollback();
            throw e;
        }
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        try {
            dao.guardarDos(
                new Libro("Marianela", "ISBN-005", 1878),
                new Libro("Repetido",  "ISBN-001", 2000)); // ISBN que ya existe
        } catch (RuntimeException e) {
            System.out.println("Error: " + e.getClass().getSimpleName());
        }
        dao.listar().forEach(System.out::println);

        HibernateUtil.close();
    }
}
```

Antes de ejecutar, responde: **¿quedará guardado «Marianela»?**

??? success "Respuesta"
    No. El segundo libro repite un ISBN, se lanza una excepción y el `rollback` deshace toda la transacción, también el primer `insert`. Puede quedar un hueco en la numeración de los `id`: es normal.

## Paso 12. Añadir autores

El CRUD está completo para una tabla. En una biblioteca real, cada libro tiene autor.

**1. Base de datos.** Ejecuta una sola vez:

[Descargar `04_autores.sql`](../descargas/ut4/02-mapeo/practica-nativo/04_autores.sql)

??? note "Ver 04_autores.sql"
    ```sql
    -- Ejecutar al empezar el paso 12 (una sola vez)
    SET NAMES utf8mb4;
    USE biblioteca_orm;
    
    CREATE TABLE autores (
      id     BIGINT AUTO_INCREMENT PRIMARY KEY,
      nombre VARCHAR(100) NOT NULL
    );
    
    INSERT INTO autores (id, nombre) VALUES
      (1, 'Miguel de Cervantes'),
      (2, 'Leopoldo Alas'),
      (3, 'Benito Pérez Galdós'),
      (4, 'Miguel de Unamuno');
    
    ALTER TABLE libros
      ADD COLUMN autor_id BIGINT NULL,
      ADD CONSTRAINT fk_libro_autor FOREIGN KEY (autor_id) REFERENCES autores(id);
    
    UPDATE libros SET autor_id = 1 WHERE isbn = 'ISBN-001';
    UPDATE libros SET autor_id = 2 WHERE isbn = 'ISBN-002';
    UPDATE libros SET autor_id = 3 WHERE isbn = 'ISBN-003';
    UPDATE libros SET autor_id = 4 WHERE isbn = 'ISBN-004';
    ```

**2. Clase** `model/Autor.java`:

```java
package biblioteca.model;

public class Autor {
    private Long id;
    private String nombre;

    public Autor() {
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    @Override
    public String toString() {
        return id + " - " + nombre;
    }
}
```

**3. En `Libro.java`**, añade el atributo y sus métodos:

```java
private Autor autor;

public Autor getAutor() { return autor; }
public void setAutor(Autor autor) { this.autor = autor; }
```

**4. Mapeo** `mappings/Autor.hbm.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<hibernate-mapping>
    <class name="biblioteca.model.Autor" table="autores">
        <id name="id" column="id">
            <generator class="identity"/>
        </id>
        <property name="nombre" column="nombre" not-null="true" length="100"/>
    </class>
</hibernate-mapping>
```

**5. En `Libro.hbm.xml`**, antes de `</class>`:

```xml
<many-to-one name="autor" class="biblioteca.model.Autor" column="autor_id"/>
```

**6. En `hibernate.cfg.xml`**, registra el nuevo mapeo:

```xml
<mapping resource="mappings/Autor.hbm.xml"/>
```

??? question "¿Por qué es `many-to-one`?"
    Muchos libros pueden tener el mismo autor y, en este modelo, cada libro tiene como máximo uno.

## Paso 13. Carga diferida

Con la relación creada, aparece el comportamiento que más sorprende al principio.

### 13.1. Provoca el error

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        for (Libro l : dao.listar()) {                 // la sesión ya está cerrada
            if (l.getAutor() != null) {
                System.out.println(l.getTitulo() + " - " + l.getAutor().getNombre());
            }
        }

        HibernateUtil.close();
    }
}
```

Obtendrás `LazyInitializationException`: el autor no se había cargado y la sesión ya está cerrada.

### 13.2. Corrígelo

Añade a `LibroDao`:

```java
public List<Libro> listarConAutor() {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        return session.createQuery(
                "select l from Libro l left join fetch l.autor order by l.id", Libro.class)
                .getResultList();
    }
}
```

En `Main`:

```java
package biblioteca;

import biblioteca.dao.LibroDao;
import biblioteca.model.Libro;
import biblioteca.util.HibernateUtil;

public class Main {
    public static void main(String[] args) {
        LibroDao dao = new LibroDao();

        for (Libro l : dao.listarConAutor()) {
            String autor = l.getAutor() == null ? "(sin autor)" : l.getAutor().getNombre();
            System.out.println(l.getTitulo() + " - " + autor);
        }

        HibernateUtil.close();
    }
}
```

!!! success "Punto de control"
    Cada libro aparece con su autor. Observa que se ejecuta **una sola consulta** con `join`.

## Paso 14. Retos

Ahora te toca sin instrucciones paso a paso.

Comprueba cada resultado con `05_comprobaciones.sql`.

[Descargar `05_comprobaciones.sql`](../descargas/ut4/02-mapeo/practica-nativo/05_comprobaciones.sql)

??? note "Ver 05_comprobaciones.sql"
    ```sql
    USE biblioteca_orm;
    
    SHOW TABLES;
    DESCRIBE libros;
    SELECT * FROM libros ORDER BY id;
    
    -- A partir del paso 12
    SELECT * FROM autores ORDER BY id;
    SELECT l.id, l.titulo, a.nombre AS autor
    FROM libros l LEFT JOIN autores a ON a.id = l.autor_id
    ORDER BY l.id;
    ```

1. Buscar libros por una parte del título, sin distinguir mayúsculas.
2. Listar los libros anteriores a un año dado, del más antiguo al más reciente.
3. Contar cuántos libros hay.
4. Guardar un libro nuevo con un autor existente.

??? success "Pistas para el reto 1"
    ```java
    session.createQuery("from Libro l where lower(l.titulo) like lower(:texto)", Libro.class)
           .setParameter("texto", "%" + texto + "%")
           .getResultList();
    ```

??? success "Pistas para el reto 2"
    ```java
    session.createQuery("from Libro l where l.anio < :anio order by l.anio", Libro.class)
           .setParameter("anio", anio)
           .getResultList();
    ```

??? success "Pistas para el reto 3"
    ```java
    Long total = session.createQuery("select count(l) from Libro l", Long.class)
                        .getSingleResult();
    ```

??? success "Pistas para el reto 4"
    Obtén el autor con `session.find(Autor.class, 1L)`, asígnalo con `setAutor` y guarda el libro con `persist` dentro de una transacción.

## Volver a empezar

[Descargar `06_reiniciar.sql`](../descargas/ut4/02-mapeo/practica-nativo/06_reiniciar.sql)

??? note "Ver 06_reiniciar.sql"
    ```sql
    -- Borra las tablas y sus datos. Después ejecuta 02 y 03 (y 04 si estabas en el paso 12 o posterior)
    USE biblioteca_orm;
    DROP TABLE IF EXISTS libros;
    DROP TABLE IF EXISTS autores;
    ```

Después ejecuta `02` y `03`, y también `04` si tu código ya incluye autores.
