#!/usr/bin/env bash
# SubagentStop · al terminar un subagente. Solo registra.
# No valides aquí el informe: puede entregarse con la herramienta SubagentHandback, y
# entonces last_assistant_message no lo contiene.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{agent_id, length: (.last_assistant_message | length)}'
exit 0
