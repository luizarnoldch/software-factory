# ADR 0003: estructura DDD por contexto

- **Estado:** aceptado
- **Fecha:** 2026-12-22
- **PRD:** ninguno; es la base del proyecto

## Contexto

El ADR 0001 organizaba cada dominio en handler → service → repository dentro de un solo paquete. Ahí nada impide que una regla de negocio use un tipo de HTTP o una fila de la base de datos, y con sqlc generando tipos propios es más fácil que ocurra.

## Decisión

Cada contexto delimitado es una carpeta de `internal/`, con tres capas:

```text
internal/<contexto>/
  domain/                    entidades, objetos de valor, errores e interfaz del repositorio
  application/               casos de uso
  infrastructure/
    http/                    handlers, tipos de entrada y salida, anotaciones de swaggo
    postgres/                repositorio
      queries/               SQL que lee sqlc
      db/                    código generado
```

- **Las dependencias apuntan hacia dentro:** `infrastructure` → `application` → `domain`. `domain` solo importa la biblioteca estándar, sin `net/http` ni `database/sql`.
- **La interfaz del repositorio está en `domain`** y la implementa `infrastructure/postgres`.
- **Un contexto usa otro solo a través de su `application`.**
- **`cmd/api` conecta las piezas.** Lo técnico que comparten varios contextos va en `internal/platform/`, cuando haga falta.
- **`make lint` lo comprueba**, salvo la relación entre contextos, que mira Review.

## Alternativas

- **handler → service → repository:** menos carpetas, pero la separación depende de la disciplina de quien escribe.
- **Capas en la raíz** (`internal/domain/order`, `internal/application/order`…): un cambio en un contexto se reparte por todo el árbol.

## Consecuencias

- Las reglas de negocio se prueban sin base de datos ni HTTP.
- Hay que traducir entre los tipos de HTTP, los del dominio y los de sqlc. En un contexto que solo guarda y lee datos, eso es más código que valor.
- Se revisa si la mayoría de los contextos no tienen reglas propias.
