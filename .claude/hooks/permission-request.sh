#!/usr/bin/env bash
# PermissionRequest · cuando Claude Code va a pedirte permiso.
# Registra qué se pide, para decidir después qué añadir a permissions.allow. No decide nada.
# Para aprobar o denegar por código:
#   {"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"allow"}}}
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{tool: .tool_name, target: (.tool_input.command // .tool_input.file_path // .tool_input.url)}'
exit 0
