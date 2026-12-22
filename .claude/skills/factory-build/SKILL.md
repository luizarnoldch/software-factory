---
name: factory-build
description: Fase Build de la factory. Implementa en Go un PRD aprobado, con sus pruebas, o corrige los bugs que le encontraron Review o Deploy. Úsala cuando se pida construir o implementar un PRD.
argument-hint: "<número o ruta del PRD>"
---

Construye el PRD: $ARGUMENTS

Sigue la fase Build de [knowledge/README.md](../../../knowledge/README.md). Antes de empezar:

- El PRD tiene que estar `aprobado`. Si está en `construido` o `revisado` y su informe de `reviews/` o `monitoring/` tiene algún `bug` pendiente, corrige solo eso. En cualquier otro caso, para y dilo.
- Si la rama es `main` o `master`, crea `feat/NNNN-<nombre>`.

Reparto:

1. `implementer` hace los pasos del PRD, en orden y de uno en uno, porque todos trabajan en la misma carpeta. Dale la ruta del PRD y el paso. Si falta la base del proyecto, el primero es copiarla según [templates/README.md](../../../templates/README.md).
2. `test-engineer` escribe los e2e a partir de los criterios de aceptación, no del código, y las peticiones de `bruno/` de cada endpoint, y cubre lo que falte de las unitarias y de integración.
3. Si aparece una decisión que ningún ADR cubre, o hay que cambiar el PRD, para: devuélvelo a `borrador` con la línea `Vuelve de Build:`, como dice el contrato, y díselo a la persona.

Para darlo por `construido`, ejecuta tú `make check`, `make generate-check` y `make test-integration`, que pasa también las unitarias. No basta con lo que digan los agentes. Los e2e y Bruno se ejecutan en Review: aquí solo se comprueba que los e2e compilan, y así hay que decirlo.

Deja los cambios sin confirmar, salvo que la persona pida un commit.
