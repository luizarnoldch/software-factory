# Software Factory (Grok harness)

Harness de proyecto para Grok Build que construye backends en Go en cuatro fases: **Plan → Build → Review → Deploy y monitoreo**.

El proceso, los estados del PRD, las puertas y los comandos están en [`knowledge/README.md`](knowledge/README.md). Esa carpeta es la memoria del proyecto y se comparte con el harness de Claude Code: puedes planificar con uno y construir con el otro. [`templates/`](templates/README.md) es la base que Build copia a un proyecto nuevo.

El stack: Go con `net/http`, PostgreSQL 18, sqlc, goose, swaggo, Bruno, Docker Compose, Prometheus y Grafana, con estructura DDD. El porqué está en [`knowledge/adr/`](knowledge/adr/) y los comandos son objetivos de `make`. Hacen falta Go, `make` y Docker; sqlc, el linter y Bruno se ejecutan en contenedores.

El modelo lee `AGENTS.md`, rules, agents y skills **en inglés**. Los documentos de `knowledge/` se escriben en español. Este README es para ti.

## Arranque

1. Abre el repo con Grok y **confía el folder** (`--trust` o `/hooks-trust`). Sin trust no cargan skills, hooks, MCP ni instrucciones de proyecto.
2. Comprueba qué cargó:

   ```bash
   grok inspect
   ```

3. Crea `.env` a partir de `.env.example`. Solo hace falta para desplegar, y Grok no puede leerlo ni escribirlo.
4. Lanza la factory:

   ```text
   /factory add a health endpoint
   ```

| Comando | Qué hace |
|---------|----------|
| `/factory <tarea o PRD>` | Encadena las fases. Con un PRD, continúa desde su estado |
| `/factory-plan <petición>` | Escribe el PRD y sus ADR, y te pide la aprobación |
| `/factory-build <PRD>` | Implementa un PRD aprobado, con pruebas y peticiones de Bruno, o corrige los bugs que dejaron Review o Deploy |
| `/factory-review <PRD>` | Pasa los e2e y Bruno en un entorno desechable, revisa y escribe el informe |
| `/factory-deploy <PRD>` | Despliega con Docker Compose, verifica, consulta Prometheus a los 6 minutos y escribe el informe |
| `/verify` | Formato, vet, build, código generado, pruebas unitarias y de integración, y linter, fuera de una fase |
| `/ship` | Commit convencional y PR con `gh` (si existe) |
| `/workflow factory <tarea o PRD>` | El mismo ciclo en segundo plano |

`<PRD>` es su número (`0003`) o su ruta.

La factory se para en dos casos: para que **apruebes el PRD**, que solo puedes hacer tú, y cuando una puerta no se cumple. En ese caso te dice cuál, y al repetir `/factory 0003` sigue por donde toca: si Review dejó un bug, por Build.

Si falla el despliegue, la versión nueva sigue levantada y tú decides si se corrige o se despliega el último commit que funcionaba.

Si Build necesita una decisión que ningún ADR cubre, o cambiar el PRD, este vuelve a `borrador` y te pide otra aprobación.

El workflow no puede preguntarte nada a mitad. Con una tarea solo hace Plan y deja el PRD en `borrador`; cuando lo apruebes en la conversación, vuelve a lanzarlo con su número.

## Sin interrupciones (always-approve)

```bash
./factory.sh grok
```

Abre Grok con `--always-approve`: edita y ejecuta sin preguntar, también en los subagentes. Admite los argumentos de `grok`, como `-p`. En una sesión ya abierta, `/always-approve` lo activa y lo desactiva. `./factory.sh claude` hace lo mismo con Claude Code.

Es un lanzador porque Grok no acepta ese modo desde el `.grok/config.toml` del proyecto. Para tenerlo en todos tus proyectos, pon `permission_mode = "always-approve"` bajo `[ui]` en `~/.grok/config.toml`. Entonces basta con `grok`.

Las reglas `deny` y los hooks siguen activos: `docker compose … down -v` todavía pide confirmación, y el PRD lo sigues aprobando tú. Con código o datos en los que no confíes, úsalo en un contenedor.

## Quién hace qué

| Fase | Agentes | Quién escribe en `knowledge/` |
|------|---------|-------------------------------|
| Plan | `explorer` localiza el código, `planner` redacta | El agente principal guarda el PRD y los ADR |
| Build | `implementer` escribe el código y sus pruebas, `tester` los e2e y las peticiones de Bruno | Nadie |
| Review | `tester` ejecuta, `security` audita, `reviewer` revisa | `reviewer`: informe y `practices/` |
| Deploy | `deployer` despliega, prueba y observa | `deployer`: informe y `practices/` |

El estado del PRD solo lo cambia el agente principal, después de comprobar la puerta.

## Qué hay en `.grok/`

| Ruta | Rol |
|------|-----|
| `agents/` | Tipos spawnables: `explorer`, `planner`, `implementer`, `tester`, `security`, `reviewer`, `deployer` |
| `roles/` y `personas/` | Capacidad, esfuerzo y contratos de archivos (`prd_file`, `review_file`, `monitoring_file`) |
| `rules/` | Convenciones que se inyectan en cada sesión |
| `skills/` | Los comandos de la tabla de arriba |
| `hooks/` | Los 15 eventos nativos de Grok |
| `workflows/factory.js` | El ciclo con `host.agent` |
| `config.toml` | MCP + permisos de proyecto |
| `sandbox.toml` | Perfil `factory` (opt-in) |

`~/.grok/config.toml` no se toca. Un `.grok/config.toml` de proyecto solo aporta `[mcp_servers]`, `[permission]`, `[plugins]` y `[env]`.

## Convivencia con el harness de Claude Code

Grok también lee `CLAUDE.md` y casi todo `.claude/`: skills, agentes, reglas, permisos y hooks. Si un skill o un agente se llama igual en los dos sitios, gana el de `.grok/` y no aparece repetido. Los hooks no se sustituyen: se ejecutan los de los dos.

Para que Grok ignore los skills, las reglas y los hooks de Claude Code en una sesión:

```bash
GROK_CLAUDE_SKILLS_ENABLED=false GROK_CLAUDE_RULES_ENABLED=false GROK_CLAUDE_HOOKS_ENABLED=false grok
```

Aun así seguirá leyendo `CLAUDE.md`, `.claude/agents/` y los permisos de `.claude/settings.json`.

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

Sirve para Plan. Las otras fases necesitan salir de él: en Linux el perfil oculta el socket de Docker, que usan las pruebas de integración, Review y Deploy, y no deja escribir en la caché de Go (`~/.cache/go-build`).

## Hooks

`.grok/hooks/factory.json` cubre los 15 eventos nativos y audita en `.grok/hooks/logs/` (gitignored). Además:

| Evento | Qué hace |
|--------|----------|
| `PreToolUse` | Deniega `rm -rf /`, `git push --force` (sin lease), `curl \| sh`, escrituras a secretos y editar a mano `.env`, claves, `go.sum` o el código que generan sqlc y swaggo |
| `PreToolUse` | Pide confirmación para `docker compose … down -v`, que borra la base de datos. El proyecto desechable `factory-review` no la necesita |
| `PostToolUse` | Pasa `gofmt -w` al archivo Go recién editado |
| `Stop` | Si hay cambios en Go, no deja terminar el turno hasta que pasen formato, vet y build |

Los dos últimos no hacen nada mientras no exista `go.mod`. El de `Stop` se rinde si el mismo fallo se repite después de avisar, y te lo muestra. No pasa las pruebas: de eso se encargan `tester` y `/verify`.

Para comprobar los hooks:

```bash
.grok/hooks/scripts/smoke_test.sh
```

Handlers `http` y `prompt` no están activos: HTTP necesita un endpoint de confianza; los prompt hooks solo corren si el cliente los contesta.

## Permisos

Deny de `rm -rf`, force-push y lectura de `.env` / `*.pem`. Allow estrecho para `git status/diff/log`, `gh`, los objetivos de `make` que comprueban o generan código y `docker compose ps/logs`. Los que levantan servicios (`test-integration`, `review-env`, `deploy`, `bruno`) piden permiso.
