#!/usr/bin/env bash
# Audit trail for factory lifecycle hooks. Fail-open; never blocks.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

stop_nudge() {
  local text
  text="$(printf '%s' "$EVENT_JSON" | jq -r '
    (.last_assistant_message // .lastAssistantMessage // "") | ascii_downcase
  ')"
  [[ -n "$text" ]] || return 1

  local verifyish=0 tested=0
  case "$text" in
    *factory*|*verify*|*tester*|*implement*) verifyish=1 ;;
  esac
  case "$text" in
    *"cargo test"*|*pytest*|*"npm test"*|*"pnpm test"*|*"yarn test"*|*"go test"*|*"tests passed"*|*"no runner"*)
      tested=1
      ;;
  esac

  if [[ "$verifyish" -eq 1 && "$tested" -eq 0 ]]; then
    factory_reply "$(jq -nc '{
      hookSpecificOutput: {
        hookEventName: "Stop",
        additionalContext: "Factory verify: state whether tests/lint ran (command + outcome) or that no runner exists. Do not call the work done if they were skipped."
      }
    }')"
    return 0
  fi
  return 1
}

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local extra name tool notification
  extra='{}'
  tool="$(printf '%s' "$EVENT_JSON" | jq -r '.tool_name // .toolName // empty')"
  notification="$(printf '%s' "$EVENT_JSON" | jq -r '.notification_type // .notificationType // empty')"
  if [[ -n "$tool" ]]; then
    extra="$(jq -nc --arg tool "$tool" '{tool: $tool}')"
  fi
  if [[ -n "$notification" ]]; then
    extra="$(printf '%s' "$extra" | jq -c --arg notification "$notification" '. + {notification: $notification}')"
  fi
  factory_log_event "$extra"

  name="$(factory_event_name)"
  if [[ "${name,,}" == "stop" ]]; then
    stop_nudge || true
  fi
  exit 0
}

main
