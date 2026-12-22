#!/usr/bin/env bash
# PreSkillShellCommand · antes de cada !`comando` incrustado en una skill, que no pasa
# por PreToolUse. Aquí no se puede preguntar: "ask" también bloquea.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 2
. "$HOOKS_DIR/lib/guard.sh"
load COMMAND='.tool_input.command'
guard_command "$COMMAND"
[ -n "$GUARD" ] || exit 0
log_event '{skill: .command_name, target: .tool_input.command, decision: "deny"}'
emit_permission deny "$GUARD_REASON"
