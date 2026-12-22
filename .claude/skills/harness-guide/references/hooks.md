# Hooks

Cada evento tiene su script, `.claude/hooks/<evento-en-kebab-case>.sh`, registrado en `.claude/settings.json`. Los comandos y umbrales del proyecto están en `config.sh`; el resto rara vez hay que tocarlo. Los comandos de Go equivalen a los de `knowledge/README.md` y no hacen nada mientras no exista `go.mod`: si cambias unos, cambia los otros.

## Esqueleto

```bash
#!/usr/bin/env bash
# Evento · cuándo se ejecuta y qué hace.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init                      # hook_init 2 si debe fallar cerrado
load FILE='.tool_input.file_path' TOOL='.tool_name'
log_event '{tool: .tool_name}' # opcional
[ -n "$FILE" ] || exit 0
emit_context "Texto para Claude"
```

| Función | Efecto |
| :- | :- |
| `load VAR='.filtro'` | Lee campos de la entrada con una sola llamada a `jq` |
| `block "motivo"` | Sale con código 2 |
| `emit_context "texto"` | Añade contexto para Claude |
| `emit_permission allow\|ask\|deny "motivo"` | Decide en `PreToolUse` y `PreSkillShellCommand` |
| `emit_system "texto"` | Mensaje para la persona |
| `emit_notification "texto"` | Notificación de escritorio |
| `gate marca "comando"` | Ejecuta el comando solo si hubo ediciones nuevas |
| `bump` / `count` / `mark` / `marked` | Estado de la sesión |

## Qué puede hacer cada evento

| Eventos | Código 2 |
| :- | :- |
| `PreToolUse`, `PreSkillShellCommand`, `UserPromptSubmit`, `UserPromptExpansion`, `PreModelSwitch`, `PreCompact`, `ConfigChange`, `TaskCreated`, `Elicitation`, `ElicitationResult` | Impide la acción |
| `Stop`, `SubagentStop`, `TeammateIdle`, `TaskCompleted` | Obliga a seguir trabajando |
| `PostToolBatch` | Detiene el turno |
| `PostToolUse`, `PostToolUseFailure` | No impide nada, pero Claude lee el error |
| `WorktreeCreate`, `WorktreeRemove` | Cualquier código distinto de 0 cancela la operación |
| `PermissionRequest` | No decide: hay que devolver `decision.behavior` |
| Los demás | Ningún efecto sobre la acción |

## Reglas

- Imprime solo el JSON en stdout. Cualquier otro texto lo invalida.
- Código 2 con stderr, o código 0 con JSON. No mezcles los dos.
- Las variables de la entrada, siempre entre comillas. Nunca las pases a `eval` ni a `bash -c`.
- Un hook que bloquea en `Stop` debe mirar `stop_hook_active` para no entrar en bucle.
- `async: true` solo para observar: un hook asíncrono no puede bloquear ni notificar.
- `MessageDisplay` se ejecuta mientras el texto aparece en pantalla. Que siga siendo un único proceso.
- `WorktreeCreate` sustituye a git: si falla, no hay worktrees.
- No registres prompts ni contenido de archivos. `log_event` tapa las credenciales conocidas, no los datos personales.
- Compatible con Bash 3.2: sin arrays asociativos, `mapfile` ni `${x,,}`.

Añade a `.claude/tests/run.sh` un caso en el que actúe y otro en el que no.
