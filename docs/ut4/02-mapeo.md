# 4.2. Mapeo con Hibernate nativo

!!! abstract "Al terminar este apartado sabrás"
    - Explicar qué es el mapeo objeto-relacional.
    - Identificar `Configuration`, `SessionFactory`, `Session` y `Transaction`.
    - Configurar Hibernate con `hibernate.cfg.xml` y mapear clases con ficheros `*.hbm.xml`.

    Criterios de evaluación: **RA3 a), b), c)**.

**Descargas:** [proyecto `demo-hibernate-nativo`](../descargas/ut4/02-mapeo/demo-hibernate-nativo-Java21.zip)

!!! info "¿Dónde estamos?"
    En esta página se usa la **API propia de Hibernate** (`Session`) y el mapeo en **XML**. En la [página siguiente](02-jakarta.md) harás lo mismo con **Jakarta Persistence** (`EntityManager`) y **anotaciones**.

## El problema que vamos a resolver

Una tienda necesita guardar sus clientes. En la unidad anterior lo habrías hecho con JDBC: escribir el `INSERT`, asignar cada parámetro y, al leer, copiar columna por columna del `ResultSet` a un objeto. Con Hibernate queremos escribir algo mucho más corto:

```java
session.persist(cliente);
```

Para que esa línea funcione hay que preparar varias cosas. Este apartado las recorre **en el orden en que las necesitarás**:

```mermaid
flowchart LR
    A["1. Entender<br/>el mapeo"] --> B["2-3. Piezas<br/>y proyecto"] --> C["4. Conectar<br/>con MySQL"] --> D["5. Describir<br/>la clase"] --> E["6. Arrancar<br/>Hibernate"] --> F["7. Guardar<br/>y consultar"]
```

## 1. ¿Qué es mapear?

El punto de partida es que tenemos la misma información descrita dos veces, con dos vocabularios distintos.

Java trabaja con **objetos**; MySQL, con **tablas**. El **mapeo** es el contrato que dice cómo se corresponden.

=== "Java"

    ```java
    public class Cliente {
        private Integer id;
        private String nombre;
        private String email;
        // constructores, getters y setters
    }
    ```

=== "SQL"

    ```sql
    CREATE TABLE clientes (
        id     INT PRIMARY KEY AUTO_INCREMENT,
        nombre VARCHAR(100) NOT NULL,
        email  VARCHAR(120) NOT NULL UNIQUE
    );
    ```

```mermaid
flowchart LR
    C["Clase Cliente"] -->|mapeo| T["Tabla clientes"]
    O["Objeto"] -->|equivale a| F["Fila"]
    A["Atributo"] -->|equivale a| Col["Columna"]
    I["Atributo id"] -->|equivale a| PK["Clave primaria"]
```

Hay tres clases de mapeo:

| Mapeo | Ejemplo | Dónde se ve |
|---|---|---|
| Atributos simples | `String nombre` → `VARCHAR` | Aquí |
| Relaciones | un `Cliente` tiene muchos `Pedido` | [4.4](04-relaciones.md) |
| Herencia | `Alumno extends Persona` | [4.4 Herencia](04-herencia.md) |

??? question "Piensa antes de seguir: si la columna se llama `correo` y el atributo `email`, ¿hay que renombrar alguno?"
    No. Precisamente el mapeo permite que los nombres sean distintos: se indica que el atributo `email` va a la columna `correo`.

## 2. Las piezas de Hibernate nativo

Ya sabemos que hay que relacionar clases y tablas. ¿Quién usa esa información? Cuatro objetos que colaboran en cadena: el primero lee la configuración y cada uno crea el siguiente. Conviene fijar sus nombres ahora, porque aparecerán en todo el código.

```mermaid
flowchart LR
    CFG["Configuration<br/>lee hibernate.cfg.xml"] -->|construye| SF["SessionFactory<br/>una por aplicación"]
    SF -->|abre| S["Session<br/>una por operación"]
    S -->|inicia| TX["Transaction<br/>commit o rollback"]
    S <--> BD[("MySQL")]
```

| Pieza | Qué es | Cuánto vive |
|---|---|---|
| `Configuration` | Lee la configuración y los mapeos | Solo en el arranque |
| `SessionFactory` | Fábrica de sesiones. Es un objeto **pesado** | Toda la aplicación |
| `Session` | Unidad de trabajo: guardar, buscar, borrar, consultar | Una operación |
| `Transaction` | Garantiza el "todo o nada" | Dentro de una sesión |

!!! tip "Analogía"
    La `SessionFactory` es la centralita de una empresa: se monta una vez y cuesta montarla. Cada `Session` es una llamada: se abre, se usa y se cuelga.

??? question "¿Por qué no creamos una `SessionFactory` en cada método del DAO?"
    Porque al construirla Hibernate lee la configuración, analiza todos los mapeos y prepara las conexiones. Repetirlo en cada operación sería muy lento.

## 3. Preparar el proyecto

Con la idea clara, montamos el proyecto. Necesitamos dos cosas: las **librerías** que hacen el trabajo y una **organización** que evite mezclar menús, reglas y acceso a datos en la misma clase.

### 3.1. Dependencias Maven

```xml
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
```

### 3.2. Estructura en capas

!!! example "Descarga para este apartado"
    - [`demo-hibernate-nativo` (ZIP)](../descargas/ut4/02-mapeo/demo-hibernate-nativo-Java21.zip) — proyecto completo, con `script db.sql` en `src/main/resources`

El proyecto de ejemplo reparte el código en paquetes. Cada petición del usuario los atraviesa de izquierda a derecha, y solo el último (`dao`) sabe que existe Hibernate.

```text
src/main/
├── java/com/example/
│   ├── App.java
│   ├── model/        Cliente, Producto, Pedido
│   ├── dao/          ClienteDao...      (único sitio que usa Session)
│   ├── service/      ClienteService...  (reglas de negocio)
│   ├── controller/   ClienteController...
│   ├── view/         MenuView...        (consola)
│   └── util/         HibernateUtil, ConsoleUtil
└── resources/
    ├── hibernate.cfg.xml
    └── mappings/     Cliente.hbm.xml...
```

```mermaid
flowchart LR
    V["Vista"] --> C["Controlador"] --> S["Servicio"] --> D["DAO"] --> H["Hibernate"] --> BD[("MySQL")]
```

| Capa | Hace | No debe |
|---|---|---|
| `model` | Representa los datos | Contener SQL o menús |
| `view` | Pedir y mostrar datos | Acceder a la base de datos |
| `controller` | Convertir opciones del menú en llamadas | Abrir sesiones |
| `service` | Validar y aplicar reglas | Imprimir por pantalla |
| `dao` | Sesiones, transacciones y consultas | Imprimir por pantalla |

## 4. Configuración: `hibernate.cfg.xml`

Hibernate todavía no sabe a qué base de datos conectarse ni qué clases debe gestionar. Ambas cosas se le dicen en un único fichero, que se divide en tres bloques: **conexión**, **comportamiento** y **mapeos**.

Va en `src/main/resources/`.

```xml
<hibernate-configuration>
  <session-factory>
    <!-- 1) Conexión -->
    <property name="hibernate.connection.driver_class">com.mysql.cj.jdbc.Driver</property>
    <property name="hibernate.connection.url">jdbc:mysql://localhost:3306/tienda_orm?serverTimezone=Europe/Madrid</property>
    <property name="hibernate.connection.username">tienda_user</property>
    <property name="hibernate.connection.password">CAMBIAR_PASSWORD</property>

    <!-- 2) Esquema y trazas -->
    <property name="hibernate.hbm2ddl.auto">update</property>
    <property name="hibernate.show_sql">true</property>
    <property name="hibernate.format_sql">true</property>

    <!-- 3) Ficheros de mapeo -->
    <mapping resource="mappings/Cliente.hbm.xml"/>
    <mapping resource="mappings/Producto.hbm.xml"/>
    <mapping resource="mappings/Pedido.hbm.xml"/>
  </session-factory>
</hibernate-configuration>
```

| `hbm2ddl.auto` | Qué hace al arrancar |
|---|---|
| `create` | Borra y vuelve a crear las tablas. **Se pierden los datos** |
| `create-drop` | Como `create`, y además las borra al cerrar |
| `update` | Intenta añadir lo que falte sin borrar. Útil en clase |
| `validate` | Comprueba que las tablas encajan. No modifica nada |
| `none` | No hace nada |

!!! note "El dialecto"
    Hibernate 6 y 7 detectan el dialecto a partir de la conexión. Puedes ver `hibernate.dialect` en proyectos antiguos, pero normalmente no hace falta.

!!! danger "Contraseñas"
    Nunca subas a un repositorio un fichero con una contraseña real.

## 5. La clase y su mapeo

El tercer bloque de la configuración apunta a `Cliente.hbm.xml`. Es el momento de escribirlo. Fíjate en el reparto de papeles: la **clase** describe los datos en Java y el **XML** explica dónde se guarda cada uno. Compara las dos pestañas línea a línea.

=== "Cliente.java"

    ```java
    package com.example.model;

    public class Cliente {
        private Integer id;
        private String nombre;
        private String email;

        public Cliente() { }          // obligatorio: lo usa Hibernate

        public Cliente(String nombre, String email) {
            this.nombre = nombre;
            this.email = email;
        }

        public Integer getId() { return id; }
        public void setId(Integer id) { this.id = id; }
        public String getNombre() { return nombre; }
        public void setNombre(String nombre) { this.nombre = nombre; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
    }
    ```

=== "mappings/Cliente.hbm.xml"

    ```xml
    <hibernate-mapping>
        <class name="com.example.model.Cliente" table="clientes">
            <id name="id" column="id">
                <generator class="identity"/>
            </id>
            <property name="nombre" column="nombre" not-null="true" length="100"/>
            <property name="email" column="email" not-null="true" length="120" unique="true"/>
        </class>
    </hibernate-mapping>
    ```

| Elemento XML | Significado |
|---|---|
| `<class name table>` | Clase (con su paquete) y tabla |
| `<id>` | Atributo que es la clave primaria |
| `<generator class="identity">` | El id lo genera la base de datos (`AUTO_INCREMENT`) |
| `<property>` | Atributo normal. Admite `not-null`, `length`, `unique` |

La clase Java **no tiene ninguna anotación**: todo el mapeo está en el XML.

!!! note "Formato heredado"
    `hbm.xml` está marcado como obsoleto en las versiones actuales de Hibernate. Lo estudiamos porque lo encontrarás en aplicaciones existentes y porque muestra el mapeo de forma muy explícita.

### 5.1. Relaciones en XML (adelanto)

Hasta aquí cada atributo iba a una columna. Pero en una tienda los datos se relacionan, y el mapeo también debe describirlo. No hace falta que lo domines todavía: basta con reconocer las etiquetas, que se estudian en [4.4](04-relaciones.md).

El proyecto incluye `Pedido`, que pertenece a un cliente y contiene varios productos:

```xml
<class name="com.example.model.Pedido" table="pedidos">
    <id name="id" column="id"><generator class="identity"/></id>
    <property name="fecha" column="fecha" type="timestamp" not-null="true"/>
    <property name="total" column="total" not-null="true"/>

    <!-- N:1  muchos pedidos, un cliente -->
    <many-to-one name="cliente" class="com.example.model.Cliente"
                 column="cliente_id" not-null="true"/>

    <!-- N:M  usa una tabla intermedia -->
    <set name="productos" table="pedidos_productos" lazy="true">
        <key column="pedido_id"/>
        <many-to-many class="com.example.model.Producto" column="producto_id"/>
    </set>
</class>
```

## 6. Arranque: `HibernateUtil`

Ya tenemos la configuración (apartado 4) y el mapeo (apartado 5), pero **todavía no se ejecuta nada**: son ficheros que alguien debe leer. Ese es el trabajo del arranque, que consiste en construir la `SessionFactory`.

Recuerda del apartado 2 que construirla es costoso y que basta **una para toda la aplicación**. Si cada DAO creara la suya, el programa sería lento y abriría conexiones de más. La solución habitual es una clase de utilidad que la crea una sola vez y la entrega a quien la pida:

```java
public class HibernateUtil {
    private static SessionFactory sessionFactory;

    public static SessionFactory getSessionFactory() {
        if (sessionFactory == null) {
            Configuration cfg = new Configuration();
            cfg.configure("hibernate.cfg.xml");
            sessionFactory = cfg.buildSessionFactory();
        }
        return sessionFactory;
    }

    public static void close() {      // solo al salir de la aplicación
        if (sessionFactory != null) sessionFactory.close();
    }
}
```

Veamos qué hace, paso a paso:

1. El atributo `sessionFactory` es `static`: pertenece a la clase y se comparte en todo el programa.
2. La **primera vez** que se llama a `getSessionFactory()` vale `null`, así que se construye.
3. `new Configuration()` crea el objeto de configuración y `configure(...)` lee el fichero XML, incluidos los mapeos que registra.
4. `buildSessionFactory()` valida todo y prepara la fábrica.
5. Las **siguientes veces** se devuelve la ya creada.
6. `close()` libera las conexiones al terminar.

```mermaid
sequenceDiagram
    participant D as DAO
    participant U as HibernateUtil
    participant F as SessionFactory
    D->>U: getSessionFactory()
    alt primera llamada
        U->>F: lee la configuración y la construye
    end
    U-->>D: la misma fábrica
```

!!! tip "Si algo está mal configurado, fallará aquí"
    Una contraseña errónea, un mapeo no registrado o un nombre de clase mal escrito suelen aparecer al construir la fábrica. Lee el **último** `Caused by` del error: es el que explica la causa.

??? question "Dos DAO distintos llaman a `getSessionFactory()`. ¿Cuántas fábricas se crean?"
    Una. La segunda llamada encuentra el atributo ya inicializado. (Este ejemplo sencillo no está pensado para varios hilos a la vez.)

## 7. El patrón de trabajo

Con la fábrica disponible ya podemos hacer lo que queríamos al principio: guardar un cliente. Toda operación que **modifica** datos sigue siempre los mismos cuatro momentos:

```mermaid
flowchart LR
    A["Abrir<br/>sesión"] --> B["Iniciar<br/>transacción"] --> C["Trabajar<br/>con objetos"] --> D{"¿Ha ido bien?"}
    D -->|Sí| E["commit"]
    D -->|No| F["rollback"]
    E --> G["Cerrar sesión"]
    F --> G
```

En Java se escribe así:

```java
try (Session session = HibernateUtil.getSessionFactory().openSession()) {
    Transaction tx = session.beginTransaction();
    try {
        session.persist(new Cliente("Ana", "ana@demo.es"));
        tx.commit();                       // confirma
    } catch (RuntimeException e) {
        if (tx.isActive()) tx.rollback();  // deshace, con la sesión aún abierta
        throw e;                           // no ocultar el error
    }
}                                          // la sesión se cierra sola
```

Hay **dos bloques `try`**, y cada uno tiene su misión:

- El **exterior** (*try-with-resources*) garantiza que la sesión se cierre, pase lo que pase.
- El **interior** decide si los cambios se confirman o se deshacen. Está dentro para que el `rollback` se ejecute **mientras la sesión sigue abierta**.

La **transacción** agrupa varias operaciones en una sola: o se guardan todas o ninguna. Piensa en un pedido: no tiene sentido guardar la cabecera si fallan sus líneas.

### Qué método usar en cada caso

El patrón no cambia; solo cambia la línea central:

| Operación | Método | Necesita transacción |
|---|---|---|
| Crear | `session.persist(c)` | Sí |
| Buscar por id | `session.find(Cliente.class, id)` | No |
| Listar | `session.createQuery("FROM Cliente", Cliente.class).getResultList()` | No |
| Modificar | `session.merge(c)`, o cambiar un objeto gestionado | Sí |
| Borrar | `session.remove(c)` | Sí |

En `FROM Cliente`, `Cliente` es el nombre de la **clase**, no de la tabla: es una consulta HQL.

!!! info "`find` busca solo por clave primaria"
    - Devuelve **un objeto**, ya gestionado, o **`null`** si no existe.
    - El valor que recibe es el del identificador (`<id>` o `@Id`) y debe ser de su mismo tipo. Si la clave es compuesta, se le pasa un objeto con todos sus campos.
    - Para buscar por otro campo, aunque sea único, o para recuperar varios objetos, se usa una **consulta**.
    - Dentro de una misma sesión, pedir dos veces el mismo id devuelve **el mismo objeto**, sin repetir el `select`.

    ```java
    // Por clave primaria
    Cliente c = session.find(Cliente.class, 5);

    // Por otro campo: consulta HQL
    Cliente porEmail = session
        .createQuery("from Cliente c where c.email = :email", Cliente.class)
        .setParameter("email", "ana@demo.es")
        .uniqueResult();        // null si no existe
    ```

!!! warning "Tutoriales antiguos"
    En **Hibernate 7** ya no existen `save()`, `update()`, `saveOrUpdate()` ni `delete()`, y `get()` está obsoleto. Usa `persist()`, `merge()`, `remove()` y `find()`.

### Dónde va este código: el DAO

Siguiendo las capas del apartado 3, estas operaciones no se escriben en el menú, sino en el DAO. Así el resto del programa pide "dame el cliente 3" sin saber nada de sesiones. Observa que las lecturas son más cortas, porque no necesitan transacción:

```java
public class ClienteDao {

    public Cliente buscarPorId(int id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.find(Cliente.class, id);   // null si no existe
        }
    }

    public List<Cliente> listar() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("FROM Cliente", Cliente.class).getResultList();
        }
    }
}
```

## 8. Estados de un objeto (primera idea)

En el ejemplo anterior, el mismo objeto `Cliente` pasa por situaciones distintas: recién creado, Hibernate no sabe nada de él; tras `persist`, lo vigila; al cerrarse la sesión, deja de hacerlo. Esas situaciones se llaman **estados** y explican muchos comportamientos que al principio sorprenden.

```mermaid
flowchart LR
    T["Transient<br/>new Cliente()"] -->|persist| P["Persistent<br/>gestionado"]
    P -->|session.close| D["Detached<br/>separado"]
```

Se estudian a fondo en [4.3](03-estados.md).

## 9. Laboratorio: el proyecto `demo-hibernate-nativo`

!!! example "Descarga para este apartado"
    - [`demo-hibernate-nativo` (ZIP)](../descargas/ut4/02-mapeo/demo-hibernate-nativo-Java21.zip) — proyecto completo, con `script db.sql` en `src/main/resources`

Ahora comprueba sobre una aplicación completa todo el recorrido. Primero ejecútala; después, lee su código en el orden que se indica al final.

1. Descarga y descomprime el ZIP, y ábrelo como proyecto Maven (Java 21).
2. Ejecuta `src/main/resources/script db.sql` en MySQL, cambiando `CAMBIAR_PASSWORD`.
3. Pon la misma contraseña en `hibernate.cfg.xml`.
4. Ejecuta la clase `com.example.App` desde el IDE.
5. Da de alta un cliente y observa el SQL de la consola.
6. En el menú de clientes, elige **4. Modificar email**. Verás un `select` y un `update`, aunque el método `cambiarEmail` de `ClienteDao` no llama a ningún método de actualización: el objeto está gestionado. Compáralo con `actualizar`, que usa `merge`.

!!! warning "Si la conexión falla"
    Si aparece `Public Key Retrieval is not allowed`, añade `&amp;allowPublicKeyRetrieval=true` al final de la URL de `hibernate.cfg.xml` (solo en el entorno local de prácticas).

Recorre el código en este orden: `pom.xml` → `hibernate.cfg.xml` → `Cliente.java` junto a `Cliente.hbm.xml` → `HibernateUtil` → sigue un alta desde `MenuView` hasta `ClienteDao`.

??? tip "Mejora propuesta sobre el código"
    En los DAO del proyecto, el `catch` está fuera del `try (Session ...)`, así que `rollback()` se llama cuando la sesión ya se ha cerrado. Compáralo con el patrón del apartado 7 (o con `cambiarEmail`, en `ClienteDao`) y corrígelo.

## 10. Comprueba lo aprendido

Intenta responder antes de desplegar. Si dudas, vuelve al apartado correspondiente.

??? question "1. ¿Qué dos cosas necesita Hibernate para guardar un objeto de una clase?"
    La configuración de la conexión y el mapeo de la clase (aquí, su `hbm.xml` registrado en `hibernate.cfg.xml`).

??? question "2. Has creado `Producto.hbm.xml` pero obtienes un error de entidad desconocida. ¿Qué has olvidado?"
    Registrarlo: `<mapping resource="mappings/Producto.hbm.xml"/>`.

??? question "3. ¿Qué pasa si haces `persist()` y no haces `commit()`?"
    Los cambios no quedan confirmados en la base de datos.

??? question "4. ¿Por qué `Cliente` necesita un constructor sin parámetros?"
    Porque Hibernate crea los objetos al leer filas y no sabe qué argumentos pasar.

??? example "Reto: escribe `Producto.hbm.xml` (id, nombre obligatorio de 120 caracteres y precio obligatorio)"
    ```xml
    <hibernate-mapping>
        <class name="com.example.model.Producto" table="productos">
            <id name="id" column="id"><generator class="identity"/></id>
            <property name="nombre" column="nombre" not-null="true" length="120"/>
            <property name="precio" column="precio" not-null="true"/>
        </class>
    </hibernate-mapping>
    ```

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: biblioteca con Hibernate nativo (ZIP)](../descargas/ut4/practicas/practica-02-nativo.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
