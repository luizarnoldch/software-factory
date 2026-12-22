# Software Factory (Grok harness)

Harness de proyecto para Grok Build: pipeline **explore → plan → implement → review → test**, con agents, skills, rules, hooks, MCP y un workflow.

El modelo lee `AGENTS.md`, rules, agents y skills **en inglés**. Este README es para ti.

## Arranque

1. Abre el repo con Grok y **confía el folder** (`--trust` o `/hooks-trust`). Sin trust no cargan skills, hooks, MCP ni instrucciones de proyecto.
2. Comprueba qué cargó:

   ```bash
   grok inspect
   ```

3. Lanza la factory:

   ```text
   /factory add a health endpoint
   ```

   También: “run the factory on …” (el skill `factory-run` puede autoinvocarse).

| Comando | Qué hace |
|---------|----------|
| `/factory <tarea>` | Orquesta explore → plan → implement → review → verify |
| `/verify` | Detecta y corre tests/lint del repo |
| `/ship` | Commit convencional y PR con `gh` (si existe) |
| `/workflow factory` | Misma pipeline en un workflow JS (ruta daemon) |

Para un loop implement/review largo, el orquestador puede delegar al skill bundled `/implement`. No lo reimplementa.

## Qué hay en `.grok/`

| Ruta | Rol |
|------|-----|
| `agents/` | Tipos spawnables: `explorer`, `planner`, `implementer`, `reviewer`, `tester`, `security` |
| `roles/` y `personas/` | Capacidad, esfuerzo y contratos de archivos (`summary_file`, `review_file`) |
| `rules/` | Convenciones que se inyectan en cada sesión |
| `skills/` | `/factory`, `/verify`, `/ship` |
| `hooks/` | Los 15 eventos nativos de Grok |
| `workflows/factory.js` | Pipeline con `host.agent` |
| `config.toml` | MCP + permisos de proyecto |
| `sandbox.toml` | Perfil `factory` (opt-in) |

`~/.grok/config.toml` no se toca. Un `.grok/config.toml` de proyecto solo aporta `[mcp_servers]`, `[permission]`, `[plugins]` y `[env]`.

## MCP GitHub

Va **apagado** por defecto. Para encenderlo:

1. Exporta `GITHUB_PERSONAL_ACCESS_TOKEN`.
2. En `.grok/config.toml` pon `enabled = true` bajo `[mcp_servers.github]`.
3. Recarga con `r` en `/mcps` o abre una sesión nueva.

## Sandbox

```bash
grok --sandbox factory
```

El perfil `factory` extiende `workspace` y deniega `.env`, `*.pem` y `~/.ssh/`. No se puede pinnear sandbox desde config de proyecto.

## Hooks

`.grok/hooks/factory.json` cubre los 15 eventos nativos. `PreToolUse` deniega `rm -rf /`, `git push --force` (sin lease), `curl | sh` y escrituras a secretos. El resto audita en `.grok/hooks/logs/` (gitignored).

Handlers `http` y `prompt` no están activos: HTTP necesita un endpoint de confianza; los prompt hooks solo corren si el cliente los contesta.

## Permisos

Deny de `rm -rf`, force-push y lectura de `.env` / `*.pem`. Allow estrecho para `git status/diff/log` y `gh`.
