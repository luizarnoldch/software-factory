# Instrucciones del proyecto

<!--
Se carga entero en cada sesión: mantenlo por debajo de unas 150 líneas.
No importa AGENTS.md porque en este repositorio contiene instrucciones propias de Grok.
Si unificas ambos, deja aquí `@AGENTS.md` y el apartado "Claude Code".
-->

## Qué es

Una software factory de backends en Go: lleva una petición por cuatro fases, Plan → Build → Review → Deploy y monitoreo, y guarda lo aprendido en `knowledge/`. La usan por igual dos harness, el de Claude Code y el de Grok.

Este repositorio es la factory. La aplicación la crea la fase Build la primera vez, en esta misma raíz y a partir de `templates/`: Go, PostgreSQL, Docker Compose, Prometheus y Grafana (`knowledge/adr/0001-stack-backend-go.md`). Si no hay `go.mod`, todavía no existe.

## Comandos

| Para | Comando |
| :- | :- |
| Instalar | `go mod download` |
| Formato | `gofmt -l .` no debe listar nada |
| Comprobaciones rápidas | `go vet ./... && go vet -tags=integration,e2e,deploy ./... && go build -o /dev/null ./...` |
| Pruebas unitarias | `go test -race ./...` |
| Una sola prueba | `go test -race -run '^TestName$' ./internal/<paquete>` |
| Pruebas del harness | `.claude/tests/run.sh` |

Los de Go se ejecutan en la raíz y necesitan `go.mod`. Las pruebas de integración, el linter, las vulnerabilidades, los e2e, el entorno de revisión y el despliegue están en `knowledge/README.md`.

## Estructura

- `knowledge/README.md` es el contrato: fases, estados del PRD, formato de los hallazgos y comandos. Léelo antes de trabajar en una fase. Si contradice a otro archivo, manda el contrato.
- `templates/` solo sirve para empezar. Una vez copiada, la app es dueña de sus archivos, y cambiar la plantilla no la cambia.
- Código de la app: `cmd/api/` arranca y conecta las piezas; `internal/<dominio>/` contiene handler → service → repository, con las dependencias en ese único sentido. Los e2e van en `e2e/` y las migraciones, en `migrations/`.

## Cómo trabajar

- Responde en español. El código y los identificadores van en inglés.
- Lee el código vecino antes de escribir y sigue sus convenciones, aunque prefieras otras.
- Haz el cambio más pequeño que resuelva lo pedido. Lo que encuentres roto fuera del alcance, menciónalo sin arreglarlo.
- Si la petición es ambigua y la respuesta cambia el resultado, pregunta. Si no, elige lo razonable y dilo.
- Los comentarios explican el porqué, no lo que ya dice el código.
- No añadas dependencias, capas ni opciones de configuración que nadie haya pedido.

## Antes de dar algo por terminado

1. Ejecuta las comprobaciones y las pruebas de lo que has tocado.
2. Relee el diff completo y quita restos de depuración.
3. Informa de lo que ha pasado de verdad: si algo falla o no se ha probado, dilo.

## Particularidades

- Un PRD pasa a `aprobado` solo cuando lo dice una persona. Ningún agente aprueba por su cuenta.
- `docker compose down -v` borra la base de datos desplegada. Solo se usa con `-p factory-review`, el entorno desechable de Review.
- El `.env` del despliegue lo crea una persona a partir de `.env.example`. El entorno de revisión no lo necesita.
- `go.mod` ignora `templates/`, como pide `templates/README.md`. Si no lo hiciera, `./...` incluiría las plantillas en las comprobaciones de la app.

## Claude Code

- Una funcionalidad nueva va por la factory: `/factory <tarea>`, o `/factory NNNN` para continuar un PRD. Cada fase tiene también su skill: `/factory-plan`, `/factory-build`, `/factory-review` y `/factory-deploy`.
- Delega en `planner` el diseño de cambios que toquen varios archivos, y en `code-reviewer` la revisión antes de abrir un PR.
- Para entender una parte amplia del código, usa la skill `research`: evita llenar esta conversación de archivos leídos.
- Los hooks de `.claude/hooks/` bloquean algunas acciones y explican el motivo. Corrige la causa; no busques otra forma de ejecutar lo mismo.
- La configuración del harness se explica en la skill `harness-guide`.
- `.grok/`, `AGENTS.md` y el `README.md` de la raíz son del harness de Grok. No los modifiques al trabajar en el de Claude Code. `knowledge/` y `templates/` son de los dos.
