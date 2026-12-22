# ADR 0001: stack del backend en Go

- **Estado:** aceptado; sustituido en parte por los ADR [0002](0002-datos-sqlc-goose.md) (acceso a datos y migraciones) y [0003](0003-estructura-ddd.md) (estructura), y ampliado por el [0004](0004-api-swaggo-bruno.md) (documentación de la API)
- **Fecha:** 2026-12-22
- **PRD:** ninguno; es la base del proyecto

## Contexto

La factory construye backends en Go con dos harness distintos. Sin una base común, cada uno elegiría librerías y estructura por su cuenta.

## Decisión

- **Go 1.27.** Servidor HTTP con `net/http` y las rutas con método y comodines de `ServeMux`. Logs con `log/slog` en JSON.
- **PostgreSQL con `pgx`**, SQL escrito a mano y siempre parametrizado.
- **Migraciones versionadas** en `migrations/`, solo hacia delante. La herramienta se decide en un ADR con el primer PRD que necesite tablas.
- **Estructura:** `cmd/api/` arranca y conecta las piezas; `internal/<dominio>/` contiene handler → service → repository.
- **Métricas** con `github.com/prometheus/client_golang`.
- **Configuración** solo por variables de entorno.
- **Despliegue** local con Docker Compose, con Prometheus y Grafana.

Todo servicio cumple este contrato, del que dependen las plantillas, los e2e, las alertas y el dashboard:

| Qué | Valor |
| :- | :- |
| `HTTP_ADDR` | Dirección de la API. En el contenedor, `:8080` |
| `METRICS_ADDR` | Dirección de `GET /metrics`, en un puerto aparte que no se publica. En el contenedor, `:9091` |
| `DATABASE_URL` | Conexión a PostgreSQL |
| `GET /healthz` | 200 si el proceso responde. No consulta dependencias |
| `GET /readyz` | 200 si puede atender tráfico, base de datos incluida; si no, 503 |
| `http_requests_total` | Contador con etiquetas `route`, `method` y `code` |
| `http_request_duration_seconds` | Histograma con las mismas etiquetas |
| `route` | El patrón registrado (`GET /orders/{id}`), nunca la ruta real, que dispararía el número de series |

## Alternativas

- **Gin, Echo o chi:** desde Go 1.22, `ServeMux` cubre métodos y comodines. No compensan la dependencia.
- **GORM:** oculta el SQL que se ejecuta y complica optimizarlo.
- **sqlc:** buena opción cuando haya muchas consultas. Hoy añade un paso de generación sin necesidad.
- **OpenTelemetry:** aporta trazas entre servicios, y de momento hay uno solo.

## Consecuencias

- Pocas dependencias y código que cualquiera que sepa Go puede leer.
- El middleware y la validación se escriben a mano.
- Se revisa si hay más de un servicio, si las consultas a mano se vuelven repetitivas o si el despliegue deja de ser local.
