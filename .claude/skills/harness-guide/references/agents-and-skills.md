# Agentes y skills

## Agentes: `.claude/agents/<nombre>.md`

Obligatorios: `name` (igual que el archivo) y `description`. Los que más se usan:

| Campo | Para qué |
| :- | :- |
| `tools`, `disallowedTools` | Limitar herramientas. Sin `tools`, hereda todas |
| `model` | `inherit`, `sonnet`, `opus`, `haiku`, `fable` o un ID completo |
| `skills` | Precargar skills completas en su contexto |
| `isolation: worktree` | Darle su propia copia del repositorio |
| `memory` | `user`, `project` o `local`. Añade Read, Write y Edit aunque no estén en `tools` |
| `hooks` | Hooks activos solo mientras se ejecuta. Requieren haber aceptado la confianza en la carpeta |
| `permissionMode`, `maxTurns`, `effort`, `color` | Ajustes de ejecución |

- La `description` decide cuándo se delega: di qué hace, cuándo usarlo y cuándo no.
- El agente no ve la conversación. Su cuerpo tiene que bastarse solo y decir qué devolver.
- Para uno de solo lectura con Bash, copia el bloque `hooks` de `code-reviewer`.
- Ningún agente escribe en `knowledge/` ni cambia el estado de un PRD: devuelve su informe y la skill de la fase lo guarda desde la sesión principal.

## Skills: `.claude/skills/<nombre>/SKILL.md`

| Campo | Para qué |
| :- | :- |
| `disable-model-invocation: true` | Solo la lanza la persona. Para lo que tenga efectos: commit, despliegue, envíos |
| `user-invocable: false` | Solo la usa Claude. Para conocimiento de fondo |
| `argument-hint`, `arguments` | `$ARGUMENTS`, `$0`, o `$nombre` si lo declaras en `arguments` |
| `allowed-tools` | Herramientas que no piden permiso durante la skill |
| `context: fork` y `agent` | Ejecutarla en un subagente, sin ver la conversación |
| `paths` | Activarla solo al trabajar con ciertos archivos |

- `description` y `when_to_use` se cortan a los 1536 caracteres: lo importante, primero.
- Un `SKILL.md` corto. Los detalles, en archivos enlazados que se leen solo si hacen falta.
- En `` !`comando` ``, un código distinto de 0 cancela la skill entera. Añade `|| true` si puede fallar.
- Esos comandos no piden permiso: decláralos en `allowed-tools` o la skill no se cargará.
- `.claude/commands/*.md` sigue funcionando, pero para lo nuevo usa skills.
