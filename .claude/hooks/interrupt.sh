#!/usr/bin/env bash
# Interrupt · cuando se interrumpe el turno (Esc, Ctrl+C u otra sesión).
# Reinicia los contadores de fallos: tras una interrupción suele cambiar el enfoque.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{source, reason, via}'
rm -f "$STATE_DIR"/failure-* 2>/dev/null
exit 0
