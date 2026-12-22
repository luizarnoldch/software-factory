#!/usr/bin/env bash
# SessionEnd · al terminar la sesión. Presupuesto corto: sin red ni tareas largas.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event "{reason, edits: $(count edits)}"
rotate_log
if [ -n "$SESSION_ID" ]; then rm -rf "$STATE_DIR"; fi
exit 0
