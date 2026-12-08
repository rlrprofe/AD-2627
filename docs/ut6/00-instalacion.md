# Preparar el equipo

Antes de empezar a practicar necesitas instalar la base de datos en tu equipo. En este apartado verás qué programas intervienen, cómo instalarlos en Linux y en Windows y cómo comprobar que funcionan.

## 1. Qué vas a instalar

PostgreSQL sigue el esquema **cliente–servidor**, igual que MongoDB en la unidad anterior. Un programa, el **servidor**, guarda los datos y atiende peticiones. Otros programas, los **clientes**, se conectan a él para pedirle que lea o modifique información.

![psql, un cliente gráfico y tu programa Java se conectan al servidor PostgreSQL](img/cliente-servidor-pg.svg)

| Programa | Función | ¿Obligatorio? |
|---|---|---|
| **PostgreSQL** (servidor) | Guarda los datos | Sí |
| **`psql`** | Cliente de consola para escribir órdenes SQL | Sí |
| **JDK 21 y Maven** | Compilar y ejecutar los programas Java | Sí |
| **DBeaver o pgAdmin** | Cliente gráfico para ver los datos | No |

Los ejemplos funcionan con cualquier versión desde la **14** en adelante. No importa cuál instales: lo que veremos es igual en todas.

Tres términos que aparecerán continuamente:

- **`localhost`** es el nombre con el que un equipo se refiere a sí mismo. También se escribe con la dirección `127.0.0.1`.
- Un **puerto** es un número que distingue los distintos servicios de un equipo. PostgreSQL usa por defecto el **5432**.
- Un **rol** es un usuario de la base de datos. Crearemos el rol `alumno` para trabajar, de modo que no uses el administrador (`postgres`) en tus prácticas.

## 2. Instalación

Elige la pestaña de tu sistema operativo. Si el equipo es del centro y no tienes permisos de administrador, pide al profesor que instale PostgreSQL y crea tu rol y tu base de datos siguiendo los pasos 3 y 4 de la pestaña de Linux.

=== "Linux"

    Estas órdenes sirven para Ubuntu, Pop!_OS, Debian y distribuciones derivadas. Necesitan `sudo`.

    **Paso 1. Instala el servidor y el cliente**

    El paquete `postgresql` instala el servidor, el cliente `psql` y arranca el servicio. Se instala la versión que ofrezca tu distribución.

    ```bash
    sudo apt update
    sudo apt install postgresql
    ```

    **Paso 2. Comprueba que el servicio está en marcha**

    ```bash
    systemctl status postgresql
    ```

    Debe indicar `active`. Sal de la pantalla con la tecla `q`.

    **Paso 3. Crea tu rol**

    Al instalarse, PostgreSQL crea un rol administrador llamado `postgres`, ligado al usuario del mismo nombre del sistema. Con `sudo -u postgres` ejecutas la orden como ese usuario. Pedirá la contraseña que quieras darle a `alumno` (elige una que recuerdes y que no uses en otros servicios).

    ```bash
    sudo -u postgres createuser --createdb --pwprompt alumno
    ```

    **Paso 4. Crea la base de datos de la biblioteca**

    ```bash
    createdb -h localhost -U alumno biblioteca
    ```

    Te pedirá la contraseña de `alumno`. La opción `-h localhost` es importante: indica que te conectas por red al servidor, que es como lo hará también Java.

=== "Windows"

    En Windows el servidor se instala como **servicio**: un programa que arranca solo y funciona en segundo plano.

    **Paso 1. Descarga el instalador**

    Entra en [postgresql.org/download/windows](https://www.postgresql.org/download/windows/) y descarga el instalador para Windows x86-64.

    **Paso 2. Ejecuta el instalador**

    Acepta las opciones que propone, con estas indicaciones:

    - Componentes: deja marcados **PostgreSQL Server**, **pgAdmin 4** y **Command Line Tools**. No necesitas Stack Builder.
    - **Contraseña**: te pide la del administrador `postgres`. Elige una que recuerdes y anótala.
    - **Puerto**: deja el **5432**.
    - Idioma (*locale*): deja el predeterminado.

    **Paso 3. Haz que `psql` funcione en PowerShell**

    Abre PowerShell y añade a la sesión la carpeta de los programas de PostgreSQL. Sustituye `18` por la versión que hayas instalado.

    ```powershell
    $env:Path += ";C:\Program Files\PostgreSQL\18\bin"
    psql --version
    ```

    Debe mostrar la versión. Esta orden solo vale para la ventana actual: si quieres que sea permanente, añade esa carpeta a la variable `Path` en *Configuración → Sistema → Acerca de → Configuración avanzada del sistema → Variables de entorno*.

    **Paso 4. Crea tu rol y la base de datos**

    Con la contraseña del administrador que elegiste en el instalador, crea el rol `alumno` (te pedirá la contraseña que quieras darle) y la base de datos:

    ```powershell
    createuser -h localhost -U postgres --createdb --pwprompt alumno
    createdb -h localhost -U alumno biblioteca
    ```

    El primer comando pide dos veces la nueva contraseña y después la de `postgres`. El segundo pide la de `alumno`.

    !!! tip "Si los acentos salen mal"
        Si `psql` muestra símbolos extraños en lugar de tildes, ejecuta antes `$env:PGCLIENTENCODING = "UTF8"` en esa ventana.

!!! info "Alternativa con Docker"
    Si ya usas Docker, puedes tener el servidor sin instalarlo en el sistema. Este comando crea el rol `alumno` y la base de datos `biblioteca` en un contenedor. Cambia `CAMBIAR_PASSWORD` por la contraseña que quieras.

    ```bash
    docker run --name pg-ad -e POSTGRES_USER=alumno -e POSTGRES_PASSWORD=CAMBIAR_PASSWORD \
      -e POSTGRES_DB=biblioteca -p 5432:5432 -d postgres:18
    ```

    Los datos desaparecen si borras el contenedor. Para detenerlo y arrancarlo: `docker stop pg-ad` y `docker start pg-ad`.

## 3. Cargar los datos de ejemplo

Los ejemplos de toda la unidad usan la misma biblioteca: 8 libros, 5 socios y 5 préstamos. Descarga y descomprime [`biblioteca-datos` (ZIP)](../descargas/ut6/biblioteca-datos.zip). Contiene dos scripts: `01-esquema.sql` crea las tablas y los tipos, y `02-datos.sql` inserta los datos.

Abre una terminal en la carpeta descomprimida y ejecuta:

```bash
psql -h localhost -U alumno -d biblioteca -f 01-esquema.sql -f 02-datos.sql
```

Al final aparece un recuento con 8 libros, 5 socios y 5 préstamos.

!!! warning "Los scripts borran y recrean las tablas"
    `01-esquema.sql` elimina las tablas de la biblioteca antes de crearlas, y `02-datos.sql` las vacía. Es lo que queremos para empezar de cero, pero no los ejecutes sobre una base de datos con información que quieras conservar.

## 4. Comprobar la instalación

Entra en la consola de PostgreSQL con tu rol y tu base de datos:

```bash
psql -h localhost -U alumno -d biblioteca
```

El indicador pasa a ser `biblioteca=>`. Escribe estas órdenes. Las que empiezan por barra invertida (`\`) son propias de `psql` y no llevan punto y coma.

```text
SELECT version();
\dt
\d socios
\q
```

La primera muestra la versión del servidor, `\dt` lista las tablas (`libros`, `prestamos` y `socios`), `\d socios` describe la tabla y `\q` sale de la consola.

!!! warning "Si no consigues conectar"
    | Mensaje | Causa probable |
    |---|---|
    | `connection refused` | El servidor no está en marcha. En Linux: `sudo systemctl start postgresql`. En Windows: abre *Servicios* y arranca `postgresql-x64-…`. |
    | `password authentication failed` | Contraseña incorrecta, o estás usando otro rol. |
    | `database "biblioteca" does not exist` | Falta el paso 4 de la instalación. |
    | `Peer authentication failed` (Linux) | Has omitido `-h localhost`. |
    | `psql: command not found` o *no se reconoce* | `psql` no está en el `PATH`. En Windows, repite el paso 3. |

## 5. Cliente gráfico (opcional)

[DBeaver Community](https://dbeaver.io/download/) y **pgAdmin** (que se instala con PostgreSQL en Windows) permiten ver bases de datos, tablas y filas en una ventana. Se conectan al servidor `localhost`, puerto `5432`, con la base de datos `biblioteca` y tu rol `alumno`. Son útiles para comprobar lo que hacen tus programas.

!!! warning "Solo para prácticas"
    Esta configuración está pensada para tu equipo, con el servidor escuchando solo en tu propio ordenador. **Nunca** uses una contraseña sencilla ni expongas un servidor PostgreSQL a la red sin protección.

## 6. Comprobar la conexión desde Java

Cuando `psql` funcione, prueba que también lo hace desde Java:

1. Descarga y descomprime el proyecto [`jdbc-conexion`](../descargas/ut6/04-jdbc/jdbc-conexion.zip).
2. Abre una terminal en su carpeta (la que contiene `pom.xml`).
3. Indica tu contraseña en una variable de entorno. En Linux: `export PG_PASSWORD="tu_contraseña"`. En PowerShell: `$env:PG_PASSWORD = "tu_contraseña"`.
4. Ejecuta:

    ```bash
    mvn -q clean compile exec:java
    ```

Debe aparecer el mensaje de conexión, la versión del servidor y la lista de tablas. El código se explica en el [apartado 6.4](04-jdbc.md).

!!! info "¿Por qué una variable de entorno?"
    Para que la contraseña no quede escrita en el código. Si al subir un proyecto a un repositorio público incluyes una contraseña, cualquiera podrá leerla.
