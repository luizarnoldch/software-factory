---
name: factory
description: Lleva una tarea por las cuatro fases de la factory (Plan, Build, Review y Deploy), o continúa un PRD desde el estado en que esté.
argument-hint: "<tarea, o número o ruta de un PRD>"
disable-model-invocation: true
---

Lleva por la factory: $ARGUMENTS

Si es un número o una ruta de `knowledge/prd/`, continúa ese PRD. Si no, es una tarea nueva. El proceso está en [knowledge/README.md](../../../knowledge/README.md); el estado del PRD decide qué toca:

| Estado | Siguiente |
| :- | :- |
| Sin PRD | [factory-plan](../factory-plan/SKILL.md) |
| `borrador` | Resumir el PRD y pedir la aprobación, como al final de factory-plan. Si tiene la línea `Vuelve de Build:`, antes hay que replanificarlo |
| `aprobado` | [factory-build](../factory-build/SKILL.md) |
| `construido` | [factory-review](../factory-review/SKILL.md), o factory-build si su informe tiene algún `bug` pendiente |
| `revisado` | [factory-deploy](../factory-deploy/SKILL.md), o factory-build si su informe tiene algún `bug` pendiente |
| `desplegado` | Nada. Dilo |

Lee la skill de cada fase y síguela entera, con el PRD como argumento. Al terminarla, lee el estado en el archivo antes de pasar a la siguiente.

Para y espera a la persona en dos casos:

- **El PRD está en `borrador`.** Solo ella lo aprueba.
- **Una fase no cumple su salida.** Di qué falla, en qué estado queda el PRD y que `/factory NNNN` continúa desde ahí. No empieces otra vuelta por tu cuenta.

Termina con el estado del PRD, los archivos de `knowledge/` escritos y los hallazgos pendientes.
