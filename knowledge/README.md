# Knowledge

La memoria del proyecto y el contrato de la software factory. La leen y la escriben por igual el harness de Claude Code y el de Grok: si cambia el proceso, se cambia aquí primero y después en los dos.

## Qué hay

| Carpeta | Contenido | Nombre de archivo | Lo escribe |
| :- | :- | :- | :- |
| `prd/` | Qué se construye y para qué | `NNNN-<nombre>.md` | Plan |
| `adr/` | Decisiones técnicas y su motivo | `NNNN-<decisión>.md` | Plan |
| `reviews/` | Resultado de cada revisión | `AAAA-MM-DD-prd-NNNN.md` | Review |
| `monitoring/` | Resultado de cada despliegue y lo observado en producción | `AAAA-MM-DD-prd-NNNN.md` | Deploy |
| `practices/` | Buenas prácticas y patrones de Go | `go-practices.md`, `go-patterns.md` | Review |

Cada carpeta con archivos numerados o fechados tiene su `_template.md`. `NNNN` es el siguiente número libre de esa carpeta. Si ya existe un archivo con la misma fecha y PRD, se amplía en vez de crear otro.

## Fases

Cada fase tiene el mismo nombre en los dos harness: `/factory-plan`, `/factory-build`, `/factory-review` y `/factory-deploy`. `/factory <tarea>` las encadena, y se para donde haga falta una persona.

El PRD lleva el estado: `borrador` → `aprobado` → `construido` → `revisado` → `desplegado`. Una fase no empieza si el PRD no tiene el estado de entrada, y solo lo avanza cuando se cumple su salida.

### 1. Plan · entrada: una petición

1. Leer los hallazgos pendientes, los ADR vigentes y `practices/`.
2. Preguntar solo lo que cambie el alcance o el diseño.
3. Escribir el PRD y un ADR por cada decisión difícil de revertir. Si ninguna lo es, decirlo en el PRD.
4. Indicar en el PRD qué hallazgos pendientes resuelve y cuáles se dejan para después.

**Salida:** PRD en `borrador`. **Solo una persona lo pasa a `aprobado`**; el agente lo escribe cuando esa persona lo confirma. Aprobar el PRD acepta también los ADR que cita.

### 2. Build · entrada: PRD `aprobado`, o con algún `bug` pendiente

1. Si falta algo de la base del proyecto, copiarlo de [`templates/`](../templates/README.md).
2. Implementar el PRD paso a paso, con pruebas unitarias y de integración.
3. Escribir en `e2e/` una prueba por cada criterio de aceptación.
4. Si aparece una decisión que ningún ADR cubre, o hay que cambiar el PRD, parar y volver a Plan: el PRD pasa a `borrador`, con una línea `Vuelve de Build:` y la duda en "Riesgos y preguntas abiertas", y necesita otra aprobación. Plan la resuelve y la quita.

Para corregir los `bug` de Review o de Deploy, el PRD entra en `construido` o `revisado` y sale en `construido`, así que Review se repite. No hace falta aprobarlo otra vez si no cambia el alcance.

**Salida:** comprobaciones y pruebas en verde → `construido`.

### 3. Review · entrada: PRD `construido`

1. Levantar el entorno de revisión, pasar los e2e y retirarlo.
2. Revisar el diff contra el PRD, los ADR y `practices/`: corrección, seguridad, pruebas y patrones.
3. Pasar el linter y el análisis de vulnerabilidades.
4. Guardar el resultado en `reviews/` y cerrar los hallazgos anteriores cuyo arreglo se haya comprobado. Quien revisa no corrige: los `bug` vuelven a Build.
5. Si un hallazgo se repite o sirve para cualquier cambio futuro, añadirlo a `practices/`.

**Salida:** e2e en verde y ningún `bug` pendiente de este PRD → `revisado`. Si queda alguno, `/factory` se para y lo enseña; al volver a lanzarla con el mismo PRD, continúa en Build.

### 4. Deploy y monitoreo · entrada: PRD `revisado`

1. Levantar con Docker Compose la aplicación, Prometheus y Grafana.
2. Pasar los e2e contra lo desplegado, más las pruebas de despliegue: salud, métricas, target de Prometheus, alertas y Grafana.
3. Consultar en Prometheus errores, latencia y alertas a los 6 minutos del despliegue, que es lo que tarda en activarse la alerta más lenta, con una ventana de 10 minutos para que incluya el tráfico de los e2e. Las pruebas de despliegue se ejecutan antes y no la verían.
4. Guardar el resultado en `monitoring/`, también si ha fallado.

**Salida:** todo en verde → `desplegado`. Si algo falla, el PRD se queda en `revisado` y el `bug` vuelve a Build. La versión que falla sigue levantada: se dice, y la persona decide si se corrige o se despliega el último commit que funcionaba, si lo hay.

## Hallazgos

Una línea por hallazgo, con el mismo formato en `reviews/` y `monitoring/`:

```text
- [ ] **bug** · `internal/order/service.go:42` · qué falla y en qué caso → qué hacer
```

- Gravedad: `bug` (hay que corregirlo), `suggestion` (mejora con motivo) o `nit` (menor).
- `[ ]` es pendiente y `[x]` es cerrado. Al cerrarlo se añade cómo: `→ resuelto en PRD 0004` o `→ descartado: motivo`.
- Los hallazgos no se borran.

Los pendientes, que son entrada obligatoria de Plan:

```bash
grep -rn --exclude='_template.md' '^- \[ \]' knowledge/reviews knowledge/monitoring
```

## Comandos

Son los mismos en los dos harness. Se ejecutan en la raíz, cuando existe `go.mod` y algún paquete: sin paquetes, `go vet` y `go test` fallan.

| Para | Comando |
| :- | :- |
| Formato | `gofmt -l .` no debe listar nada; se arregla con `gofmt -w <archivo>` |
| Comprobar | `go vet ./... && go vet -tags=integration,e2e,deploy ./... && go build -o /dev/null ./...` |
| Pruebas unitarias | `go test -race ./...` |
| Una prueba | `go test -race -run '^TestName$' ./internal/<paquete>` |
| Linter | `golangci-lint run` |
| Vulnerabilidades | `go run golang.org/x/vuln/cmd/govulncheck@v1.11.0 ./...` |

Sin `golangci-lint` instalado:

```bash
docker run --rm -v "$PWD":/app -w /app golangci/golangci-lint:v2.16.0 golangci-lint run
```

**Pruebas de integración.** Llevan `//go:build integration` y leen `TEST_DATABASE_URL`, que apunta a un PostgreSQL desechable. El bloque pasa también las unitarias.

```bash
(
  docker run -d --name factory-test-db -e POSTGRES_PASSWORD=test -p 127.0.0.1:15432:5432 postgres:18-alpine || exit 1
  trap 'docker rm -fv factory-test-db >/dev/null' EXIT    # después de crearlo: no borra el de otra ejecución
  for i in $(seq 60); do docker exec factory-test-db pg_isready -q -h 127.0.0.1 -U postgres && break; sleep 1; done
  TEST_DATABASE_URL='postgres://postgres:test@localhost:15432/postgres?sslmode=disable' \
    go test -race -count=1 -tags=integration ./...
)
```

**Entorno de revisión.** Es desechable: otro proyecto de Compose, otro puerto y contraseñas de un solo uso, así que no necesita `.env` ni toca lo desplegado. Se ejecuta entero, con los paréntesis: así las contraseñas no se quedan en la sesión, donde tendrían prioridad sobre `.env` en el despliegue, y el entorno se retira aunque fallen las pruebas.

```bash
(
  export APP_PORT=18080 POSTGRES_PASSWORD="$(openssl rand -hex 16)" GRAFANA_ADMIN_PASSWORD=unused
  trap 'docker compose -p factory-review down -v' EXIT
  docker compose -p factory-review up -d --build --wait &&
    E2E_BASE_URL=http://localhost:18080 go test -tags=e2e -count=1 ./e2e/... ||
    { docker compose -p factory-review logs --tail 50; exit 1; }
)
```

**Despliegue.** Es local. Lee las contraseñas de `.env`, que crea una persona a partir de `.env.example`.

```bash
docker compose --profile monitoring up -d --build --wait
E2E_BASE_URL=http://localhost:8080 PROMETHEUS_URL=http://localhost:9090 GRAFANA_URL=http://localhost:3000 \
  go test -tags=e2e,deploy -count=1 ./e2e/...
```

En el despliegue nunca se usa `down -v`: borra los datos.

Si una herramienta falta o un paso no se puede ejecutar, se dice y la fase no avanza. No se da por bueno lo que no se ha probado.
