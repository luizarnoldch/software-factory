#!/usr/bin/env bash
# Configuración de los hooks. Es el único archivo que hay que adaptar por proyecto.
# Los ajustes personales van en config.local.sh (mismo formato, ignorado por git).
# shellcheck disable=SC2034,SC2016  # las variables se usan desde los hooks; los comandos, con bash -c

# --- Comandos del proyecto -------------------------------------------------
# Vacío = la puerta correspondiente no hace nada.
# Hacen lo mismo que `make check` y `make test`, sin depender del Makefile, y sin go.mod no hacen nada. `go list` está porque `go vet` y
# `go test` fallan si no encuentran ningún paquete, como en un módulo recién creado.
HARNESS_SETUP_CMD='[ ! -f go.mod ] || go mod download' # Setup (init)
# Stop: formato y comprobaciones rápidas, con y sin las etiquetas de integración y e2e.
# gofmt entra en carpetas ocultas; los worktrees son trabajo a medias de otra sesión.
HARNESS_CHECK_CMD='[ -f go.mod ] || exit 0; f="$(gofmt -l . 2>/dev/null | grep -v "^\.claude/worktrees/")"; [ -z "$f" ] || { echo "gofmt -l: $f"; exit 1; }; '
HARNESS_CHECK_CMD+='for t in "" integration,e2e,deploy; do p="$(go list -e -tags=$t ./...)" || exit 1; [ -z "$p" ] || go vet -tags=$t ./... || exit 1; done; go build -o /dev/null ./...'
# TaskCompleted: solo las unitarias. Las de integración necesitan una base de datos.
HARNESS_TEST_CMD='[ -f go.mod ] || exit 0; p="$(go list -e ./...)" || exit 1; [ -z "$p" ] || go test -race ./...'

# Se llama con la ruta absoluta de cada archivo que Claude edita (PostToolUse), desde la raíz.
harness_format_file() {
  case "$1" in
    *.go) [ ! -f go.mod ] || gofmt -w "$1" ;;
    *) return 0 ;;
  esac
}

# Texto que recibe Claude al cambiar a un modelo (PostModelSwitch). Vacío = nada.
harness_model_note() {
  case "$1" in
    # *haiku*) echo "Modelo ligero: delega el diseño al agente planner." ;;
    *) return 0 ;;
  esac
}

# --- Protecciones ----------------------------------------------------------
HARNESS_PROTECTED_BRANCHES="main master"
# Globs separados por espacios; se comparan con el nombre y con la ruta completa.
HARNESS_PROTECTED_FILES=".env .env.* *.pem *.key *.p12 *.pfx id_rsa* id_ed25519* */.git/*"
HARNESS_PROTECTED_EXCEPTIONS=".env.example .env.sample .env.template"
# Los genera el gestor de paquetes; editarlos a mano los corrompe.
HARNESS_LOCKFILES="package-lock.json bun.lock bun.lockb yarn.lock pnpm-lock.yaml poetry.lock uv.lock Cargo.lock go.sum composer.lock Gemfile.lock"
# Los generan sqlc y swaggo (make generate): lo que se cambie a mano se pierde al regenerar.
HARNESS_GENERATED_FILES="*/infrastructure/postgres/db/*.go */docs/docs.go */docs/swagger.json"
HARNESS_BLOCK_PROMPT_SECRETS=1   # UserPromptSubmit: 0 para desactivar
HARNESS_DISABLED_COMMANDS=""     # UserPromptExpansion: nombres separados por espacios
HARNESS_BLOCKED_MODELS=""        # PreModelSwitch: fragmentos de ID, p. ej. "opus-4-6"

# --- Umbrales --------------------------------------------------------------
HARNESS_EDIT_CHECKPOINT=15          # PostToolBatch: ediciones entre recordatorios (0 = nunca)
HARNESS_FAILURE_LIMIT=3             # PostToolUseFailure: fallos iguales antes de avisar
HARNESS_TASK_MIN_SUBJECT=10         # TaskCreated: longitud mínima del título
HARNESS_SWITCH_WARN_TOKENS=50000    # PreModelSwitch y SessionStart: avisar del coste
HARNESS_LOG_MAX_KB=5120             # SessionEnd: tamaño a partir del cual se rota el log

# --- Worktrees -------------------------------------------------------------
HARNESS_WORKTREE_BASE="fresh"       # fresh = rama por defecto del remoto | head = HEAD local
