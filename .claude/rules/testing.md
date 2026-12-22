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
- Deterministas: sin red, sin reloj real, sin depender del orden. Nada de `sleep` para esperar resultados.
- No omitas pruebas ni relajes aserciones para ponerlas en verde. Si una sobra, explica por qué.
