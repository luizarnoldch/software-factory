# Los comandos de la factory. Cuándo se usa cada uno está en knowledge/README.md.
# Funciona con el make 3.81 de macOS. Ningún objetivo borra los datos desplegados.

SQLC := docker run --rm -u "$$(id -u):$$(id -g)" -v "$(CURDIR)":/src -w /src sqlc/sqlc:1.31.1
SWAG := go run github.com/swaggo/swag/cmd/swag@v1.16.6 init --quiet --parseInternal -g cmd/api/main.go -d . --exclude ./templates --ot go,json
GOVULNCHECK := go run golang.org/x/vuln/cmd/govulncheck@v1.11.0
# La caché de módulos es la de la máquina, para no descargarlos en cada ejecución.
GOLANGCI := docker run --rm -u "$$(id -u):$$(id -g)" -e HOME=/tmp -e GOFLAGS=-buildvcs=false \
	-v "$$(go env GOMODCACHE)":/go/pkg/mod -v "$(CURDIR)":/app -w /app golangci/golangci-lint:v2.16.0 golangci-lint
REVIEW := docker compose -p factory-review

APP_PORT ?= 8080
PROMETHEUS_PORT ?= 9090
GRAFANA_PORT ?= 3000

# Con `make -j`, los pasos de un entorno se pisarían.
.NOTPARALLEL:
.DEFAULT_GOAL := help
.PHONY: help generate generate-check check test test-integration lint vuln review-env migrate-new deploy bruno

help: ## Lista los objetivos
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "%-18s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

generate: ## Regenera el código de sqlc y la documentación de swaggo
	$(SQLC) generate
	$(SWAG) -o docs

generate-check: ## Falla si el código generado no corresponde a sus fuentes
	$(SQLC) diff
	@tmp="$$(mktemp -d)" && trap 'rm -rf "$$tmp"' EXIT && \
		$(SWAG) -o "$$tmp/docs" && diff -r docs "$$tmp/docs"

check: ## Formato, vet con y sin etiquetas, y compilación
	@files="$$(gofmt -l . | grep -v '^\.claude/worktrees/')"; \
		[ -z "$$files" ] || { printf 'Sin formatear (gofmt -w):\n%s\n' "$$files"; exit 1; }
	go vet ./...
	go vet -tags=integration,e2e,deploy ./...
	go build -o /dev/null ./...

test: ## Pruebas unitarias
	go test -race ./...

test-integration: ## Unitarias y de integración, con un PostgreSQL desechable
	@docker run -d --name factory-test-db -e POSTGRES_PASSWORD=test -p 127.0.0.1:15432:5432 postgres:18-alpine >/dev/null || exit 1; \
		trap 'docker rm -fv factory-test-db >/dev/null' EXIT; \
		for i in $$(seq 60); do docker exec factory-test-db pg_isready -q -h 127.0.0.1 -U postgres && break; sleep 1; done; \
		TEST_DATABASE_URL='postgres://postgres:test@localhost:15432/postgres?sslmode=disable' \
			go test -race -count=1 -tags=integration ./...

lint: ## Linter y dirección de las dependencias entre capas
	$(GOLANGCI) run
	@imports="$$(go list -f '{{range .Imports}}{{$$.ImportPath}} -> {{.}}{{"\n"}}{{end}}' ./...)" || exit 1; \
		! printf '%s\n' "$$imports" | grep -E '/(domain|application) -> .*/infrastructure(/|$$)'

vuln: ## Vulnerabilidades conocidas en las dependencias
	$(GOVULNCHECK) ./...

# Desechable: otro proyecto de Compose, otro puerto y contraseñas de un solo uso.
review-env: ## Levanta el entorno de revisión, pasa los e2e y Bruno, y lo retira
	@export APP_PORT=18080 POSTGRES_PASSWORD="$$(openssl rand -hex 16)" GRAFANA_ADMIN_PASSWORD=unused; \
		trap '$(REVIEW) down -v' EXIT; \
		$(REVIEW) up -d --build --wait && \
		E2E_BASE_URL=http://localhost:18080 go test -tags=e2e -count=1 ./e2e/... && \
		$(REVIEW) run --rm --no-deps bruno || \
		{ $(REVIEW) logs --tail 50; exit 1; }

migrate-new: ## Crea una migración vacía: make migrate-new name=create_orders
	@case '$(name)' in '' | *[!a-z0-9_]*) echo 'Uso: make migrate-new name=create_orders' >&2; exit 2 ;; esac
	@last="$$(ls migrations | sed -n 's/^0*\([0-9][0-9]*\)_.*\.sql$$/\1/p' | sort -n | tail -n 1)"; \
		file="$$(printf 'migrations/%05d_%s.sql' "$$(($${last:-0} + 1))" '$(name)')"; \
		printf -- '-- +goose Up\n' >"$$file" && echo "$$file"

deploy: ## Despliega con Prometheus y Grafana, y pasa los e2e y las pruebas de despliegue
	APP_PORT=$(APP_PORT) PROMETHEUS_PORT=$(PROMETHEUS_PORT) GRAFANA_PORT=$(GRAFANA_PORT) \
		docker compose --profile monitoring up -d --build --wait
	E2E_BASE_URL=http://localhost:$(APP_PORT) PROMETHEUS_URL=http://localhost:$(PROMETHEUS_PORT) \
		GRAFANA_URL=http://localhost:$(GRAFANA_PORT) go test -tags=e2e,deploy -count=1 ./e2e/...

bruno: ## Lanza las peticiones de Bruno contra lo desplegado
	docker compose run --rm --no-deps bruno
