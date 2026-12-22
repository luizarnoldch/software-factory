#!/usr/bin/env bash
# Shared stdin/JSON helpers for factory hooks. Source from other scripts.

SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOKS_DIR="$(cd "$SCRIPTS_DIR/.." && pwd)"
LOG_DIR="$HOOKS_DIR/logs"
LOG_FILE="$LOG_DIR/factory.jsonl"

factory_have_jq() {
  command -v jq >/dev/null 2>&1
}

# Read stdin into EVENT_RAW / EVENT_JSON. Returns 1 if jq is missing (fail-open).
factory_read_event() {
  EVENT_RAW="$(cat)"
  if ! factory_have_jq; then
    EVENT_JSON='{}'
    return 1
  fi
  if [[ -z "${EVENT_RAW//[[:space:]]/}" ]]; then
    EVENT_JSON='{}'
    return 0
  fi
  if EVENT_JSON="$(printf '%s' "$EVENT_RAW" | jq -c . 2>/dev/null)"; then
    if ! printf '%s' "$EVENT_JSON" | jq -e 'type == "object"' >/dev/null 2>&1; then
      EVENT_JSON="$(printf '%s' "$EVENT_JSON" | jq -c '{_value: .}')"
    fi
  else
    EVENT_JSON="$(jq -nc --arg raw "${EVENT_RAW:0:2000}" '{_raw: $raw}')"
  fi
}

factory_event_name() {
  printf '%s' "$EVENT_JSON" | jq -r '
    .hook_event_name // .hookEventName // .event // "unknown"
  '
}

factory_tool_command() {
  printf '%s' "$EVENT_JSON" | jq -r '
    def as_obj:
      if type == "string" then (fromjson? // .) else . end;
    (.tool_input // .toolInput // {}) as $inp
    | ($inp | as_obj) as $o
    | if ($o | type) == "object" then ($o.command // $o.cmd // "")
      else ($o | tostring)
      end
  '
}

# $1 = extra JSON object (default {})
factory_log_event() {
  local extra="${1:-{\}}"
  mkdir -p "$LOG_DIR"
  local ts
  ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  jq -nc \
    --arg ts "$ts" \
    --argjson event "$EVENT_JSON" \
    --argjson extra "$extra" \
    '{
      ts: $ts,
      event: ($event.hook_event_name // $event.hookEventName // $event.event // "unknown"),
      session: ($event.session_id // $event.sessionId),
      cwd: $event.cwd,
      tool: ($event.tool_name // $event.toolName)
    } + $extra' >> "$LOG_FILE"
}

factory_reply() {
  printf '%s\n' "$1"
}
