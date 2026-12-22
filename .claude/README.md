# Harness de Claude Code

Plantilla genérica de configuración para Claude Code: hooks, agentes, skills, reglas, permisos, MCP, estilo de respuesta, línea de estado y un workflow. Probada con la versión 2.1.354.

Requisitos: `bash`, `git` y [`jq`](https://jqlang.org). Sin `jq`, el hook de seguridad bloquea los comandos y las ediciones, y explica por qué. En Windows hace falta tener `bash` en el PATH.

## Empezar

1. Rellena los `TODO` de `CLAUDE.md`.
2. Pon los comandos del proyecto en `.claude/hooks/config.sh`: instalar, comprobar, probar y formatear. Mientras estén vacíos, esas puertas no hacen nada.
3. Revisa `.mcp.json` y quita los servidores que no quieras.
4. Ejecuta `.claude/tests/run.sh`. Tiene que terminar con 0 fallidas.
5. Abre `claude` en la carpeta, acepta la confianza y comprueba `/hooks`, `/agents`, `/mcp` y `/skills`.

Para llevarlo a otro proyecto, copia `.claude/`, `CLAUDE.md`, `.mcp.json` y `.worktreeinclude`, y añade a su `.gitignore` el bloque "Claude Code". Si ya tiene alguno de esos archivos, fusiónalos a mano.

## Qué hay

| Ruta | Contenido |
| :- | :- |
| `CLAUDE.md` | Instrucciones que se cargan en cada sesión |
| `.mcp.json` | `context7` (documentación de librerías) y `playwright` (navegador). Más ejemplos en `.mcp.example.json` |
| `.claude/settings.json` | Permisos, línea de estado y los 35 hooks |
| `.claude/hooks/` | Un script por evento, `config.sh` y la biblioteca común en `lib/` |
| `.claude/agents/` | `planner`, `implementer`, `code-reviewer`, `security-auditor`, `test-engineer`, `debugger` |
| `.claude/skills/` | `/commit`, `/open-pr`, `/fix-issue`, `/research`, `/plan-feature` y `harness-guide`, que solo usa Claude |
| `.claude/rules/` | `git` y `security`, siempre; `testing`, `shell` y `harness`, al tocar esos archivos |
| `.claude/workflows/` | `/review-branch`: revisión con varios agentes que verifica cada hallazgo |
| `.claude/output-styles/` | `Directo`. Se activa con `/output-style Directo` |
| `.claude/tests/run.sh` | Pruebas de la estructura y de cada hook. No usan red ni modelos |

Lo personal, que git ignora, va en `.claude/settings.local.json` (hay un ejemplo al lado), `.claude/hooks/config.local.sh` y `CLAUDE.local.md`.

## Hooks

Los 35 eventos están activos. Los que cambian lo que ocurre:

| Evento | Qué hace |
| :- | :- |
| `PreToolUse` | Bloquea borrados sobre raíz, home o `.git`, push forzado, `--no-verify` y ediciones de secretos o lockfiles. Pide confirmación para push a `main`, `reset --hard`, publicar paquetes o tocar infraestructura |
| `PreSkillShellCommand` | Lo mismo para los comandos incrustados en skills; aquí no se puede preguntar, así que bloquea |
| `PostToolUse` | Formatea lo editado y avisa a Claude de errores de sintaxis en JSON y shell |
| `PostToolUseFailure`, `PostToolBatch` | Sugiere cambiar de enfoque tras 3 fallos iguales, y verificar cada 15 ediciones |
| `Stop`, `TaskCompleted` | Si hubo ediciones, exige que pasen `HARNESS_CHECK_CMD` y `HARNESS_TEST_CMD` |
| `UserPromptSubmit`, `ElicitationResult` | Impide enviar credenciales reconocibles |
| `MessageDisplay` | Tapa credenciales en pantalla. El transcript conserva el original |
| `Elicitation` | Rechaza las URL sin cifrar que pidan los servidores MCP |
| `SessionStart`, `SubagentStart`, `CwdChanged` | Dan contexto de git y cargan el entorno de direnv |
| `PreCompact` | Indica qué conservar al resumir la conversación |
| `PreModelSwitch`, `PostModelSwitch` | Avisan del coste y aplican `HARNESS_BLOCKED_MODELS` |
| `TaskCreated`, `TeammateIdle`, `ConfigChange` | Rechazan tareas vagas, conflictos sin resolver y JSON roto |
| `WorktreeCreate`, `WorktreeRemove` | Sustituyen el manejo de worktrees |
| `Notification`, `StopFailure` | Notificación de escritorio, si el terminal la admite |

`Setup`, `SessionEnd`, `UserPromptExpansion`, `FileChanged`, `DirectoryAdded` e `Interrupt` hacen tareas menores. `InstructionsLoaded`, `PermissionRequest`, `PermissionDenied`, `SubagentStop` y `PostCompact` solo registran.

El registro está en `.claude/logs/events.jsonl`. No guarda prompts ni contenido de archivos, pero sí los comandos bloqueados, los que piden permiso y los que fallan, con las credenciales conocidas tapadas.

```bash
# Qué permisos se piden más: candidatos para permissions.allow
jq -r 'select(.event == "PermissionRequest") | "\(.tool) \(.target)"' .claude/logs/events.jsonl | sort | uniq -c | sort -rn
```

## Límites

- **No es una frontera de seguridad.** Los hooks y las reglas `Bash` analizan texto y se pueden rodear. Para límites reales, activa `sandbox`.
- **Los agentes de solo lectura** dependen de un hook en su frontmatter, que Claude Code solo ejecuta si has aceptado la confianza en la carpeta. Con `claude -p` en una carpeta nueva, ese límite no se aplica.
- **`claude -p` carga los servidores de `.mcp.json` sin preguntar.** Añade `--strict-mcp-config` si no los quieres.
- **Worktrees.** El hook reutiliza una rama existente en vez de sobrescribirla, no elimina un worktree con cambios sin confirmar y no actualiza uno que ya existe. Ignora `worktree.baseRef`: usa `HARNESS_WORKTREE_BASE`. Para volver al comportamiento original, quita los dos eventos de `settings.json`.
- **Tu editor puede marcar cuatro eventos como desconocidos** (`Interrupt`, `PreModelSwitch`, `PostModelSwitch`, `PreSkillShellCommand`): el esquema publicado aún no los incluye. En versiones de Claude Code anteriores a la 2.1.335 falta alguno de los cuatro.

## Convivencia con Grok

Este repositorio tiene también un harness de Grok en `.grok/`. Por compatibilidad, Grok carga por defecto `CLAUDE.md`, `.mcp.json`, las skills y las reglas de `.claude/` y, si la carpeta es de confianza, sus hooks. Para separarlos, en `~/.grok/config.toml`:

```toml
[compat.claude]
skills = false
rules = false
hooks = false
```

`CLAUDE.md` y `.mcp.json` se cargan igualmente. Para desactivarlo todo de golpe en Claude Code: `"disableAllHooks": true` en `.claude/settings.local.json`.
