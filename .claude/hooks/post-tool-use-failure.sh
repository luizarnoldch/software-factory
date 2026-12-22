#!/usr/bin/env bash
# PostToolUseFailure · cuando falla una herramienta.
# Si la misma llamada falla HARNESS_FAILURE_LIMIT veces, sugiere cambiar de enfoque.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load INTERRUPTED='.is_interrupt' KEY='[.tool_name, .tool_input.command // .tool_input.file_path // .tool_input] | tojson'
# Solo la primera línea del error: el resto es salida del comando y puede contener datos.
log_event '{tool: .tool_name, target: (.tool_input.command // .tool_input.file_path), error: (.error | tostring | split("\n")[0])}'
[ "$INTERRUPTED" != "true" ] || exit 0
name="failure-$(printf '%s' "$KEY" | cksum | cut -d' ' -f1)"
bump "$name"
times="$(count "$name")"
if [ "$times" -ge "$HARNESS_FAILURE_LIMIT" ]; then
  emit_context "Esta misma llamada ha fallado $times veces. No la repitas igual: lee el error completo, comprueba tus suposiciones y prueba otro enfoque, o explica el bloqueo."
fi
exit 0
