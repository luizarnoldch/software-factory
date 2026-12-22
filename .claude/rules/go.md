---
paths:
  - "**/*.go"
---

# Go

Antes de escribir o revisar código, lee `knowledge/practices/go-practices.md` y `knowledge/practices/go-patterns.md`. Lo imprescindible:

- Capas en un solo sentido: handler → service → repository. La interfaz la declara quien la usa.
- Errores con contexto y `%w`. Se registran o se devuelven, no las dos cosas.
- `context.Context` es el primer parámetro de lo que haga E/S, y toda llamada externa tiene un límite de tiempo.
- SQL siempre parametrizado.
- Variables de entorno, rutas de salud y métricas: las del contrato de `knowledge/adr/0001-stack-backend-go.md`.
