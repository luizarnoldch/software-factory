# Harness de Claude Code

Configuración de Claude Code para la software factory de backends en Go: hooks, agentes, skills, reglas, permisos, MCP, estilo de respuesta, línea de estado y un workflow. Probada con la versión 2.1.354.

Requisitos: `bash`, `git` y [`jq`](https://jqlang.org). Sin `jq`, el hook de seguridad bloquea los comandos y las ediciones, y explica por qué. En Windows hace falta tener `bash` en el PATH. Las fases usan además Go, `make` y Docker con Compose; sqlc, el linter y Bruno se ejecutan en contenedores.

## Empezar

1. Revisa `.mcp.json` y quita los servidores que no quieras.
2. Ejecuta `.claude/tests/run.sh`. Tiene que terminar con 0 fallidas.
3. Abre `claude` en la carpeta, acepta la confianza y comprueba `/hooks`, `/agents`, `/mcp` y `/skills`.
4. Para desplegar, crea `.env` a partir de `.env.example`.
5. Lanza `/factory <tarea>`.

Para llevarlo a otro proyecto, copia `.claude/`, `CLAUDE.md`, `.mcp.json`, `.worktreeinclude`, `knowledge/`, `templates/` y `.env.example`, y añade a su `.gitignore` el bloque "Claude Code". Si ya tiene alguno de esos archivos, fusiónalos a mano.

## Las fases

El proceso, los estados del PRD y los comandos están en [`knowledge/README.md`](../knowledge/README.md). Aquí solo se decide quién hace cada cosa:

| Fase | Agentes | La sesión principal |
| :- | :- | :- |
| `/factory-plan <petición>` | `planner` explora y propone | Pregunta, escribe el PRD y los ADR, y pide la aprobación |
| `/factory-build <PRD>` | `implementer` hace los pasos; `test-engineer`, los e2e, las peticiones de Bruno y las pruebas que falten | Ejecuta las comprobaciones y pasa el PRD a `construido` |
| `/factory-review <PRD>` | `code-reviewer` y `security-auditor`, a la vez y de solo lectura | Pasa e2e, Bruno, linter y vulnerabilidades, contrasta los hallazgos y escribe el informe |
| `/factory-deploy <PRD>` | `deployer` despliega, prueba y consulta Prometheus | Escribe el informe y lo aprendido, y pasa el PRD a `desplegado` |

`/factory` las encadena según el estado del PRD. Para en la aprobación, que es de una persona, y cuando una fase no cumple su salida; `/factory NNNN` continúa. `/factory` y `/factory-deploy` solo los lanza una persona.

## Sin interrupciones (always-approve)

```bash
./factory.sh claude
```

Abre Claude Code en modo `bypassPermissions`: edita, ejecuta comandos y usa los servidores MCP sin preguntar, también en los subagentes. Admite los argumentos de `claude`, como `--continue`. Es un lanzador porque Claude Code ignora ese modo en `.claude/settings.json`.

Para que sea el modo por defecto en todos tus proyectos, pon `"permissions": { "defaultMode": "bypassPermissions" }` en `~/.claude/settings.json`. Entonces basta con `claude`.

Aun así, se para en:

- Lo que no se puede deshacer: las confirmaciones de `PreToolUse` (`down -v`, `reset --hard`, push a `main`, publicar paquetes…) y las de `permissions.ask` (fusionar un PR, crear una release, borrar el repositorio).
- La aprobación del PRD, que es una decisión y no un permiso.

Las reglas `deny` siguen bloqueando. Con este modo nadie revisa cada comando y los hooks no son una frontera de seguridad: con código o datos en los que no confíes, úsalo en un contenedor.

## Qué hay

| Ruta | Contenido |
| :- | :- |
| `CLAUDE.md` | Instrucciones que se cargan en cada sesión |
| `.mcp.json` | `context7` (documentación de librerías) y `playwright` (navegador). Más ejemplos en `.mcp.example.json` |
| `.claude/settings.json` | Permisos, línea de estado y los 35 hooks |
| `.claude/hooks/` | Un script por evento, `config.sh` y la biblioteca común en `lib/` |
| `.claude/agents/` | `planner`, `implementer`, `code-reviewer`, `security-auditor`, `test-engineer`, `debugger`, `deployer` |
| `.claude/skills/` | `/factory` y sus cuatro fases, `/commit`, `/open-pr`, `/fix-issue`, `/research` y `harness-guide`, que solo usa Claude |
| `.claude/rules/` | `git` y `security`, siempre; `go`, `knowledge`, `testing`, `shell` y `harness`, al tocar esos archivos |
| `.claude/workflows/` | `/review-branch`: revisión con varios agentes que verifica cada hallazgo |
| `.claude/output-styles/` | `Directo`. Se activa con `/output-style Directo` |
| `.claude/tests/run.sh` | Pruebas de la estructura y de cada hook. No usan red ni modelos |

Lo personal, que git ignora, va en `.claude/settings.local.json` (hay un ejemplo al lado), `.claude/hooks/config.local.sh` y `CLAUDE.local.md`.

## Hooks

Los 35 eventos están activos. Los que cambian lo que ocurre:

| Evento | Qué hace |
| :- | :- |
| `PreToolUse` | Bloquea borrados sobre raíz, home o `.git`, push forzado, `--no-verify` y ediciones de secretos, lockfiles o código generado por sqlc y swaggo. Pide confirmación para push a `main`, `reset --hard`, publicar paquetes, tocar infraestructura o `docker compose down -v`, salvo en el proyecto `factory-review` |
| `PreSkillShellCommand` | Lo mismo para los comandos incrustados en skills; aquí no se puede preguntar, así que bloquea |
| `PostToolUse` | Formatea el Go editado y avisa a Claude de errores de sintaxis en JSON y shell |
| `PostToolUseFailure`, `PostToolBatch` | Sugiere cambiar de enfoque tras 3 fallos iguales, y verificar cada 15 ediciones |
| `Stop`, `TaskCompleted` | Si hubo ediciones, exige que pasen `HARNESS_CHECK_CMD` y `HARNESS_TEST_CMD`. Sin `go.mod` no hacen nada |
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
