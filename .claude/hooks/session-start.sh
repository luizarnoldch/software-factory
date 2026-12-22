#!/usr/bin/env bash
# SessionStart · al iniciar, reanudar, limpiar, compactar o bifurcar la sesión.
# Da a Claude el estado del repositorio y avisa si reanudar va a salir caro.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load SOURCE='.source' TOKENS='.context_tokens' EXPIRED='.prompt_cache_likely_expired' COST='.estimated_cache_write_usd'
log_event '{source, model, context_tokens}'
load_direnv "$HOOK_CWD"

context=""
if git -C "$HOOK_CWD" rev-parse --git-dir >/dev/null 2>&1; then
  branch="$(git -C "$HOOK_CWD" branch --show-current)"
  changes="$(git -C "$HOOK_CWD" status --porcelain 2>/dev/null)"
  commits="$(git -C "$HOOK_CWD" log --oneline -5 2>/dev/null)"
  context="Rama actual: ${branch:-HEAD desacoplado}"
  for protected in $HARNESS_PROTECTED_BRANCHES; do
    if [ "$branch" = "$protected" ]; then
      context="$context (protegida: crea una rama antes de hacer commits)"
    fi
  done
  if [ -n "$changes" ]; then
    total="$(printf '%s\n' "$changes" | wc -l | tr -d ' ')"
    context="$context
Cambios sin confirmar ($total):
$(printf '%s\n' "$changes" | head -n 20)"
  fi
  context="$context
Últimos commits:
${commits:-(ninguno)}"
fi

warning=""
if [ "$EXPIRED" = "true" ] && [ "${TOKENS:-0}" -ge "$HARNESS_SWITCH_WARN_TOKENS" ]; then
  warning="$(jq -nr --argjson t "$TOKENS" --argjson c "${COST:-0}" \
    '"Reanudar reenvía ~\($t / 1000 | round)k tokens sin caché (~$\($c * 100 | round / 100)). /clear o /compact lo reducen."')"
fi

jq -nc --arg c "$context" --arg w "$warning" '
  {hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $c}}
  + (if $w == "" then {} else {systemMessage: $w} end)'
