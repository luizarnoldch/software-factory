#!/usr/bin/env bash
# StopFailure · cuando un error de la API corta el turno. Solo registra y notifica.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load ERROR='.error'
log_event '{error, error_details}'
emit_notification "Turno interrumpido por la API: ${ERROR:-unknown}"
