#!/usr/bin/env bash
# SubagentStart · al lanzar un subagente. Le da lo que no hereda de la conversación.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{agent_id}'
branch="$(git -C "$HOOK_CWD" branch --show-current 2>/dev/null || true)"
emit_context "Directorio: $HOOK_CWD. Rama: ${branch:-ninguna}.
No hagas commits ni push. Devuelve un informe autocontenido, con rutas en formato archivo:línea, y separa lo comprobado de lo supuesto."
