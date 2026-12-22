#!/usr/bin/env bash
# UserPromptSubmit · antes de que Claude procese un prompt.
# Bloquea los que contienen credenciales. El texto puede quedar en el transcript local:
# si la credencial es real, rótala.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{length: (.prompt | length)}'
[ "$HARNESS_BLOCK_PROMPT_SECRETS" = "1" ] || exit 0
jq -c -L "$HOOKS_DIR/lib" 'include "secrets";
  if (.prompt // "" | has_secret) then {
    decision: "block",
    reason: "El prompt parece contener una credencial y no se ha enviado. Quítala, o rótala si es real. (HARNESS_BLOCK_PROMPT_SECRETS en .claude/hooks/config.sh)",
    hookSpecificOutput: {hookEventName: "UserPromptSubmit", suppressOriginalPrompt: true}
  } else empty end' <<<"$INPUT"
