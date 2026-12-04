# Anexo. MongoDB desde Python

!!! note "Material de ampliación"
    La unidad se trabaja y se evalúa con Java. Este anexo muestra que las mismas ideas sirven en otro lenguaje.

!!! example "Descarga de este anexo"
    - [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip): cinco ejemplos progresivos y un pequeño componente de acceso a datos

En los apartados anteriores has trabajado con MongoDB desde la consola y desde Java. Ahora harás lo mismo desde **Python**. No hay conceptos nuevos de bases de datos: cambian la sintaxis y la forma de preparar el proyecto. Comparar ambos lenguajes ayuda a distinguir qué pertenece a MongoDB y qué pertenece a Java.

Al terminar sabrás:

- Preparar un proyecto de Python con su entorno virtual y el driver oficial.
- Conectar con el servidor y controlar los errores.
- Insertar, consultar, modificar y borrar documentos.
- Resumir datos con tuberías de agregación y crear índices.
- Separar el acceso a datos en un componente.

## 1. La misma base de datos, otro lenguaje

El servidor MongoDB no sabe en qué lenguaje está escrito el programa que le habla. Cada lenguaje usa su propio **driver**, una librería que traduce las llamadas del programa al protocolo que entiende el servidor. El driver oficial para Python se llama **PyMongo**.

![Java, Python y mongosh usan el mismo servidor](img/python-driver.svg){ width="760" }

Como los datos están en el servidor, un documento insertado desde Python se puede leer desde Java o desde `mongosh`. La jerarquía que ya conoces tampoco cambia:

```text
MongoClient ──► base de datos ──► colección ──► documentos
 cliente["biblioteca_demo_python"]["libros"].find_one()
```

Los ejemplos de este anexo usan su propia base, `biblioteca_demo_python`, para no alterar los datos de los apartados anteriores.

## 2. Lo imprescindible de Python viniendo de Java

No hace falta dominar Python para seguir el anexo. Estas son las diferencias que aparecen en los ejemplos.

| En Java | En Python | Comentario |
|---|---|---|
| `String nombre = "Ana";` | `nombre = "Ana"` | No se declara el tipo ni se usa `;` |
| `{ ... }` para delimitar bloques | `:` y sangrado | El sangrado es obligatorio |
| `Map<String, Object>` | `dict`: `{"anio": 1914}` | Diccionario de pares clave y valor |
| `List<String>` | `list`: `["novela"]` | Lista |
| `true`, `false`, `null` | `True`, `False`, `None` | Con mayúscula inicial |
| `"Hola " + nombre` | `f"Hola {nombre}"` | *f-string*: texto con valores dentro |
| `// comentario` | `# comentario` | |
| `try { } catch (E e) { }` | `try:` y `except E:` | |
| `try (var c = ...) { }` | `with ... as c:` | Cierra el recurso al salir |
| `main(String[] args)` | `if __name__ == "__main__":` | Se cumple al ejecutar el fichero |

El siguiente programa reúne varias de estas ideas. Todavía no usa MongoDB.

```python
def disponibles(libros):
    resultado = []
    for libro in libros:
        if libro["ejemplares"] > 0:
            resultado.append(libro["titulo"])
    return resultado


if __name__ == "__main__":
    libros = [{"titulo": "Niebla", "ejemplares": 4},
              {"titulo": "La tía Tula", "ejemplares": 0}]
    print(f"Disponibles: {disponibles(libros)}")
```

Su salida es:

```text
Disponibles: ['Niebla']
```

## 3. Preparar el entorno

Antes de programar necesitas el intérprete de Python, un espacio para las librerías del proyecto y el driver.

### 3.1. Comprobar Python

El **intérprete** es el programa que ejecuta los ficheros `.py`. Comprueba que está instalado y qué versión tienes. Utiliza Python 3.10 o posterior, porque el proyecto de ejemplo usa sintaxis de esa versión.

=== "Linux"

    ```bash
    python3 --version
    ```

=== "Windows"

    ```powershell
    py --version
    ```

### 3.2. El entorno virtual

Un **entorno virtual** es una carpeta, normalmente llamada `.venv`, con una copia independiente del entorno de Python para un solo proyecto. Las librerías se instalan dentro de ella y no se mezclan con las del sistema ni con las de otros proyectos. Cumple una función parecida a declarar las dependencias de cada proyecto Maven en su `pom.xml`.

![Un entorno virtual por proyecto](img/entorno-virtual.svg){ width="760" }

Descarga y descomprime [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip), abre una terminal en su carpeta y crea el entorno:

=== "Linux"

    ```bash
    python3 -m venv .venv
    ```

=== "Windows"

    ```powershell
    py -m venv .venv
    ```

??? note "Si en Linux aparece el error «ensurepip is not available»"
    Significa que a la instalación de Python le falta el módulo que añade `pip` al entorno. Con permisos de administrador se instala el paquete `python3-venv`. Sin esos permisos, crea el entorno sin `pip` y añádelo después:

    ```bash
    rm -rf .venv
    python3 -m venv --without-pip .venv
    wget https://bootstrap.pypa.io/get-pip.py
    .venv/bin/python get-pip.py
    ```

### 3.3. Instalar PyMongo

**`pip`** es el gestor de paquetes de Python: descarga librerías y las instala. El fichero `requirements.txt` del proyecto contiene la lista de librerías necesarias, en este caso solo `pymongo`.

=== "Linux"

    ```bash
    .venv/bin/python -m pip install -r requirements.txt
    .venv/bin/python -m pip show pymongo
    ```

=== "Windows"

    ```powershell
    .venv\Scripts\python.exe -m pip install -r requirements.txt
    .venv\Scripts\python.exe -m pip show pymongo
    ```

La segunda orden muestra la versión instalada. Al escribir la ruta del intérprete que está dentro de `.venv` te aseguras de usar las librerías del proyecto.

!!! warning "No instales el paquete `bson`"
    PyMongo ya incluye el módulo `bson`. En el repositorio de paquetes existe otro con el mismo nombre que es incompatible.

Si usas Visual Studio Code, elige el intérprete de `.venv` con la orden **Python: Select Interpreter** de la paleta de comandos.

## 4. Conectar con el servidor

Con el entorno preparado, el primer programa comprueba la conexión. El fichero `conexion.py`, incluido en [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip), reúne los datos de conexión para que los demás ejemplos no los repitan:

```python
from pymongo import MongoClient

URI = "mongodb://localhost:27017"
BASE = "biblioteca_demo_python"


def crear_cliente():
    """Devuelve un cliente que espera al servidor 3 segundos como máximo."""
    return MongoClient(URI, serverSelectionTimeoutMS=3000)
```

La **URI** es la misma que en Java. El parámetro `serverSelectionTimeoutMS` indica, en milisegundos, cuánto esperar a que aparezca un servidor; si no se indica, son 30 segundos.

Crear el `MongoClient` **no garantiza** que haya conexión: el cliente conecta en segundo plano y el error aparece en la primera operación. Por eso `01_conexion.py` envía un `ping`:

```python
with crear_cliente() as cliente:
    try:
        cliente.admin.command("ping")
    except ServerSelectionTimeoutError:
        print("No se puede conectar. ¿Está arrancado mongod?")
        return

    print("Conexión correcta")
    print("Versión del servidor:", cliente.server_info()["version"])
    print("Bases de datos:", cliente.list_database_names())
```

Línea a línea:

| Instrucción | Qué hace |
|---|---|
| `with crear_cliente() as cliente` | Crea el cliente y lo cierra al salir del bloque |
| `cliente.admin.command("ping")` | Pide una respuesta mínima al servidor |
| `except ServerSelectionTimeoutError` | Se ejecuta si no aparece ningún servidor a tiempo |
| `cliente.list_database_names()` | Devuelve una lista con los nombres de las bases |

Ejecútalo con el servidor arrancado:

=== "Linux"

    ```bash
    .venv/bin/python 01_conexion.py
    ```

=== "Windows"

    ```powershell
    .venv\Scripts\python.exe 01_conexion.py
    ```

El resto de ejemplos se ejecuta igual, cambiando el nombre del fichero.

!!! tip "Un cliente por aplicación"
    Como en Java, `MongoClient` gestiona un grupo de conexiones. Se crea una vez, se comparte y se cierra al terminar.

## 5. Documentos: diccionarios de Python

En Java un documento es un objeto `Document`. En Python es directamente un **diccionario** (`dict`), por lo que el código se parece mucho a las órdenes de `mongosh`. PyMongo convierte el diccionario a BSON al guardarlo y hace la conversión inversa al leerlo.

![Conversión entre diccionario y BSON](img/python-bson.svg){ width="760" }

### 5.1. Correspondencia de tipos

Cada valor se guarda con un tipo BSON según el tipo que tenga en Python.

| Python | BSON | Ejemplo |
|---|---|---|
| `str` | string | `"Ana Ruiz"` |
| `int` | int o long | `21` |
| `float` | double | `12.5` |
| `bool` | bool | `True` |
| `None` | null | `None` |
| `list` | array | `["lectura", "ajedrez"]` |
| `dict` | documento embebido | `{"ciudad": "Madrid"}` |
| `datetime.datetime` | date | `datetime(2026, 10, 1, tzinfo=timezone.utc)` |
| `bson.ObjectId` | objectId | `ObjectId()` |

Para las fechas usa `datetime`: un objeto `date` sin hora no se puede guardar. MongoDB almacena las fechas en UTC y, con la configuración por defecto, al leerlas se obtienen sin la información de zona horaria.

### 5.2. Leer los campos

Se accede a un campo con corchetes. En los documentos embebidos y en los arrays se encadenan los accesos. Si el campo puede no existir, `get` evita el error.

```python
leido = socios.find_one({"_id": resultado.inserted_id})

leido["nombre"]                  # 'Ana Ruiz'
leido["direccion"]["ciudad"]     # 'Madrid'
leido["aficiones"][0]            # 'lectura'
leido.get("email", "no tiene")   # 'no tiene'
leido["email"]                   # error KeyError: el campo no existe
```

### 5.3. El identificador `ObjectId`

Si el documento no tiene `_id`, PyMongo genera un `ObjectId` y **lo añade al diccionario original** antes de enviarlo. Un `ObjectId` no es un texto: para buscar a partir de su representación escrita hay que reconstruirlo.

```python
from bson import ObjectId

texto = str(resultado.inserted_id)              # 24 caracteres
socios.find_one({"_id": texto})                 # None: busca un texto
socios.find_one({"_id": ObjectId(texto)})       # encuentra el documento
```

El ejemplo completo está en `02_documentos.py`, dentro de [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip).

## 6. Insertar documentos

Los métodos se llaman como en Java, pero escritos al estilo de Python: palabras en minúscula separadas por guion bajo (*snake_case*). `insert_one` guarda un documento e `insert_many` una lista. Ambos devuelven un objeto con los identificadores.

```python
resultado = libros.insert_one(nuevo)
print("Insertado:", resultado.inserted_id)

varios = libros.insert_many([
    {"_id": "L010", "titulo": "San Manuel Bueno, mártir", "anio": 1931, "ejemplares": 1},
    {"_id": "L011", "titulo": "Insolación", "anio": 1889, "ejemplares": 2},
])
print("Insertados:", varios.inserted_ids)
```

Repetir un `_id` en `insert_one` provoca la excepción `DuplicateKeyError`, que se puede capturar (con `insert_many` la excepción es `BulkWriteError`):

```python
from pymongo.errors import DuplicateKeyError

try:
    libros.insert_one(nuevo)
except DuplicateKeyError:
    print("L009 ya existe: no se repite")
```

## 7. Consultar documentos

Los ejemplos de esta sección están en `04_consultas.py` y parten de los 8 libros de la biblioteca, que carga el módulo `datos.py`. Los dos ficheros vienen en [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip).

### 7.1. Uno o varios: el cursor

`find_one` devuelve **un diccionario**, o `None` si no hay coincidencias. `find` devuelve un **cursor**: un objeto que va pidiendo los documentos al servidor a medida que se recorre.

![Funcionamiento de un cursor](img/cursor.svg){ width="760" }

```python
libro = libros.find_one({"_id": "L006"})
if libro is not None:
    print(libro["titulo"])

for libro in libros.find({"anio": {"$gt": 1900}}):
    print(libro["titulo"])
```

La salida de estas instrucciones es:

```text
Niebla
Niebla
La tía Tula
Nada
```

Un cursor solo se puede recorrer una vez. Si necesitas los resultados varias veces, guárdalos con `list(libros.find(...))`, siempre que sean pocos.

### 7.2. Filtros

Los filtros se escriben como diccionarios, con los mismos operadores que en la consola. En Python las claves y los operadores van **siempre entre comillas**.

| Qué se busca | Filtro | Resultado con los 8 libros |
|---|---|---|
| Posteriores a 1900 | `{"anio": {"$gt": 1900}}` | Niebla, La tía Tula, Nada |
| De Unamuno (campo embebido) | `{"autor.nombre": "Miguel de Unamuno"}` | Niebla, La tía Tula |
| Con un género (array) | `{"generos": "realismo"}` | 4 libros |
| Dos condiciones a la vez | `{"autor.nombre": "Benito Pérez Galdós", "ejemplares": {"$gt": 0}}` | Marianela, Misericordia |
| Una u otra | `{"$or": [{"anio": {"$lt": 1880}}, {"paginas": {"$gt": 1000}}]}` | Marianela, Fortunata y Jacinta |
| Entre varios valores | `{"_id": {"$in": ["L002", "L006"]}}` | La Regenta, Niebla |
| Que tienen un campo | `{"premio": {"$exists": True}}` | Nada |
| Texto que empieza así | `{"titulo": {"$regex": "^La "}}` | La Regenta, La tía Tula |

### 7.3. Proyección, orden y paginación

El segundo parámetro de `find` es la **proyección**: indica qué campos se devuelven. Un `1` incluye el campo y un `0` lo excluye.

```python
for documento in libros.find({"anio": {"$gt": 1900}}, {"_id": 0, "titulo": 1, "anio": 1}):
    print(documento)
```

```text
{'titulo': 'Niebla', 'anio': 1914}
{'titulo': 'La tía Tula', 'anio': 1921}
{'titulo': 'Nada', 'anio': 1945}
```

Sobre el cursor se encadenan `sort` (ordenar), `skip` (saltar) y `limit` (limitar). El sentido del orden se indica con `ASCENDING` o `DESCENDING`.

```python
from pymongo import ASCENDING, DESCENDING

libros.find().sort("paginas", DESCENDING).limit(3)       # los tres más largos

pagina, tamano = 2, 3
libros.find().sort("anio", ASCENDING).skip((pagina - 1) * tamano).limit(tamano)
```

Para ordenar por varios campos se pasa una lista de parejas: `sort([("autor.nombre", ASCENDING), ("anio", DESCENDING)])`.

### 7.4. Contar y obtener valores distintos

Para saber cuántos documentos cumplen un filtro no hace falta traerlos. `distinct` devuelve los valores diferentes de un campo.

```python
libros.count_documents({"ejemplares": 0})    # 2
libros.count_documents({})                   # todos
libros.distinct("autor.nombre")              # cinco autores
```

## 8. Modificar y borrar

Los ejemplos de esta sección corresponden a `03_crud.py`, incluido en [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip).

### 8.1. Modificar campos

Una modificación tiene dos partes: el **filtro**, que elige documentos, y los **operadores de actualización**, que describen el cambio.

| Operador | Qué hace | Ejemplo |
|---|---|---|
| `$set` | Asigna un valor | `{"$set": {"destacado": True}}` |
| `$inc` | Suma una cantidad (negativa para restar) | `{"$inc": {"ejemplares": 2}}` |
| `$push` | Añade a un array | `{"$push": {"generos": "clásico"}}` |
| `$pull` | Quita de un array | `{"$pull": {"generos": "clásico"}}` |
| `$unset` | Elimina un campo | `{"$unset": {"destacado": ""}}` |

`update_one` modifica el primer documento que cumple el filtro y `update_many` todos. El resultado informa de lo ocurrido:

```python
galdos = {"autor.nombre": "Benito Pérez Galdós"}
for intento in (1, 2):
    r = libros.update_many(galdos, {"$set": {"destacado": True}})
    print("Intento", intento, "->", r.matched_count, "encontrados,", r.modified_count, "modificados")
```

```text
Intento 1 -> 3 encontrados, 3 modificados
Intento 2 -> 3 encontrados, 0 modificados
```

La segunda vez los documentos se encuentran, pero ya tenían ese valor: `matched_count` cuenta los que cumplen el filtro y `modified_count` los que han cambiado.

### 8.2. Insertar si no existe y sustituir

Con `upsert=True` la operación modifica el documento si existe y lo inserta si no. El operador `$setOnInsert` asigna valores solo en el caso de la inserción. Por su parte, `replace_one` sustituye el documento completo, conservando el `_id`, y no admite operadores.

```python
r = libros.update_one({"_id": "L012"},
                      {"$set": {"titulo": "Doña Perfecta"}, "$setOnInsert": {"ejemplares": 1}},
                      upsert=True)
print(r.upserted_id)        # L012: no existía, se ha insertado

libros.replace_one({"_id": "L012"},
                   {"titulo": "Doña Perfecta", "anio": 1876, "ejemplares": 3})
```

### 8.3. Modificar y obtener el documento

Para registrar un préstamo conviene comprobar que quedan ejemplares y restar uno **en la misma operación**, de modo que dos programas no puedan prestar el último ejemplar a la vez. `find_one_and_update` lo hace y devuelve el documento.

```python
from pymongo import ReturnDocument

prestado = libros.find_one_and_update(
    {"_id": "L006", "ejemplares": {"$gt": 0}},
    {"$inc": {"ejemplares": -1}},
    return_document=ReturnDocument.AFTER)
```

Si ningún documento cumple el filtro devuelve `None`. Con `ReturnDocument.AFTER` se obtiene el estado posterior al cambio.

### 8.4. Borrar

`delete_one` y `delete_many` devuelven en `deleted_count` cuántos documentos han eliminado. Borrar algo que no existe no es un error: el contador vale cero.

```python
libros.delete_one({"_id": "L012"}).deleted_count       # 1
libros.delete_many({"ejemplares": 0}).deleted_count    # 2
libros.delete_one({"_id": "XXX"}).deleted_count        # 0
```

!!! danger "Filtro vacío"
    `delete_many({})` borra todos los documentos de la colección. `drop()` elimina además la colección y sus índices.

## 9. Agregación e índices

Cuando no basta con recuperar documentos y hay que **resumirlos** o combinarlos, se usa una tubería de agregación. En Python es una lista de diccionarios, una por etapa. Los ejemplos están en `05_agregacion.py`, dentro de [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip).

### 9.1. Agrupar

La etapa `$group` reúne los documentos que comparten un valor y calcula totales; `$sort` ordena el resultado.

```python
por_autor = [
    {"$group": {"_id": "$autor.nombre",
                "libros": {"$sum": 1},
                "paginas": {"$sum": "$paginas"}}},
    {"$sort": {"libros": -1, "_id": 1}},
]
for fila in libros.aggregate(por_autor):
    print(f"{fila['_id']:<22} libros: {fila['libros']}   páginas: {fila['paginas']:>5}")
```

```text
Benito Pérez Galdós    libros: 3   páginas:  1624
Miguel de Unamuno      libros: 2   páginas:   420
Carmen Laforet         libros: 1   páginas:   280
Emilia Pardo Bazán     libros: 1   páginas:   320
Leopoldo Alas          libros: 1   páginas:   700
```

Dentro de la f-string, `:<22` alinea el texto a la izquierda en 22 caracteres y `:>5` alinea el número a la derecha en 5.

### 9.2. Separar arrays y unir colecciones

`$unwind` genera un documento por cada elemento de un array, y así se puede contar por género. `$lookup` busca en otra colección los documentos relacionados.

```python
por_genero = [
    {"$unwind": "$generos"},
    {"$group": {"_id": "$generos", "total": {"$sum": 1}}},
    {"$sort": {"total": -1, "_id": 1}},
]

con_libro = [
    {"$lookup": {"from": "libros", "localField": "libro_id",
                 "foreignField": "_id", "as": "libro"}},
    {"$unwind": "$libro"},
]
for fila in prestamos.aggregate(con_libro):
    print(fila["socio"], "tiene", fila["libro"]["titulo"])
```

### 9.3. Índices

Un **índice** acelera las búsquedas por un campo. Si además es **único**, el servidor rechaza valores repetidos.

```python
libros.create_index("titulo", unique=True)

try:
    libros.insert_one({"_id": "L100", "titulo": "Niebla"})
except DuplicateKeyError:
    print("Ya hay un libro con ese título")
```

## 10. Control de errores

Las excepciones del driver forman una jerarquía. Capturar una clase superior incluye las que cuelgan de ella.

```text
PyMongoError                        cualquier error del driver
├── ConnectionFailure               problemas de comunicación
│   └── AutoReconnect
│       └── ServerSelectionTimeoutError    no aparece ningún servidor
└── OperationFailure                el servidor rechaza la operación
    ├── BulkWriteError                 fallo en una escritura múltiple
    └── WriteError
        └── DuplicateKeyError              clave repetida
```

Se capturan primero las excepciones concretas y al final la general:

```python
from pymongo.errors import DuplicateKeyError, PyMongoError, ServerSelectionTimeoutError

try:
    libros.insert_one(nuevo)
except DuplicateKeyError:
    print("Ese código ya existe")
except ServerSelectionTimeoutError:
    print("No hay conexión con el servidor")
except PyMongoError as error:
    print("Error de base de datos:", error)
```

## 11. Un componente de acceso a datos

En el [apartado 5.6](06-componente.md) separaste el acceso a datos de la aplicación. La misma idea se aplica en Python. La carpeta `componente` de [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip) contiene este diseño:

```mermaid
classDiagram
    class LibroDao {
        <<abstracta>>
        crear(libro)
        buscar(codigo)
        listar()
        cambiar_ejemplares(codigo, n)
        borrar(codigo)
    }
    LibroDao <|-- MongoLibroDao
    LibroDao <|-- MemoriaLibroDao
    MongoLibroDao ..> Libro
    MemoriaLibroDao ..> Libro
```

| Fichero | Contenido |
|---|---|
| `libro.py` | La clase `Libro` |
| `libro_dao.py` | El contrato: qué operaciones existen |
| `mongo_libro_dao.py` | Implementación con MongoDB |
| `memoria_libro_dao.py` | Implementación con un diccionario |
| `pruebas.py` | Comprobaciones válidas para ambas |
| `main.py` | Elige la implementación y ejecuta las pruebas |

### 11.1. Modelo y contrato

El decorador `@dataclass` genera el constructor y la comparación de objetos, de forma parecida a un `record` de Java. El contrato es una **clase abstracta** (`ABC`), que cumple el papel de la interfaz.

```python
@dataclass
class Libro:
    codigo: str
    titulo: str
    autor: str
    ejemplares: int = 0
    generos: list[str] = field(default_factory=list)


class LibroDao(ABC):

    @abstractmethod
    def crear(self, libro: Libro) -> bool:
        """Guarda el libro. Devuelve False si el código ya existe."""
```

Las anotaciones como `: str` o `-> bool` documentan los tipos. Python no los comprueba al ejecutar.

### 11.2. La traducción entre objetos y documentos

Solo `MongoLibroDao` conoce la forma del documento. Recibe la colección en el constructor, lo que se llama **inyección de dependencias**. El parámetro `self` es la referencia al propio objeto, como `this` en Java.

```python
class MongoLibroDao(LibroDao):

    def __init__(self, coleccion):
        self._coleccion = coleccion

    def buscar(self, codigo):
        documento = self._coleccion.find_one({"_id": codigo})
        return None if documento is None else self._a_libro(documento)

    @staticmethod
    def _a_documento(libro):
        return {"_id": libro.codigo, "titulo": libro.titulo, "autor": {"nombre": libro.autor},
                "ejemplares": libro.ejemplares, "generos": list(libro.generos)}
```

Un nombre que empieza por guion bajo indica, por convenio, que es de uso interno.

### 11.3. Probarlo

Las dos implementaciones pasan las mismas pruebas. Con el argumento `memoria` no se usa el servidor.

=== "Linux"

    ```bash
    .venv/bin/python componente/main.py
    .venv/bin/python componente/main.py memoria
    ```

=== "Windows"

    ```powershell
    .venv\Scripts\python.exe componente/main.py
    .venv\Scripts\python.exe componente/main.py memoria
    ```

La salida con la implementación en memoria es:

```text
Implementación en memoria
OK    crear un libro
OK    no repetir el código
OK    recuperar lo guardado
OK    buscar uno que no existe
OK    cambiar ejemplares
OK    listar
OK    borrar
OK    borrar dos veces
Fallos: 0
```

## 12. Equivalencias: consola, Java y Python

La tabla permite pasar de un entorno a otro.

| Operación | `mongosh` | Java | Python |
|---|---|---|---|
| Colección | `db.libros` | `db.getCollection("libros")` | `db["libros"]` |
| Insertar uno | `insertOne` | `insertOne` | `insert_one` |
| Insertar varios | `insertMany` | `insertMany` | `insert_many` |
| Buscar uno | `findOne(f)` | `find(f).first()` | `find_one(f)` |
| Buscar varios | `find(f)` | `find(f)` | `find(f)` |
| Filtro «mayor que» | `{anio: {$gt: 1900}}` | `Filters.gt("anio", 1900)` | `{"anio": {"$gt": 1900}}` |
| Ordenar | `sort({anio: -1})` | `sort(Sorts.descending("anio"))` | `sort("anio", DESCENDING)` |
| Contar | `countDocuments(f)` | `countDocuments(f)` | `count_documents(f)` |
| Modificar | `updateOne` | `updateOne` | `update_one` |
| Sustituir | `replaceOne` | `replaceOne` | `replace_one` |
| Borrar | `deleteOne` | `deleteOne` | `delete_one` |
| Agregar | `aggregate([...])` | `aggregate(List.of(...))` | `aggregate([...])` |
| Crear índice | `createIndex` | `createIndex` | `create_index` |

## 13. Errores habituales al empezar

Antes de dar por mala la conexión o el código, revisa esta lista.

| Síntoma | Causa probable |
|---|---|
| `ModuleNotFoundError: No module named 'pymongo'` | Ejecutas con un intérprete distinto del de `.venv` |
| `externally-managed-environment` al usar `pip` | Intentas instalar en el Python del sistema; usa el entorno virtual |
| `ServerSelectionTimeoutError` | El servidor no está arrancado o la URI no es correcta |
| `NameError: name 'true' is not defined` | En Python es `True`; igual con `False` y `None` |
| `KeyError` al leer un campo | El documento no tiene ese campo; usa `get` |
| `TypeError: 'NoneType' object is not subscriptable` | `find_one` no ha encontrado nada |
| `update only works with $ operators` | Falta `$set` en una actualización |
| La segunda vez que recorres un cursor no sale nada | El cursor ya está agotado |
| Un filtro por `_id` no encuentra nada | Comparas un texto con un `ObjectId` |

## 14. El proyecto descargable

El ZIP [`mongo-python`](../descargas/ut5/anexo/mongo-python.zip) reúne el código del anexo. Conviene seguir los ejemplos en orden.

| Fichero | Qué muestra |
|---|---|
| `conexion.py` | URI y creación del cliente |
| `datos.py` | Los 8 libros y su carga |
| `01_conexion.py` | Comprobar la conexión |
| `02_documentos.py` | Tipos de datos y `ObjectId` |
| `03_crud.py` | Insertar, modificar y borrar |
| `04_consultas.py` | Filtros, proyección, orden y recuentos |
| `05_agregacion.py` | Agrupaciones, `$lookup` e índices |
| `componente/` | Componente de acceso a datos con pruebas |

!!! info "Se pueden repetir"
    Cada programa vacía las colecciones que utiliza antes de empezar, así que obtendrás el mismo resultado las veces que lo ejecutes.

## 15. Propuestas de trabajo

Estas actividades sirven para comprobar que puedes escribir código propio a partir de los ejemplos de [`mongo-python` (ZIP)](../descargas/ut5/anexo/mongo-python.zip).

1. Muestra título y año de los libros con menos de 300 páginas, del más antiguo al más reciente.
2. Escribe una función que reciba un género y devuelva cuántos ejemplares disponibles suman sus libros.
3. Registra la devolución de un libro y muestra los ejemplares que quedan.
4. Obtén, mediante agregación, el libro más largo de cada autor.
5. Añade al componente un método `buscar_por_autor` en las dos implementaciones y una prueba para él.

## 16. Comprueba lo aprendido

1. ¿Qué es un entorno virtual y qué problema evita?
2. ¿Por qué el programa envía un `ping` después de crear el cliente?
3. ¿Qué devuelven `find_one` y `find` cuando no hay coincidencias?
4. ¿En qué se diferencian `matched_count` y `modified_count`?
5. ¿Qué cambiarías en la aplicación para pasar de la implementación en memoria a la de MongoDB?
