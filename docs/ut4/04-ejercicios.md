# 4.4. Ejercicios de relaciones

**Descargas:** [ejercicios en PDF](../descargas/ut4/teoria/4.3_Ejercicios.pdf) · **Repasa antes:** [Relaciones](04-relaciones.md)

!!! tip "Antes de programar"
    Dibuja las tablas, marca dónde va la clave foránea y decide cuál es el lado propietario.

## Ejercicio 1. Relación 1-1

El primer ejercicio aplica la relación más sencilla. Si necesitas partir de una configuración que funciona, usa el proyecto de ejemplo.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-1a1` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1a1-Java21.zip)

En una empresa, cada **Empleado** tiene asignada **una única Tarjeta de Acceso** para entrar al edificio. A su vez, cada **Tarjeta de Acceso** pertenece a **un solo Empleado** (no se comparten tarjetas).

Se desea modelar esta situación utilizando **ORM con JPA/Hibernate**, implementando correctamente una relación **Uno a Uno (1–1)** entre ambas entidades.

**Objetivo**

El objetivo es que el alumnado sea capaz de:

- Identificar una relación **1–1** y modelarla correctamente en JPA.

- Decidir cuál es la **entidad propietaria** de la relación.

- Aplicar **cascadas** cuando corresponda.

- Verificar el funcionamiento real mediante operaciones de persistencia y consulta.

**Entidades a implementar**

**1) Empleado**

Debe incluir al menos:

- id (PK autogenerada)

- nombre

- departamento

- referencia a su TarjetaAcceso

**2) TarjetaAcceso**

Debe incluir al menos:

- id (PK autogenerada)

- codigo (**único** y obligatorio)

- nivelAcceso (por ejemplo: "BÁSICO", "AVANZADO")

- referencia al Empleado asociado

**Tareas a realizar**

1.  Crear la BD (script SQL) y configurar persistence.xml para MySQL.

2.  Implementar las entidades Empleado y TarjetaAcceso con anotaciones JPA.

3.  Implementar correctamente:

    - @OneToOne en ambos lados

    - @JoinColumn en el lado propietario

    - mappedBy en el lado inverso

    - restricción de unicidad en codigo

4.  Crear una clase MainDemo (o similar) que realice:

**Escenario A: Alta completa (persist)**

- Crear un empleado con su tarjeta

- Persistir **solo el empleado**

- Mostrar por consola los IDs generados

**Escenario B: Consulta**

- Recuperar el empleado por id

- Mostrar sus datos y los de su tarjeta

**Escenario C: Baja (remove)**

- Eliminar el empleado

- Comprobar que la tarjeta asociada también se elimina

**Restricciones**

- No insertar ni borrar datos con SQL directo (solo ORM).

- Código comentado explicando:

  - quién es propietario

  - por qué se usa mappedBy

  - qué implica cascade

??? tip "Pista del ejercicio 1"
    `Empleado` es el propietario: `@OneToOne(cascade = CascadeType.ALL)` con `@JoinColumn(unique = true)`. `TarjetaAcceso` usa `mappedBy`.

## Ejercicio 2. Relación 1-N

Ahora uno de los lados guarda una colección. Si necesitas partir de una configuración que funciona, usa el proyecto de ejemplo.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-1aN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-1aN-Java21.zip)

En una plataforma de formación interna, cada **Curso** puede tener **varios Módulos** asociados. Cada **Módulo** pertenece **a un único Curso** y no puede existir sin él.

Se desea modelar esta situación utilizando **ORM con JPA/Hibernate**, implementando correctamente una relación **Uno a Varios (1–N)** entre ambas entidades.

**Objetivo**

El objetivo es que el alumnado sea capaz de:

- Identificar una relación **1–N**.

- Implementar correctamente @OneToMany y @ManyToOne.

- Distinguir la **entidad propietaria** de la relación.

- Aplicar **cascadas** y orphanRemoval.

- Verificar el comportamiento mediante código Java.

**Entidades a implementar**

**1) Curso**

Debe incluir al menos:

- id (clave primaria, autogenerada)

- nombre

- duracionHoras

- colección de Modulo

**2) Modulo**

Debe incluir al menos:

- id (clave primaria, autogenerada)

- titulo

- orden (posición dentro del curso)

- referencia al Curso al que pertenece

**Relación y reglas**

- Relación **Uno a Varios (1–N)**: Curso → Modulo

- La entidad **Modulo será la propietaria** de la relación (contiene la FK).

- La tabla modulos tendrá una columna curso_id.

- Se utilizarán:

  - cascade = CascadeType.ALL

  - orphanRemoval = true

- Un módulo **no puede existir sin curso**.

**Tareas a realizar**

1.  Crear el proyecto Maven y configurar la persistencia.

2.  Implementar las entidades Curso y Modulo con anotaciones JPA.

3.  Añadir métodos de ayuda en Curso:

    - addModulo(Modulo m)

    - removeModulo(Modulo m)

4.  Crear una clase principal que implemente los siguientes escenarios:

**Escenario A: Alta del curso**

- Crear un curso con **al menos 3 módulos**

- Persistir únicamente el curso

- Verificar que los módulos se guardan en cascada

**Escenario B: Eliminación de un módulo**

- Recuperar el curso

- Eliminar un módulo de la colección

- Comprobar que el módulo se elimina de la base de datos (orphanRemoval)

**Escenario C: Baja completa**

- Eliminar el curso

- Comprobar que todos los módulos asociados se eliminan

??? tip "Pista del ejercicio 2"
    En `Modulo`: `@ManyToOne(optional = false)`. En `Curso`: `@OneToMany(mappedBy = "curso", cascade = CascadeType.ALL, orphanRemoval = true)`.

## Ejercicio 3. Relación N-M

Por último, la relación con tabla intermedia. Si necesitas partir de una configuración que funciona, usa el proyecto de ejemplo.

!!! example "Descarga para este apartado"
    - [`jpa-demo-relacion-NaN` (ZIP)](../descargas/ut4/04-relaciones/jpa-demo-relacion-NaN-Java21.zip)

En una empresa tecnológica, los **Empleados** pueden participar en **varios Proyectos** al mismo tiempo. A su vez, cada **Proyecto** puede contar con **varios Empleados** asignados.

Se desea modelar esta situación utilizando **ORM con JPA/Hibernate**, implementando correctamente una relación **Varios a Varios (N–N)** entre ambas entidades.

**Objetivo**

El objetivo es que el alumnado sea capaz de:

- Identificar correctamente una relación **N–N**.

- Implementar @ManyToMany en ambas entidades.

- Comprender el uso de **tabla intermedia** mediante @JoinTable.

- Distinguir la **entidad propietaria** de la relación.

- Comprobar el comportamiento real de la relación mediante código Java.

**Entidades a implementar**

**1) Empleado**

Debe incluir al menos:

- id (clave primaria, autogenerada)

- nombre

- categoria (por ejemplo: Junior, Senior)

- colección de Proyecto

**2) Proyecto**

Debe incluir al menos:

- id (clave primaria, autogenerada)

- nombre

- fechaInicio

- colección de Empleado

**Relación y reglas**

- Relación **Varios a Varios (N–N)**: Empleado ↔ Proyecto

- Se creará una **tabla intermedia** (por ejemplo empleado_proyecto)

- La entidad **Empleado será la propietaria** de la relación

- Proyecto será la parte inversa usando mappedBy

- **No se debe usar CascadeType.REMOVE**, ya que empleados y proyectos son entidades independientes

**Tareas a realizar**

1.  Crear el proyecto Maven y configurar la persistencia con MySQL.

2.  Implementar las entidades Empleado y Proyecto con anotaciones JPA.

3.  Definir la relación N–N:

    - @ManyToMany en ambas entidades

    - @JoinTable en la entidad propietaria

4.  Crear una clase principal que implemente los siguientes escenarios:

**Escenario A: Asignación de proyectos**

- Crear al menos 2 empleados y 2 proyectos

- Asignar varios proyectos a cada empleado

- Persistir los datos usando ORM

**Escenario B: Consulta**

- Recuperar un empleado

- Mostrar por consola los proyectos en los que participa

**Escenario C: Eliminación de relación**

- Quitar un proyecto de un empleado

- Comprobar que:

  - se elimina la fila correspondiente en la tabla intermedia

  - **no** se borra ni el empleado ni el proyecto

??? tip "Pista del ejercicio 3"
    `@JoinTable` va en `Empleado`; `Proyecto` usa `mappedBy`. Como mucho, cascada `PERSIST` y `MERGE`.
