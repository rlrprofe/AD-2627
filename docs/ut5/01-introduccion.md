# 5.1. Introducción a las bases de datos documentales

!!! abstract "Al terminar este apartado sabrás"
    Explicar qué son las bases de datos NoSQL y las documentales, identificar los productos más utilizados, compararlas con las relacionales y valorar sus ventajas e inconvenientes. Criterio **RA5 a)**.

!!! example "Descarga para este apartado"
    - [`comparativa-modelos` (ZIP)](../descargas/ut5/01-introduccion/comparativa-modelos.zip): los mismos libros en MySQL y en MongoDB

## 1. Punto de partida: el modelo relacional

Desde hace décadas, la forma más habitual de guardar datos es el **modelo relacional**. Lo utilizan sistemas como MySQL, PostgreSQL, Oracle Database o SQL Server, y se basa en unas ideas que ya conoces:

- La información se organiza en **tablas** formadas por filas y columnas.
- Todas las filas de una tabla tienen la **misma estructura**, definida de antemano. Esa definición se llama **esquema**.
- Cada fila se identifica con una **clave primaria**, y las tablas se relacionan mediante **claves ajenas** o foráneas.
- Se procura no repetir información. Este proceso de reparto en tablas para evitar duplicados se llama **normalización**.
- Los datos se consultan y modifican con un lenguaje común, **SQL**.
- Las operaciones se agrupan en **transacciones** que garantizan que los datos no queden a medias.

Este modelo es sólido y sigue siendo la opción adecuada para muchísimas aplicaciones. Sin embargo, la normalización tiene un coste. Piensa en un libro de la biblioteca con su autor y sus géneros: sus datos acaban repartidos en cuatro tablas, y para mostrarlo hay que volver a reunirlos con operaciones `JOIN`.

![Un mismo libro repartido en cuatro tablas frente a un único documento](img/relacional-documental.svg)

## 2. Qué son las bases de datos NoSQL

Con el crecimiento de las aplicaciones web y móviles aparecieron necesidades que no siempre encajan bien en tablas:

- **Volumen y número de usuarios muy grandes**, difíciles de atender con una sola máquina.
- **Datos de forma variable**: en una tienda, un libro y una bicicleta apenas comparten características.
- **Cambios frecuentes** en la estructura de la información durante el desarrollo.
- **Necesidad de seguir funcionando** aunque falle un servidor.

Para responder a estas necesidades surgieron las bases de datos **NoSQL**. El término suele leerse como *Not only SQL* («no solo SQL»): no designa un producto ni un modelo concreto, sino un conjunto de sistemas que **no se basan en el modelo relacional de tablas**. Algunos incluso ofrecen lenguajes parecidos a SQL.

### Escalar: crecer cuando hay más trabajo

**Escalar** es aumentar la capacidad de un sistema. Hay dos formas de hacerlo:

- **Escalado vertical:** mejorar la máquina (más memoria, procesador o disco). Es sencillo, pero tiene un límite y el coste crece deprisa.
- **Escalado horizontal:** añadir más máquinas y repartir el trabajo entre ellas. El conjunto de máquinas que cooperan se llama **clúster**.

![Escalado vertical frente a escalado horizontal](img/escalado.svg)

Muchas bases de datos NoSQL se diseñaron pensando en el escalado horizontal. Las relacionales también pueden distribuirse, pero repartir tablas muy relacionadas entre varias máquinas es más complejo.

## 3. Tipos de bases de datos NoSQL

No todas las NoSQL guardan la información igual. La clasificación más habitual distingue cuatro familias.

![Clave-valor, documental, familia de columnas y grafo](img/tipos-nosql.svg)

### 3.1. Clave–valor

Es el modelo más sencillo: cada dato se guarda asociado a una **clave** única, como en un `Map` de Java. Se recupera muy rápido si se conoce la clave, pero apenas se puede buscar por el contenido del valor.

- **Se usa para:** memoria caché (copia temporal de datos para responder antes), sesiones de usuario, carritos de compra o contadores.
- **Ejemplo destacado:** **Redis**, que trabaja principalmente en memoria RAM y por eso responde muy deprisa; además de textos admite listas, conjuntos y otras estructuras.

### 3.2. Documental

Cada elemento es un **documento** con campos y valores, que puede contener listas y otros documentos. A diferencia del modelo clave–valor, la base de datos **entiende el contenido** y permite buscar por cualquier campo.

- **Se usa para:** catálogos, gestores de contenidos, perfiles de usuario y aplicaciones móviles.
- **Ejemplos destacados:** MongoDB, CouchDB, Couchbase y Cloud Firestore.

### 3.3. Familia de columnas

Los datos se organizan en filas identificadas por una clave, pero **cada fila puede tener columnas distintas** y se almacenan agrupadas por familias. Está pensada para escribir cantidades enormes de datos repartidos entre muchas máquinas. Suele diseñarse la tabla partiendo de las consultas que se van a hacer.

- **Se usa para:** registros de sensores, historiales de actividad y series de mediciones.
- **Ejemplos destacados:** **Apache Cassandra**, que no depende de un único servidor principal y se consulta con un lenguaje llamado CQL, y **Apache HBase**.

### 3.4. Grafo

La información se representa con **nodos** (las entidades) y **aristas** (las relaciones entre ellas), y ambos pueden tener propiedades. Recorrer relaciones encadenadas, como «amigos de mis amigos», resulta natural y eficiente.

- **Se usa para:** redes sociales, recomendaciones, rutas y detección de fraude.
- **Ejemplos destacados:** **Neo4j**, cuyo lenguaje de consulta es Cypher, y Amazon Neptune.

### 3.5. Resumen

La tabla reúne las cuatro familias para compararlas de un vistazo.

| Tipo | Unidad de información | Punto fuerte | Ejemplo |
|---|---|---|---|
| Clave–valor | Par clave y valor | Velocidad al leer por clave | Redis |
| Documental | Documento | Flexibilidad y consultas por contenido | MongoDB |
| Familia de columnas | Fila con columnas variables | Escritura masiva distribuida | Cassandra |
| Grafo | Nodos y relaciones | Datos muy interconectados | Neo4j |

Muchos productos actuales son **multimodelo**: combinan varias de estas familias.

## 4. Bases de datos documentales

Una base de datos documental almacena **documentos** y los agrupa en **colecciones**. Un documento describe un elemento completo mediante pares **campo: valor**:

![Partes de un documento: identificador, campos, documento embebido y array](img/documento.svg)

Se llaman **nativas** porque guardan y tratan el documento como tal, sin convertirlo en filas de tablas. Sus rasgos principales son:

- **Estructura flexible:** dos documentos de la misma colección pueden tener campos diferentes.
- **Datos anidados:** un campo puede contener otro documento (**documento embebido**) o una lista (***array***).
- **Identificador único:** cada documento tiene una clave que lo distingue de los demás.
- **Lenguaje de consulta propio:** permite filtrar por cualquier campo, incluidos los anidados.

El formato más extendido es **JSON** o alguna variante. También existen bases de datos **XML nativas**, como BaseX o eXist-db, que guardan documentos XML y se consultan con XQuery, un lenguaje basado en las expresiones XPath que viste en la UT1.

## 5. Las bases de datos documentales más utilizadas

Estos son algunos de los productos que puedes encontrarte en una empresa.

| Producto | Quién lo desarrolla | Cómo se usa | Característica distintiva |
|---|---|---|---|
| **MongoDB** | MongoDB Inc. | Instalado en tus equipos o como servicio (Atlas) | Consultas y agregación muy completas |
| **Apache CouchDB** | Fundación Apache | Instalado en tus equipos | Se accede por HTTP y sincroniza copias |
| **Couchbase** | Couchbase Inc. | Instalado o como servicio | Memoria caché integrada y lenguaje similar a SQL |
| **Cloud Firestore** | Google | Solo en la nube | Sincronización en tiempo real con apps móviles y web |
| **Amazon DynamoDB** | Amazon (AWS) | Solo en la nube | Clave–valor y documentos, gestionado por AWS |
| **Azure Cosmos DB** | Microsoft | Solo en la nube | Multimodelo y distribuida por todo el mundo |

En la clasificación de popularidad [DB-Engines](https://db-engines.com/en/ranking/document+store), consultada en diciembre de 2026, **MongoDB** ocupa el primer puesto entre los almacenes de documentos.

### 5.1. MongoDB

Guarda los documentos en **BSON**, una versión binaria de JSON con más tipos de datos. Permite crear índices sobre cualquier campo, resumir información mediante tuberías de agregación, mantener copias en varios servidores y repartir los datos entre ellos. Tiene drivers oficiales para los lenguajes más habituales, entre ellos Java y Python.

La edición **Community** es gratuita y su código fuente está disponible bajo la licencia SSPL. Existe además una edición empresarial y el servicio en la nube **Atlas**.

### 5.2. Apache CouchDB

Es un proyecto de código abierto que almacena documentos JSON. Su particularidad es que **todas las operaciones se hacen mediante HTTP**, el mismo protocolo de la web, y que permite sincronizar copias que han trabajado por separado. Es útil cuando los dispositivos no están siempre conectados.

### 5.3. Couchbase

Combina el almacenamiento de documentos con el acceso rápido por clave y una caché en memoria. Se consulta con **SQL++**, un lenguaje que resulta familiar a quien conoce SQL.

### 5.4. Cloud Firestore

Forma parte de la plataforma Firebase de Google. No se instala: se utiliza como **servicio gestionado**, es decir, el proveedor se ocupa de los servidores. Sus documentos pueden contener subcolecciones, y las aplicaciones reciben los cambios al momento.

### 5.5. Servicios de Amazon y Microsoft

**DynamoDB** y **Cosmos DB** son servicios en la nube integrados en AWS y Azure. Se eligen sobre todo cuando la aplicación ya está alojada en esas plataformas y se quiere delegar la administración.

## 6. Comparación con las bases de datos relacionales

Ahora que conoces las dos formas de guardar información, vamos a enfrentarlas: primero los conceptos, después las diferencias y por último un ejemplo concreto.

### 6.1. Equivalencia de conceptos

Para empezar ayuda relacionar cada concepto nuevo con uno conocido. La equivalencia es orientativa: no son idénticos.

| Relacional | Documental (MongoDB) |
|---|---|
| Base de datos | Base de datos |
| Tabla | Colección |
| Fila | Documento |
| Columna | Campo |
| Clave primaria | `_id` |
| `JOIN` | Documento embebido, o referencia y `$lookup` |
| SQL | Órdenes y operadores sobre documentos |

### 6.2. Diferencias principales

La tabla siguiente resume cómo aborda cada modelo las mismas cuestiones.

| Aspecto | Relacional | Documental |
|---|---|---|
| Estructura | Esquema fijo definido antes de guardar | Flexible; validación opcional |
| Organización | Datos normalizados en tablas | Datos relacionados juntos en el documento |
| Relaciones | Claves ajenas que el sistema vigila | Referencias que debe cuidar la aplicación |
| Duplicación | Se evita | Se acepta cuando facilita la lectura |
| Lenguaje | SQL, con un estándar común | Propio de cada producto |
| Transacciones | Habituales sobre muchas tablas | Atómicas por documento; de varios documentos según el producto |
| Crecimiento | Principalmente vertical, distribuible | Pensado también para el horizontal |

### 6.3. La misma consulta en los dos modelos

Queremos obtener el libro `L006` con su autor y sus géneros. En una base relacional hay que combinar las cuatro tablas:

```sql
SELECT l.titulo, a.nombre,
       GROUP_CONCAT(g.nombre ORDER BY g.nombre SEPARATOR ', ') AS generos
FROM libros l
JOIN autores a       ON a.id = l.autor_id
JOIN libro_genero lg ON lg.libro_id = l.id
JOIN generos g       ON g.id = lg.genero_id
WHERE l.id = 'L006'
GROUP BY l.titulo, a.nombre;
```

En MongoDB el documento ya contiene toda esa información, así que basta con pedirlo por su identificador:

```javascript
db.libros.findOne({ _id: "L006" })
```

La ventaja desaparece si cambia la pregunta. «Corrige el nombre de un autor» es una sola fila en el modelo relacional, mientras que en el documental hay que actualizar **todos los libros** que lo repiten. **El diseño documental se decide pensando en cómo se van a usar los datos.**

Puedes probar los dos casos con [`comparativa-modelos` (ZIP)](../descargas/ut5/01-introduccion/comparativa-modelos.zip). Contiene `relacional.sql` (para MySQL) y `documental.js` (para `mongosh`).

## 7. Conceptos que conviene entender

Al hablar de bases de datos NoSQL se repiten varios términos. Conviene entenderlos antes de valorar ventajas e inconvenientes.

### 7.1. Esquema flexible

MongoDB no obliga a que los documentos de una colección sean iguales:

```json
{ "_id": "L007", "titulo": "La tía Tula", "ejemplares": 0 }
{ "_id": "L008", "titulo": "Nada", "ejemplares": 5, "premio": "Nadal" }
```

Facilita los cambios, pero traslada responsabilidad a tu programa: **comprobar que los datos son correctos**. Se pueden definir reglas de validación en una colección, como verás en el apartado 5.2.

### 7.2. Replicación

**Replicar** es mantener copias de los mismos datos en varios servidores. Si el servidor principal falla, otro puede ocupar su lugar. En MongoDB ese grupo se llama ***replica set***.

![Un servidor primario que copia sus datos en dos secundarios](img/replicacion.svg)

### 7.3. Fragmentación

**Fragmentar** (*sharding*) es repartir los datos entre varios servidores, de modo que cada uno guarda **una parte**. Es la técnica que permite el escalado horizontal. No debe confundirse con la replicación: replicar da seguridad ante fallos; fragmentar da capacidad.

### 7.4. Transacciones: ACID y BASE

Una transacción relacional cumple las propiedades **ACID**:

| Propiedad | Significado |
|---|---|
| **A**tomicidad | Se hace entera o no se hace |
| **C**onsistencia | Los datos pasan de un estado válido a otro |
| ***I**solation* (aislamiento) | Las operaciones simultáneas no se interfieren |
| **D**urabilidad | Lo confirmado no se pierde |

Algunos sistemas distribuidos relajan estas garantías para responder siempre y repartir mejor la carga. Se resume con las siglas **BASE** (*Basically Available, Soft state, Eventual consistency*): el sistema permanece disponible y las copias llegan a coincidir **al cabo de un tiempo**, lo que se llama **consistencia eventual**.

En MongoDB, modificar **un documento** es siempre atómico. También admite transacciones sobre varios documentos, que requieren un *replica set*; no las usaremos en esta unidad.

### 7.5. El teorema CAP

En un sistema distribuido interesan tres cualidades: **consistencia** (todos ven el mismo dato), **disponibilidad** (toda petición recibe respuesta) y **tolerancia a particiones** (seguir funcionando aunque se corte la comunicación entre servidores). El **teorema CAP** establece que, **cuando se produce un corte**, no se pueden garantizar a la vez la consistencia y la disponibilidad: hay que priorizar una.

## 8. Ventajas e inconvenientes

Este balance es el núcleo del criterio de evaluación de este apartado.

| Ventajas | Inconvenientes |
|---|---|
| El documento se parece a los objetos del programa | La base de datos no vigila las referencias entre colecciones |
| Los datos que se usan juntos se leen de una vez | Los datos repetidos deben actualizarse en varios sitios |
| El modelo cambia sin modificar tablas | Sin validación, pueden mezclarse datos incorrectos |
| Facilita la replicación y la fragmentación | Las consultas que cruzan mucha información son menos naturales |
| Admite datos jerárquicos y listas de forma directa | No existe un lenguaje común como SQL entre productos |

## 9. ¿Cuándo elegir cada una?

Ningún modelo sustituye al otro. La decisión depende de la forma de los datos y de cómo se van a utilizar.

| Suele encajar una **relacional** | Suele encajar una **documental** |
|---|---|
| Contabilidad, facturación o reservas, donde una operación afecta a varias entidades | Catálogos con productos de características muy distintas |
| Datos muy relacionados y estructura estable | Datos que se leen como una unidad: fichas, publicaciones, configuraciones |
| Informes que cruzan la información de muchas maneras | Aplicaciones cuyo modelo cambia a menudo |

Es habitual que una misma aplicación combine varias bases de datos, cada una para lo que mejor hace. A esta estrategia se la llama **persistencia políglota**. Además, sistemas relacionales como PostgreSQL y MySQL permiten guardar columnas en formato JSON, así que la frontera no es absoluta.

!!! tip "Por qué usamos MongoDB"
    Es la documental más extendida, se puede instalar gratuitamente en Windows y Linux, y tiene un driver oficial para Java que encaja con lo que ya sabes.

## 10. Comprueba lo aprendido

1. ¿Qué significa NoSQL? ¿Designa un único modelo de datos?
2. Indica qué tipo de NoSQL usarías para: guardar sesiones de usuario, recomendar amistades y registrar miles de mediciones por segundo.
3. ¿En qué se diferencian la replicación y la fragmentación?
4. El nombre de un autor está copiado en 40 libros y está mal escrito. ¿Qué problema tienes y cómo lo evita el modelo relacional?
5. Una empresa necesita gestionar pagos entre cuentas. ¿Qué modelo propondrías y por qué?
6. Cita dos ventajas y dos inconvenientes de una base de datos documental.
