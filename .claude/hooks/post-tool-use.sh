#!/usr/bin/env bash
# PostToolUse · después de cada edición: formatea el archivo y comprueba la sintaxis
# de JSON y shell. Los errores vuelven a Claude para que los corrija.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load FILE='.tool_input.file_path // .tool_input.notebook_path'
bump edits
[ -f "$FILE" ] || exit 0

problems=""
if ! out="$(cd "$(work_root)" && harness_format_file "$FILE" 2>&1)"; then
  problems="El formateador falló en $FILE:
$(printf '%s\n' "$out" | tail -n 20)"
fi
case "$FILE" in
  *tsconfig*.json | *.vscode/*.json | *devcontainer.json) ;; # admiten comentarios
  *.json) out="$(jq empty "$FILE" 2>&1)" || problems="$problems
JSON no válido en $FILE: $out" ;;
  *.sh) out="$(bash -n "$FILE" 2>&1)" || problems="$problems
Error de sintaxis en $FILE: $out" ;;
esac
[ -z "$problems" ] || block "$problems"
exit 0
