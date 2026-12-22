#!/usr/bin/env bash
# Audit trail for factory lifecycle hooks. Fail-open; never blocks.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local extra tool notification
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
  exit 0
}

main
