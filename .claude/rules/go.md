---
paths:
  - "**/*.go"
  - "**/*.sql"
  - "sqlc.yaml"
---

# Go

Antes de escribir o revisar código, lee `knowledge/practices/go-practices.md` y `knowledge/practices/go-patterns.md`. Lo imprescindible:

- Capas hacia dentro: `infrastructure` → `application` → `domain`. `domain` solo importa la biblioteca estándar y declara la interfaz del repositorio. Un contexto usa otro solo a través de su `application`.
- Errores con contexto y `%w`. Se registran o se devuelven, no las dos cosas.
- `context.Context` es el primer parámetro de lo que haga E/S, y toda llamada externa tiene un límite de tiempo.
- El SQL va en `queries/` y pasa por sqlc. Después de cambiar una consulta, una migración o una anotación de swaggo, `make generate`; el código generado no se edita.
- Una migración nueva se crea con `make migrate-new`. Una ya aplicada no se toca.
- Cada endpoint lleva sus anotaciones de swaggo y su petición con aserciones en `bruno/`.
- Variables de entorno, rutas de salud y métricas: las del contrato de `knowledge/adr/0001-stack-backend-go.md`. Datos, estructura y documentación de la API: ADR 0002, 0003 y 0004.
