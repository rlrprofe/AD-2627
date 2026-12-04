# Actividades Aprendizaje Introducción a la persistencia con ORM

A continuación, se plantean unas actividades para repasar o complementar los conceptos vistos en la Introducción de esta unidad.

## Actividad 

**Clasificar ejemplos: ¿memoria o persistencia?**

- Una partida de un videojuego que desaparece al cerrar el juego.

- Un pedido de Amazon que puedes consultar al día siguiente.

- Un formulario que has rellenado en una web pero no has enviado.

- Un documento guardado en la nube.

- El contenido de una variable int en Java dentro de main.

## Actividad

Comparativa JDBC vs ORM en tabla

| **Aspecto**                  | **JDBC** | **ORM (Hibernate/JPA)** |
|------------------------------|----------|-------------------------|
| ¿Quién escribe el SQL?       |          |                         |
| Cantidad de código           |          |                         |
| Portabilidad entre SGBD      |          |                         |
| Curva de aprendizaje         |          |                         |
| Control fino del rendimiento |          |                         |
| Integración con POO          |          |                         |

## Actividad 

Vais a investigar cómo se diseña una aplicación Java en capas. El objetivo es que, al terminar, seáis capaces de explicar:

- Qué hace cada capa.

- Qué tipos de clases suele haber en cada una.

- Dónde se ubican tecnologías como JDBC y ORM (Hibernate/JPA).

**1. Elegid un caso de aplicación**

Podéis escoger uno de estos ejemplos (o proponer uno similar al profesor):

- Tienda online (productos, clientes, pedidos).

- Biblioteca (libros, socios, préstamos).

- Gestor de incidencias/tickets.

- Gestión de matrículas de un centro educativo.

**2. Investigad el modelo en capas**

Buscad información en internet sobre:

- Arquitectura en **3 capas** (presentación, negocio, datos).

- (Opcional) MVC y cómo se relaciona con las capas.

Resumid:

- Definición de cada capa.

- Qué tipo de clases/elementos suele haber en cada una (ejemplos de nombres de clases).

- Qué tecnologías se asocian a cada capa (por ejemplo: HTML/JS, controladores, servicios, DAOs, JDBC, ORM, etc.).

**3. Aplicadlo a vuestro caso**

Para el caso de aplicación elegido:

1.  Dibujad un **esquema en capas** (puede ser a mano y escaneado, hecho en Draw.io, PowerPoint, etc.) donde se vean:

    - Capa de presentación.

    - Capa de negocio.

    - Capa de acceso a datos.

    - Base de datos.

2.  Indicad, para cada capa:

    - 2–3 ejemplos de clases o componentes que existirían en vuestra aplicación.

      - Ej.: ClienteController, PedidoService, ClienteDAO, PedidoRepository, etc.

    - Qué tecnologías usaríais:

      - Por ejemplo:

        - Presentación: consola, JavaFX, aplicación web…

        - Negocio: clases Java con reglas de negocio.

        - Datos: JDBC o Hibernate/JPA, ficheros, etc.

3.  Marcad claramente:

    - Dónde estaría **JDBC** si la app usara JDBC.

    - Dónde estaría el **ORM (Hibernate/JPA)** si la app usara ORM.

**4. Mini reflexión final (5–10 líneas)**

Responded en el documento:

- ¿Qué ventajas crees que tiene separar la aplicación en capas?

- Si usarais JDBC en lugar de un ORM, ¿qué cambiaría en la capa de acceso a datos?

- ¿Qué capa va a ser la protagonista de la unidad de “Acceso a Datos con ORM”?

??? success "Orientación: memoria o persistencia"
    Persistencia: el pedido y el documento en la nube. Memoria: la partida que se pierde, el formulario sin enviar y la variable `int`.

[Descargar actividades en PDF para rellenar](../descargas/ut4/teoria/1.2%20ActividadesAprendizaje.pdf)
