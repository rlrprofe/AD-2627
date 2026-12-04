# 4.4. Relaciones entre entidades

!!! abstract "Al terminar este apartado sabrás"
    - Modelar relaciones 1-1, 1-N y N-M con anotaciones.
    - Decidir cuál es el lado **propietario** y usar `mappedBy`.
    - Usar `cascade`, `orphanRemoval` y `FetchType` con criterio.

En SQL las tablas se relacionan con **claves foráneas**. En un ORM relacionamos **objetos**: usamos referencias y colecciones, no ids sueltos.

## 1. La idea que lo explica todo: el propietario

Entre dos objetos la relación puede recorrerse en dos sentidos, pero en las tablas solo hay **una** clave foránea. Hibernate necesita saber cuál de los dos lados manda sobre ella. Entendido esto, los tres tipos de relación son variaciones de la misma idea.

| Concepto | Significado |
|---|---|
| **Lado propietario** | El que controla la clave foránea. Lo que él tenga es lo que se guarda |
| **Lado inverso** | Lleva `mappedBy`. Solo permite navegar; no crea columnas |
| `mappedBy = "x"` | "Esta relación ya está definida en el atributo `x` de la otra clase" |

```mermaid
flowchart LR
    Q{"¿Qué tabla tiene<br/>la clave foránea?"} --> P["Su entidad es la PROPIETARIA<br/>@JoinColumn"]
    Q --> I["La otra es la INVERSA<br/>mappedBy"]
```

| Relación | Propietario | En la base de datos | Carga por defecto |
|---|---|---|---|
| `@OneToOne` | El que elijas (con `@JoinColumn`) | FK única | `EAGER` |
| `@ManyToOne` | Siempre él | FK en el lado "muchos" | `EAGER` |
| `@OneToMany(mappedBy)` | No | Nada | `LAZY` |
| `@ManyToMany` | El que lleva `@JoinTable` | Tabla intermedia | `LAZY` |

## 2. Uno a uno: `Persona` y `Dni`

Empezamos por el caso más sencillo: cada persona tiene un DNI y cada DNI pertenece a una persona. Mira primero las tablas y después las clases.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-1a1` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1a1-Java21.zip)

```mermaid
erDiagram
    personas ||--|| dnis : "dni_id"
    personas {
        bigint id PK
        string nombre
        bigint dni_id FK
    }
    dnis {
        bigint id PK
        string numero
    }
```

=== "Persona (propietaria)"

    ```java
    @Entity
    @Table(name = "personas")
    public class Persona {
        @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
        private Long id;

        @Column(nullable = false, length = 80)
        private String nombre;

        @OneToOne(cascade = CascadeType.ALL)
        @JoinColumn(name = "dni_id", unique = true)
        private Dni dni;

        public void asignarDni(Dni dni) {   // mantiene los dos lados
            this.dni = dni;
            if (dni != null) dni.setPersona(this);
        }
    }
    ```

=== "Dni (inversa)"

    ```java
    @Entity
    @Table(name = "dnis")
    public class Dni {
        @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
        private Long id;

        @Column(nullable = false, unique = true, length = 15)
        private String numero;

        @OneToOne(mappedBy = "dni")
        private Persona persona;
    }
    ```

`unique = true` declara que dos personas no pueden compartir DNI. Hibernate 7 ya genera esa restricción en un `@OneToOne`; si creas las tablas a mano, incluye `UNIQUE` en el script.

La demo hace: `persist(persona)` (se guarda también el DNI), lectura navegando en los dos sentidos y `remove(persona)` (se borra también el DNI).

??? question "Si haces solo `dni.setPersona(p)`, ¿se guarda la relación?"
    No. `Dni` es el lado inverso: lo que se guarda es lo que diga `Persona.dni`.

## 3. Cascadas

En el ejemplo anterior bastaba guardar la persona para que se guardara su DNI. Eso no ocurre por sí solo: lo produce `cascade`, que conviene entender antes de pasar a relaciones con colecciones.

`cascade` indica qué operaciones se **propagan** a la entidad relacionada.

| Tipo | Se propaga |
|---|---|
| `PERSIST` | Guardar |
| `MERGE` | Fusionar objetos separados |
| `REMOVE` | Borrar |
| `REFRESH` | Recargar desde la BD |
| `DETACH` | Separar del contexto |
| `ALL` | Todas las anteriores |

```java
@OneToOne(cascade = { CascadeType.PERSIST, CascadeType.MERGE })  // sin borrado en cascada
```

!!! tip "Criterio"
    Usa cascada desde el **padre** hacia lo que **depende** de él. Si el otro objeto tiene vida propia, no uses `REMOVE`.

## 4. Uno a muchos: `Cliente` y `Pedido`

Es la relación más frecuente. La novedad respecto al 1-1 es que un lado guarda una **colección**, y hay que mantener coherentes los dos lados.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-1aN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1aN-Java21.zip)

```mermaid
erDiagram
    clientes ||--o{ pedidos : "cliente_id"
```

La clave foránea está **siempre en el lado "muchos"**: `Pedido` es el propietario.

=== "Pedido (propietario)"

    ```java
    @ManyToOne(optional = false, fetch = FetchType.LAZY)
    @JoinColumn(name = "cliente_id", nullable = false)
    private Cliente cliente;
    ```

=== "Cliente (inverso)"

    ```java
    @OneToMany(mappedBy = "cliente", cascade = CascadeType.ALL,
               orphanRemoval = true, fetch = FetchType.LAZY)
    private List<Pedido> pedidos = new ArrayList<>();

    public void addPedido(Pedido p) {
        pedidos.add(p);
        p.setCliente(this);      // lado propietario
    }

    public void removePedido(Pedido p) {
        pedidos.remove(p);
        p.setCliente(null);
    }
    ```

```java
Cliente c = new Cliente("Ana", "ana@demo.es");
c.addPedido(new Pedido("Pedido 1: Portátil"));
c.addPedido(new Pedido("Pedido 2: Ratón"));
em.persist(c);           // cascada: se insertan los tres
```

### `orphanRemoval` frente a `REMOVE`

| | Se borra el hijo cuando... |
|---|---|
| `CascadeType.REMOVE` | borras el **padre** |
| `orphanRemoval = true` | lo **quitas de la colección** del padre (o borras el padre) |

??? question "Con `orphanRemoval = true`, ¿qué SQL provoca `cliente.removePedido(p1)` seguido de `commit`?"
    Un `DELETE` del pedido, aunque no llames a `em.remove(p1)`.

## 5. Muchos a muchos: `Alumno` y `Asignatura`

Queda el caso en el que ninguno de los dos lados puede tener la clave foránea, porque ambos son "muchos". La solución es una tercera tabla.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-NaN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-NaN-Java21.zip)

```mermaid
erDiagram
    alumnos ||--o{ alumnos_asignaturas : alumno_id
    asignaturas ||--o{ alumnos_asignaturas : asignatura_id
```

=== "Alumno (propietario)"

    ```java
    @ManyToMany(cascade = {CascadeType.PERSIST, CascadeType.MERGE})
    @JoinTable(name = "alumnos_asignaturas",
        joinColumns = @JoinColumn(name = "alumno_id"),
        inverseJoinColumns = @JoinColumn(name = "asignatura_id"))
    private Set<Asignatura> asignaturas = new HashSet<>();

    public void addAsignatura(Asignatura a) {
        asignaturas.add(a);
        a.getAlumnos().add(this);
    }

    public void removeAsignatura(Asignatura a) {
        asignaturas.remove(a);
        a.getAlumnos().remove(this);
    }
    ```

=== "Asignatura (inversa)"

    ```java
    @ManyToMany(mappedBy = "asignaturas")
    private Set<Alumno> alumnos = new HashSet<>();
    ```

- Quitar una asignatura del alumno borra **una fila de la tabla intermedia**, no el alumno ni la asignatura.
- **No uses `CascadeType.REMOVE`**: borrarías datos compartidos con otros alumnos.
- Si la relación tiene datos propios (nota, fecha...), conviene crear una entidad intermedia (`Matricula`) con dos relaciones 1-N.

## 6. Relaciones y estados

Las relaciones enlazan con lo visto en el apartado anterior: lo que no se ha cargado no está disponible cuando el objeto queda separado.

Acceder a una relación `LAZY` de una entidad separada lanza `LazyInitializationException` (ver [4.3](03-estados.md)).

## 7. Cómo ejecutar los tres proyectos

Los tres se ponen en marcha igual.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-1a1` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1a1-Java21.zip)
    - [`jpa-demo-relacion-1aN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1aN-Java21.zip)
    - [`jpa-demo-relacion-NaN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-NaN-Java21.zip)

1. Crea la base de datos con `src/main/resources/sql/01_crear_bd.sql`.
2. Pon tu usuario y contraseña en `persistence.xml` (viene con `root`).
3. `mvn clean compile exec:java`

En la consola verás los mensajes de cada paso y el SQL que genera Hibernate. En Linux es habitual que `root` no pueda entrar con contraseña: usa otro usuario con permisos sobre la base de datos de la demo.

!!! warning "Repetir una demo"
    Cada script **borra** su base de datos si ya existe. Antes de repetir la demo N-M, ejecútalo de nuevo: el nombre de las asignaturas es único y, si no, la segunda ejecución falla.

## 8. Comprueba lo aprendido

??? question "1. En `Departamento` y `Empleado` (1-N), ¿quién lleva `@JoinColumn` y quién `mappedBy`?"
    `Empleado` lleva `@ManyToOne` y `@JoinColumn`; `Departamento`, `@OneToMany(mappedBy = "departamento")`.

??? question "2. ¿Por qué existen `addPedido` y `removePedido`?"
    Para actualizar los dos lados a la vez y que los objetos en memoria sean coherentes con la base de datos.

??? question "3. ¿Pondrías `REMOVE` de `Pedido` hacia `Cliente`?"
    No. Borrar un pedido borraría al cliente.

## Práctica guiada

Para poner en práctica este apartado, descarga **[Práctica: relaciones en la biblioteca (ZIP)](../descargas/ut4/practicas/practica-04-relaciones.zip)**. Incluye el enunciado paso a paso en PDF, el proyecto de partida y los scripts SQL.
