# Knowledge

La memoria del proyecto y el contrato de la software factory. La leen y la escriben por igual el harness de Claude Code y el de Grok: si cambia el proceso, se cambia aquí primero y después en los dos.

## Qué hay

| Carpeta | Contenido | Nombre de archivo | Lo escribe |
| :- | :- | :- | :- |
| `prd/` | Qué se construye y para qué | `NNNN-<nombre>.md` | Plan |
| `adr/` | Decisiones técnicas y su motivo | `NNNN-<decisión>.md` | Plan |
| `reviews/` | Resultado de cada revisión | `AAAA-MM-DD-prd-NNNN.md` | Review |
| `monitoring/` | Resultado de cada despliegue y lo observado en producción | `AAAA-MM-DD-prd-NNNN.md` | Deploy |
| `practices/` | Buenas prácticas y patrones de Go | `go-practices.md`, `go-patterns.md` | Review y Deploy |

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
2. Implementar el PRD paso a paso, con pruebas unitarias y de integración. Si cambia una consulta, una migración o una anotación, `make generate`.
3. Escribir en `e2e/` una prueba por cada criterio de aceptación y en `bruno/`, una petición con aserciones por cada endpoint nuevo o cambiado.
4. Si aparece una decisión que ningún ADR cubre, o hay que cambiar el PRD, parar y volver a Plan: el PRD pasa a `borrador`, con una línea `Vuelve de Build:` y la duda en "Riesgos y preguntas abiertas", y necesita otra aprobación. Plan la resuelve y la quita.

Para corregir los `bug` de Review o de Deploy, el PRD entra en `construido` o `revisado` y sale en `construido`, así que Review se repite. No hace falta aprobarlo otra vez si no cambia el alcance.

**Salida:** `make check`, `make generate-check` y `make test-integration` en verde → `construido`.

### 3. Review · entrada: PRD `construido`

1. Levantar el entorno de revisión, pasar los e2e y la colección de Bruno, y retirarlo.
2. Revisar el diff contra el PRD, los ADR y `practices/`: corrección, seguridad, pruebas, patrones y capas.
3. Pasar el linter, el análisis de vulnerabilidades y la comprobación del código generado.
4. Guardar el resultado en `reviews/` y cerrar los hallazgos anteriores cuyo arreglo se haya comprobado. Quien revisa no corrige: los `bug` vuelven a Build.
5. Si un hallazgo se repite o sirve para cualquier cambio futuro, añadirlo a `practices/`.

**Salida:** e2e y Bruno en verde, y ningún `bug` pendiente de este PRD → `revisado`. Si queda alguno, `/factory` se para y lo enseña; al volver a lanzarla con el mismo PRD, continúa en Build.

### 4. Deploy y monitoreo · entrada: PRD `revisado`

1. Levantar con Docker Compose la aplicación, Prometheus y Grafana. Las migraciones se aplican antes de arrancar la API; si fallan, no arranca.
2. Pasar los e2e y Bruno contra lo desplegado, más las pruebas de despliegue: salud, métricas, target de Prometheus, alertas y Grafana.
3. Consultar en Prometheus errores, latencia y alertas a los 6 minutos del despliegue, que es lo que tarda en activarse la alerta más lenta, con una ventana de 10 minutos para que incluya el tráfico de los e2e. Las pruebas de despliegue se ejecutan antes y no la verían. `rate` e `increase` no cuentan el primer valor de una serie nueva, y dan 0 en un endpoint recién añadido aunque haya tenido tráfico o errores: para esos, mirar también el valor de `http_requests_total` por `route` y `code`.
4. Guardar el resultado en `monitoring/`, también si ha fallado.
5. Si lo observado sirve para cualquier cambio futuro, añadirlo a `practices/`, con enlace al informe.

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

Son los mismos en los dos harness: objetivos del `Makefile`, que Build copia de `templates/`. Se ejecutan en la raíz, cuando existe `go.mod` y algún paquete: sin paquetes, `go vet` y `go test` fallan. `make help` los lista.

| Para | Comando |
| :- | :- |
| Formato, vet y compilación | `make check`. El formato se arregla con `gofmt -w <archivo>` |
| Pruebas unitarias | `make test` |
| Una prueba | `go test -race -run '^TestName$' ./internal/<contexto>/...` |
| Unitarias y de integración | `make test-integration` |
| Regenerar sqlc y swaggo | `make generate` |
| Código generado al día | `make generate-check` |
| Linter y capas | `make lint` |
| Vulnerabilidades | `make vuln` |
| Migración nueva | `make migrate-new name=create_orders` |
| Entorno de revisión, con e2e y Bruno | `make review-env` |
| Desplegar y probar lo desplegado | `make deploy` |
| Bruno contra lo desplegado | `make bruno` |

Hacen falta Go, Docker con Compose y `make`. sqlc, el linter y Bruno se ejecutan en contenedores con la versión fijada en el `Makefile`, así que no hay que instalarlos.

**Código generado.** `internal/<contexto>/infrastructure/postgres/db/` y `docs/` no se editan. Se cambia la consulta, la migración o la anotación, y se ejecuta `make generate`.

**Pruebas de integración.** Llevan `//go:build integration` y leen `TEST_DATABASE_URL`, que apunta a un PostgreSQL desechable. `make test-integration` lo levanta y lo retira. Las pruebas crean el esquema con `migrations.Up`.

**Entorno de revisión.** Es desechable: otro proyecto de Compose (`factory-review`), otro puerto y contraseñas de un solo uso, así que no necesita `.env` ni toca lo desplegado. Se retira aunque fallen las pruebas.

**Despliegue.** Es local. Lee las contraseñas de `.env`, que crea una persona a partir de `.env.example`. Para otros puertos: `make deploy APP_PORT=8081 PROMETHEUS_PORT=9091 GRAFANA_PORT=3001`.

En el despliegue nunca se usa `docker compose down -v`: borra los datos. Ningún objetivo del `Makefile` lo hace, y no se añade uno.

Si una herramienta falta o un paso no se puede ejecutar, se dice y la fase no avanza. No se da por bueno lo que no se ha probado.
