#!/usr/bin/env bash
# TeammateIdle · cuando un compañero de un agent team va a quedarse inactivo.
# Le devuelve el trabajo si dejó marcadores de conflicto, como mucho dos veces.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load NAME='.teammate_name'
log_event '{teammate: .teammate_name}'
conflicts="$(LC_ALL=C git -C "$HOOK_CWD" diff --check HEAD 2>/dev/null | grep 'conflict marker' | head -n 10)"
counter="idle-${NAME//[^A-Za-z0-9_-]/_}"
if [ -n "$conflicts" ] && [ "$(count "$counter")" -lt 2 ]; then
  bump "$counter"
  block "Quedan marcadores de conflicto sin resolver:
$conflicts"
fi
exit 0
