# Plantillas

La base de un backend nuevo. Las copia la fase Build la primera vez; desde entonces, el proyecto es dueño de sus copias y las adapta.

| Plantilla | Destino |
| :- | :- |
| `Dockerfile`, `.dockerignore`, `.golangci.yml`, `compose.yaml` | Raíz del proyecto |
| `e2e/` | `e2e/` |
| `deploy/` | `deploy/` |

- No se sobrescribe un archivo que ya exista.
- Después de `go mod init`, `go mod edit -ignore=./templates`: así `./...` no incluye las plantillas.
- El servicio tiene que cumplir el contrato del [ADR 0001](../knowledge/adr/0001-stack-backend-go.md): puertos, `/healthz`, `/readyz` y nombres de las métricas.
- Un proyecto sin base de datos quita de `compose.yaml` el servicio `db`, su volumen, `DATABASE_URL` y `depends_on`.
- Los comandos están en [`knowledge/README.md`](../knowledge/README.md).
