#!/usr/bin/env bash
# Format a Go file right after it is edited. Fail-open; a no-op without go.mod.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local path error
  path="$(factory_tool_path)"
  if [[ "$path" != *.go || ! -f "$path" || ! -f "$(factory_workspace_root)/go.mod" ]] \
    || ! command -v gofmt >/dev/null 2>&1; then
    exit 0
  fi

  if ! error="$(gofmt -w -- "$path" 2>&1)"; then
    factory_reply "$(jq -nc --arg error "${error:0:2000}" '{
      hookSpecificOutput: {
        hookEventName: "PostToolUse",
        additionalContext: ("gofmt could not parse the file:\n" + $error)
      }
    }')"
  fi
  exit 0
}

main
