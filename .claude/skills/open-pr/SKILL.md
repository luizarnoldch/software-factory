---
name: open-pr
description: Sube la rama actual y abre un pull request en GitHub con una descripción basada en el diff completo.
argument-hint: "[rama base]"
arguments: [base]
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git branch *) Bash(gh pr view *) Bash(gh repo view *)
---

## Estado actual

Rama: !`git branch --show-current`

Sin confirmar:

!`git status --short`

## Tarea

Abre un pull request de la rama actual contra `$base`. Si está vacío, usa la rama por defecto del repositorio (`gh repo view --json defaultBranchRef`).

1. Si hay cambios sin confirmar o estás en la rama base, para y dilo.
2. Lee todos los commits y el diff completo contra la base, no solo el último commit.
3. Ejecuta las comprobaciones de `CLAUDE.md`. Si fallan, para y enséñalo.
4. Comprueba con `gh pr view` si la rama ya tiene PR. Si lo tiene, actualízalo en vez de crear otro.
5. Sube la rama con `git push -u origin <rama>` y crea el PR con [esta plantilla](template.md).

Termina con la URL del PR.
