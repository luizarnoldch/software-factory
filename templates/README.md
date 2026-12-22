# Plantillas

La base de un backend nuevo. Las copia la fase Build la primera vez; desde entonces, el proyecto es dueño de sus copias y las adapta.

| Plantilla | Destino |
| :- | :- |
| `Makefile`, `Dockerfile`, `.dockerignore`, `.golangci.yml`, `compose.yaml`, `sqlc.yaml` | Raíz del proyecto |
| `cmd/migrate/`, `migrations/` | La misma ruta |
| `bruno/`, `e2e/`, `deploy/` | La misma ruta |

- No se sobrescribe un archivo que ya exista.
- `example.com/app` es un ejemplo: en los `.go` copiados se cambia por el nombre del módulo.
- Después de `go mod init`, `go mod edit -ignore=./templates`: así `./...` no incluye las plantillas.
- `sqlc.yaml` trae como ejemplo el contexto `order`: se cambia por el real, con un bloque por contexto.
- `migrations/` no compila hasta que exista la primera: `make migrate-new name=create_orders`.
- El orden que funciona la primera vez es: migración, consultas, código, `make generate` y `go mod tidy`. `cmd/api` importa `docs/`, que no existe hasta generarlo.
- El servicio tiene que cumplir el contrato del [ADR 0001](../knowledge/adr/0001-stack-backend-go.md) (puertos, `/healthz`, `/readyz` y nombres de las métricas) y servir `GET /swagger/`, como pide el [ADR 0004](../knowledge/adr/0004-api-swaggo-bruno.md).
- Un proyecto sin base de datos no copia `sqlc.yaml`, `cmd/migrate/` ni `migrations/`; quita de `compose.yaml` los servicios `db` y `migrate`, el volumen, `DATABASE_URL` y `depends_on`, y del `Makefile`, las líneas de `SQLC` y `migrate-new`.
- Los comandos están en [`knowledge/README.md`](../knowledge/README.md).
