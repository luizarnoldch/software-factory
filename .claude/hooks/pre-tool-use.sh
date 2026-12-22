#!/usr/bin/env bash
# PreToolUse · antes de cada comando o edición. Falla cerrado: sin jq, no se ejecuta nada.
# Las reglas están en lib/guard.sh y config.sh.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 2
. "$HOOKS_DIR/lib/guard.sh"
load COMMAND='.tool_input.command' FILE='.tool_input.file_path // .tool_input.notebook_path'
if [ -n "$COMMAND" ]; then guard_command "$COMMAND"; else guard_path "$FILE"; fi
[ -n "$GUARD" ] || exit 0
log_event "{tool: .tool_name, target: (.tool_input.command // .tool_input.file_path), decision: \"$GUARD\"}"
emit_permission "$GUARD" "$GUARD_REASON"
