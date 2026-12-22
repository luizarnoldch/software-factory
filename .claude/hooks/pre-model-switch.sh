#!/usr/bin/env bash
# PreModelSwitch · antes de cambiar de modelo. Bloquea HARNESS_BLOCKED_MODELS y avisa del
# coste si hay mucho contexto que reenviar.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load TO='.to_model' TOKENS='.context_tokens'
for blocked in $HARNESS_BLOCKED_MODELS; do
  case "$TO" in *"$blocked"*) block "El modelo $TO está bloqueado en este proyecto (HARNESS_BLOCKED_MODELS)." ;; esac
done
if [ "${TOKENS:-0}" -ge "$HARNESS_SWITCH_WARN_TOKENS" ]; then
  jq -c '{systemMessage: "Cambiar a \(.to_model) reenvía ~\(.context_tokens / 1000 | round)k tokens (~$\((.estimated_cache_write_usd // 0) * 100 | round / 100))."}' <<<"$INPUT"
fi
exit 0
