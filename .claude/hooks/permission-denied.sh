#!/usr/bin/env bash
# PermissionDenied · cuando el modo auto deniega una acción. La denegación se respeta.
# Para invitar a reintentar: {"hookSpecificOutput":{"hookEventName":"PermissionDenied","retry":true}}
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{tool: .tool_name, target: (.tool_input.command // .tool_input.file_path), reason}'
exit 0
