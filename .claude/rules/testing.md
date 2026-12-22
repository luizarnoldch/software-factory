---
paths:
  - "**/*.test.*"
  - "**/*.spec.*"
  - "**/*_test.*"
  - "**/test_*"
  - "**/{test,tests,__tests__}/**"
---

# Pruebas

- Prueba el comportamiento visible, no los detalles internos.
- El nombre dice qué se espera y en qué situación.
- Una prueba nueva tiene que fallar si se rompe lo que cubre. Compruébalo.
- Deterministas: sin reloj real, sin depender del orden y sin red, salvo la de las pruebas de integración y los e2e. Nada de `sleep` para esperar resultados.
- No omitas pruebas ni relajes aserciones para ponerlas en verde. Si una sobra, explica por qué.

En Go, además del apartado de pruebas de `knowledge/practices/go-practices.md`:

- Las unitarias y las de integración van junto al código. `domain` y `application` se prueban sin base de datos. Las de `infrastructure/postgres` son de integración: llevan la etiqueta `integration`, usan el PostgreSQL de `TEST_DATABASE_URL` y se ejecutan con `make test-integration`.
- Los e2e van en `e2e/` con la etiqueta de compilación `e2e`, prueban por HTTP y no importan el código del servicio. Cada PRD tiene su archivo y una prueba por criterio de aceptación: `TestPRD0001_CA1_CreatesOrder`, en `prd_0001_test.go`.
- Las peticiones de `bruno/` llevan al menos una aserción sobre el estado: sin ella, Bruno da por bueno un 500. No sustituyen a los e2e.
- Si falta una variable de entorno, la prueba falla. No la omitas con `t.Skip`: una suite omitida parece en verde.
