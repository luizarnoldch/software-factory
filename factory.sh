#!/usr/bin/env bash
# Abre Claude Code o Grok en este repositorio sin pedir permiso para cada acción (always-approve).
# Es un lanzador porque ninguno de los dos acepta ese modo desde la configuración del proyecto.
# Las reglas deny y los hooks siguen activos en los dos.
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Uso: ./factory.sh claude|grok [argumentos]

  ./factory.sh claude                        sesión interactiva
  ./factory.sh claude --continue             continúa la última conversación
  ./factory.sh grok -p "/factory-build 0003" sin interfaz
USAGE
  exit 2
}

cd "$(dirname "${BASH_SOURCE[0]}")"
harness="${1:-}"
[ $# -eq 0 ] || shift
case "$harness" in
  claude) exec claude --permission-mode bypassPermissions "$@" ;;
  grok) exec grok --always-approve "$@" ;;
  *) usage ;;
esac
