# Glosario

Términos técnicos que aparecen en la unidad, en orden alfabético.

| Término | Significado |
|---|---|
| **ACID** | Propiedades de una transacción: atomicidad, consistencia, aislamiento y durabilidad. |
| **Aislamiento** | Propiedad por la que una transacción no ve los cambios a medias de otra. El nivel por defecto de PostgreSQL es `READ COMMITTED`. |
| **Array** | Lista de valores del mismo tipo guardada en una sola columna (`text[]`). |
| **Atomicidad** | Todas las operaciones de una transacción se realizan o no se realiza ninguna. |
| **Autocommit** | Modo de JDBC en el que cada orden SQL se confirma sola. Se desactiva con `setAutoCommit(false)`. |
| **Base de datos objeto-relacional** | Base de datos relacional que incorpora tipos definidos por el usuario, colecciones y otras ideas de la orientación a objetos. |
| **Base de datos orientada a objetos** | Base de datos que guarda directamente los objetos de un programa, con su identidad y sus referencias. |
| **Bloqueo** | Reserva de una fila para que otras transacciones esperen hasta que termine la que la tiene. |
| **Commit** | Confirma los cambios de una transacción. |
| **Componente** | Pieza de software con una función clara y un contrato. |
| **Consulta nativa** | Consulta escrita en SQL del propio producto y ejecutada a través de un ORM. |
| **DAO** | Objeto que reúne las operaciones de acceso a datos de un tipo de objeto. |
| **Deadlock** | Situación en la que dos transacciones se esperan mutuamente. PostgreSQL cancela una de ellas. |
| **Desajuste objeto-relacional** | Diferencia entre la estructura de los objetos de un programa y la de las tablas de una base de datos. |
| **Dominio** | Tipo base con una restricción propia, que se reutiliza en varias tablas. |
| **Driver** | Librería que permite a un programa comunicarse con una base de datos. El de PostgreSQL es pgjdbc. |
| **Entidad** | Clase Java que Hibernate asocia a una tabla. |
| **EntityManager** | Objeto de JPA que representa una conversación con la base de datos: busca, guarda y borra entidades. |
| **Enumerado** | Tipo cuyos valores pertenecen a una lista fija y ordenada. |
| **FOR UPDATE** | Cláusula de `SELECT` que bloquea las filas leídas hasta el final de la transacción. |
| **GIN** | Tipo de índice de PostgreSQL que acelera las búsquedas dentro de arrays y documentos JSONB. |
| **Hibernate** | ORM de Java, implementación de JPA muy utilizada. |
| **Identidad (columna)** | Columna cuyo valor genera automáticamente la base de datos (`GENERATED ALWAYS AS IDENTITY`). |
| **Inyección de SQL** | Ataque que introduce órdenes SQL a través de los datos de entrada. Se evita con parámetros en `PreparedStatement`. |
| **Javadoc** | Comentarios con formato especial que sirven para generar la documentación del código. |
| **JDBC** | API estándar de Java para acceder a bases de datos relacionales. |
| **JPA** | Especificación estándar de Java para el mapeo objeto-relacional (Jakarta Persistence). |
| **JPQL** | Lenguaje de consultas de JPA, parecido a SQL pero escrito sobre clases y atributos. |
| **JSON** | Formato de texto para representar objetos y listas. |
| **JSONB** | Tipo de PostgreSQL que guarda un documento JSON en formato binario, consultable y con índices. |
| **localhost** | Nombre con el que un equipo se refiere a sí mismo (`127.0.0.1`). |
| **ORM** | Herramienta que relaciona clases con tablas y genera el SQL. |
| **Pool de conexiones** | Conjunto de conexiones abiertas que se prestan y devuelven, para no abrir una por operación. |
| **PostgreSQL** | Sistema de gestión de bases de datos relacional de código abierto, con características objeto-relacionales. |
| **PreparedStatement** | Orden SQL con parámetros (`?`) que se asignan antes de ejecutarla. |
| **psql** | Cliente de consola de PostgreSQL. |
| **Puerto** | Número que identifica un servicio dentro de un equipo. PostgreSQL usa el 5432. |
| **Record** | Clase de Java para datos inmutables, con constructor y métodos de lectura generados automáticamente. |
| **Rol** | Usuario de la base de datos. |
| **Rollback** | Deshace los cambios de una transacción. |
| **ROW** | Expresión de PostgreSQL que construye un valor de tipo compuesto a partir de sus campos. |
| **SQLState** | Código de cinco caracteres, definido por el estándar SQL, que identifica el tipo de error. |
| **Tipo compuesto** | Tipo que agrupa varios campos con nombre bajo un solo nombre. |
| **Tipo definido por el usuario** | Tipo creado por el programador de la base de datos (`CREATE TYPE`). |
| **Transacción** | Grupo de operaciones que se realizan todas o ninguna. |
| **Try-with-resources** | Bloque de Java que cierra automáticamente los recursos declarados entre paréntesis. |
| **Unidad de persistencia** | Configuración de JPA que declara las entidades y la conexión (`persistence.xml`). |
| **URL JDBC** | Dirección que identifica el servidor y la base de datos, por ejemplo `jdbc:postgresql://localhost:5432/biblioteca`. |
| **Variable de entorno** | Valor definido en el sistema operativo que un programa puede leer, útil para no escribir contraseñas en el código. |
