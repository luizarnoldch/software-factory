---
name: commit
description: Crea uno o varios commits con los cambios actuales, con mensajes en formato Conventional Commits.
argument-hint: "[indicaciones opcionales]"
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git branch *) Bash(git switch -c *) Bash(git add *) Bash(git commit *)
---

## Estado actual

Rama: !`git branch --show-current`

Cambios:

!`git status --short`

Resumen del diff:

!`git diff --stat`

!`git diff --cached --stat`

Últimos commits:

!`git log --oneline -8 2>/dev/null || true`

## Tarea

Confirma estos cambios. Indicaciones de la persona: $ARGUMENTS

1. Lee el diff completo de lo que vayas a incluir. Si ya hay algo en el área de preparación, confirma solo eso.
2. Si la rama es `main` o `master` y el repositorio ya tiene commits, crea antes una rama descriptiva.
3. Separa en commits distintos los cambios que no tengan relación. Añade los archivos por su nombre, no con `git add -A`.
4. Deja fuera secretos, archivos generados y restos de depuración, y avisa si encuentras alguno.
5. Mensaje: `tipo(ámbito): resumen` en imperativo, de 72 caracteres como máximo. En el cuerpo, el porqué si no es evidente.

No hagas push. Termina mostrando los commits creados.
