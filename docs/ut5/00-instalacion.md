# Preparar el equipo

Antes de empezar a practicar necesitas instalar la base de datos en tu equipo. En este apartado verás qué programas intervienen, cómo instalarlos en Linux y en Windows y cómo comprobar que funcionan.

## 1. Qué vas a instalar

MongoDB sigue el esquema **cliente–servidor**. Un programa, el **servidor**, guarda los datos y atiende peticiones. Otros programas, los **clientes**, se conectan a él para pedirle que lea o modifique información.

![mongosh, Compass y tu programa Java se conectan al servidor mongod](img/cliente-servidor.svg)

| Programa | Función | ¿Obligatorio? |
|---|---|---|
| **MongoDB Community Server** (`mongod`) | Servidor: guarda los datos | Sí |
| **MongoDB Shell** (`mongosh`) | Cliente de consola para escribir órdenes | Sí |
| **JDK 21 y Maven** | Compilar y ejecutar los programas Java | Sí |
| **MongoDB Compass** | Cliente gráfico para ver los datos | No |

Trabajaremos con MongoDB **8.0**.

Dos términos que aparecerán continuamente:

- **`localhost`** es el nombre con el que un equipo se refiere a sí mismo. También se escribe con la dirección `127.0.0.1`.
- Un **puerto** es un número que distingue los distintos servicios de un equipo. MongoDB usa por defecto el **27017**.

## 2. Instalación

Elige la pestaña de tu sistema operativo.

=== "Linux sin permisos de administrador"

    Esta forma descomprime MongoDB en tu carpeta personal, así que no necesita `sudo`. Los paquetes tienen formato **`tgz`**, un archivo comprimido propio de Linux.

    **Paso 1. Mira qué versión de Linux tienes**

    ```bash
    cat /etc/os-release
    ```

    Anota el valor de `VERSION_ID` (por ejemplo `22.04` o `24.04`).

    **Paso 2. Descarga los dos paquetes en formato `tgz`**

    - [MongoDB Community Server](https://www.mongodb.com/try/download/community): versión 8.0, plataforma *Ubuntu* de tu número de versión (x64), paquete `tgz`.
    - [MongoDB Shell](https://www.mongodb.com/try/download/shell): *Linux x64*, paquete `tgz`.

    **Paso 3. Descomprime en tu carpeta personal**

    La primera orden crea una carpeta para los programas y otra para los datos. El símbolo `~` representa tu carpeta personal.

    ```bash
    mkdir -p ~/mongo ~/mongo-datos
    tar -xzf ~/Descargas/mongodb-linux-*.tgz -C ~/mongo
    tar -xzf ~/Descargas/mongosh-*.tgz -C ~/mongo
    ```

    Si tu carpeta de descargas se llama `Downloads`, cambia el nombre en las órdenes.

    **Paso 4. Arranca el servidor**

    Con `--dbpath` indicas dónde guardar los datos, y con `--bind_ip` que solo acepte conexiones desde tu propio equipo. Deja esta terminal abierta: mientras lo esté, el servidor funciona.

    ```bash
    ~/mongo/mongodb-linux-*/bin/mongod --dbpath ~/mongo-datos --bind_ip 127.0.0.1
    ```

    **Paso 5. Abre otra terminal y entra en la consola**

    ```bash
    ~/mongo/mongosh-*/bin/mongosh
    ```

    Para detener el servidor, pulsa Ctrl + C en su terminal.

    !!! warning "Si el servidor no arranca"
        | Mensaje | Causa probable |
        |---|---|
        | `Illegal instruction` | El procesador no tiene instrucciones AVX, que MongoDB necesita. Compruébalo con `grep -c avx /proc/cpuinfo`: si da `0`, avisa al profesor. |
        | `error while loading shared libraries` | Falta una librería del sistema. Debe instalarla un administrador. |
        | `Address already in use` | Ya hay un servidor en marcha en el puerto 27017. |

=== "Windows"

    En Windows el servidor se instala como **servicio**: un programa que arranca solo y funciona en segundo plano.

    1. Descarga el instalador `msi` de [MongoDB Community Server](https://www.mongodb.com/try/download/community) y elige la instalación **Complete**.
    2. Descarga e instala [MongoDB Shell](https://www.mongodb.com/try/download/shell).
    3. Abre una terminal nueva y escribe `mongosh`.

    Si no conecta, comprueba el servicio y arráncalo desde una terminal abierta como administrador:

    ```powershell
    net start MongoDB
    ```

## 3. Comprobar la instalación

Dentro de `mongosh`, envía un **ping**: una petición mínima que solo sirve para saber si el servidor responde. Después pide la lista de bases de datos.

```javascript
db.runCommand({ ping: 1 })
show dbs
```

La primera orden debe responder `ok: 1`. La segunda muestra las bases `admin`, `config` y `local`, que MongoDB usa para su propio funcionamiento.

## 4. Compass (opcional)

[MongoDB Compass](https://www.mongodb.com/try/download/compass) permite ver bases de datos, colecciones y documentos en una ventana gráfica. Se conecta con la dirección `mongodb://localhost:27017`. Es útil para comprobar lo que hacen tus programas.

!!! warning "Solo para prácticas"
    Esta instalación no pide usuario ni contraseña. Es válida en tu equipo y escuchando solo en `127.0.0.1`, pero **nunca** en un servidor accesible desde la red.

## 5. Comprobar la conexión desde Java

Cuando el servidor responda, prueba que también lo hace desde Java:

1. Descarga y descomprime el proyecto [`mongo-conexion`](../descargas/ut5/03-conexion/mongo-conexion.zip).
2. Abre una terminal en su carpeta (la que contiene `pom.xml`).
3. Ejecuta:

    ```bash
    mvn -q clean compile exec:java
    ```

Debe aparecer el mensaje de conexión y la lista de bases de datos. El código se explica en el [apartado 5.3](03-conexion.md).
