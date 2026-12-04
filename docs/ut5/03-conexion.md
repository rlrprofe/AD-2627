# 5.3. Conexión desde Java

!!! abstract "Al terminar este apartado sabrás"
    Preparar un proyecto Java que use MongoDB, conectarlo con el servidor, comprobar la conexión y tratar los errores. Criterio **RA5 b)**.

!!! example "Descarga para este apartado"
    - [`mongo-conexion` (ZIP)](../descargas/ut5/03-conexion/mongo-conexion.zip): proyecto Maven completo

Hasta ahora las órdenes las has escrito tú en `mongosh`. Una aplicación tiene que enviarlas desde su propio código, y para eso necesita una librería que sepa comunicarse con el servidor.

## 1. El driver de MongoDB

Un **driver** (controlador) es la librería que traduce las llamadas de tu programa al protocolo que entiende el servidor. En la UT2 usaste **JDBC** con el driver de MySQL. MongoDB **no utiliza JDBC ni SQL**: ofrece su propio driver, con clases específicas para documentos y colecciones.

![El programa Java es un cliente más del servidor](img/cliente-servidor.svg)

| | JDBC con MySQL (UT2) | Driver de MongoDB |
|---|---|---|
| Qué envías | Sentencias SQL en texto | Objetos que describen filtros y cambios |
| Qué recibes | `ResultSet` | Objetos `Document` |
| Conexión | `Connection` | `MongoClient` |

El driver existe en dos variantes. La **síncrona**, que usaremos, hace que cada instrucción espere la respuesta antes de continuar. La **reactiva** permite seguir trabajando mientras llega, y queda fuera de este curso.

## 2. Preparar el proyecto

Utilizamos Maven, como en las unidades anteriores. La estructura mínima es la del proyecto [`mongo-conexion` (ZIP)](../descargas/ut5/03-conexion/mongo-conexion.zip):

```text
mongo-conexion/
├── pom.xml
└── src/main/
    ├── java/biblioteca/
    │   ├── Main.java
    │   └── util/MongoUtil.java
    └── resources/
        └── simplelogger.properties
```

En el `pom.xml` se declara la dependencia del driver. `groupId`, `artifactId` y `version` identifican la librería que Maven debe descargar:

```xml
<dependency>
    <groupId>org.mongodb</groupId>
    <artifactId>mongodb-driver-sync</artifactId>
    <version>5.15.0</version>
</dependency>
```

El driver escribe mensajes informativos (***logs***) mientras trabaja. El proyecto añade `slf4j-simple` para gestionarlos, y el fichero `simplelogger.properties` hace que solo se muestren los errores.

## 3. La URI de conexión

El programa localiza el servidor mediante una **URI**, una dirección con un formato establecido:

```text
mongodb://localhost:27017
└──┬──┘   └───┬───┘ └─┬─┘
protocolo   equipo   puerto
```

Si el servidor exigiera autenticación, el usuario y la contraseña también formarían parte de la URI. En ese caso nunca deben quedar escritos en un repositorio público.

## 4. Los objetos del driver

Se trabaja con tres objetos, cada uno obtenido a partir del anterior, y los datos llegan como objetos `Document`.

![MongoClient, MongoDatabase, MongoCollection y Document](img/objetos-driver.svg)

| Clase | Representa | Cuántos crear |
|---|---|---|
| `MongoClient` | La conexión con el servidor | **Uno** para toda la aplicación |
| `MongoDatabase` | Una base de datos | Los necesarios |
| `MongoCollection<Document>` | Una colección | Los necesarios |

El ejemplo más corto que usa los tres cuenta los libros:

```java
try (MongoClient cliente = MongoClients.create("mongodb://localhost:27017")) {
    MongoDatabase db = cliente.getDatabase("biblioteca_docs");
    MongoCollection<Document> libros = db.getCollection("libros");
    System.out.println(libros.countDocuments());
}
```

Tres ideas importantes sobre este fragmento:

- `MongoClient` mantiene internamente un grupo de conexiones reutilizables (*pool*). Crearlo es costoso: se crea una vez y se comparte.
- Hay que cerrarlo al terminar. El bloque `try-with-resources` lo hace automáticamente.
- `getDatabase` y `getCollection` solo preparan objetos en tu programa; no crean nada en el servidor.

## 5. Comprobar que hay servidor

`MongoClients.create` **no falla** aunque el servidor esté parado, porque la comunicación empieza con la primera operación. Para comprobarla de forma explícita se envía el comando **`ping`**:

```java
try (MongoClient cliente = MongoUtil.crearCliente()) {
    MongoDatabase db = cliente.getDatabase("biblioteca_docs");
    db.runCommand(new Document("ping", 1));
    System.out.println("Conectado");
} catch (MongoTimeoutException e) {
    System.out.println("El servidor no responde. ¿Está arrancado mongod?");
} catch (MongoException e) {
    System.out.println("Error de MongoDB: " + e.getMessage());
}
```

Los errores del driver son excepciones **no comprobadas** (*unchecked*): el compilador no te obliga a capturarlas, así que debes acordarte tú. Se ordenan de la más concreta a la más general.

| Excepción | Cuándo aparece |
|---|---|
| `MongoTimeoutException` | No se encuentra un servidor a tiempo |
| `MongoWriteException` | El servidor rechaza una escritura |
| `MongoException` | Clase general de los errores de MongoDB |

## 6. Ajustar la configuración

Por defecto el driver espera 30 segundos a que aparezca un servidor, demasiado para unas prácticas. La clase `MongoUtil` del proyecto [`mongo-conexion` (ZIP)](../descargas/ut5/03-conexion/mongo-conexion.zip) reduce la espera a 3 segundos y concentra en un solo sitio la URI:

```java
MongoClientSettings ajustes = MongoClientSettings.builder()
        .applyConnectionString(new ConnectionString(URI))
        .applyToClusterSettings(b -> b.serverSelectionTimeout(3, TimeUnit.SECONDS))
        .build();
return MongoClients.create(ajustes);
```

El código se lee de arriba abajo: se prepara un constructor de ajustes (*builder*), se le indica la URI, se modifica el tiempo máximo de búsqueda de servidor y, con `build()`, se obtiene la configuración.

## 7. Ejecutar el proyecto

Descarga y descomprime [`mongo-conexion` (ZIP)](../descargas/ut5/03-conexion/mongo-conexion.zip). Con el servidor arrancado, ejecuta desde la carpeta del proyecto:

```bash
mvn -q clean compile exec:java
```

El programa se conecta, muestra las bases de datos y lista las colecciones de `biblioteca_docs`. No modifica nada.

## 8. Laboratorio

Provocar errores a propósito ayuda a reconocerlos después. Trabaja sobre [`mongo-conexion` (ZIP)](../descargas/ut5/03-conexion/mongo-conexion.zip).

1. Ejecuta el proyecto y relaciona cada línea de la salida con el código.
2. Detén el servidor y ejecútalo otra vez. ¿Qué mensaje aparece y cuánto tarda?
3. Cambia el puerto de la URI a `27018` y explica el resultado.
4. Con el servidor parado, quita la línea del `ping` y los dos bucles. ¿Se detecta el problema?

## 9. Comprueba lo aprendido

1. ¿Qué es un driver y por qué no sirve el de MySQL?
2. ¿Por qué no basta con crear el `MongoClient` para saber que hay conexión?
3. ¿Cuántos `MongoClient` debería crear una aplicación con tres DAO?
4. ¿Qué ventaja tiene guardar la URI en una sola clase?
