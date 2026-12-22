#!/usr/bin/env bash
# Keep the turn open while changed Go code fails the format and check commands of
# knowledge/README.md. Fail-open; a no-op without go.mod.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

LAST_FAILURE_FILE="$LOG_DIR/stop_gate.last"

# Print the first failing step and its output, or nothing.
go_failure() {
  local out tags
  # gofmt walks hidden folders; worktrees hold the unfinished work of another session.
  # A syntax error shows up in go vet.
  out="$(gofmt -l . 2>/dev/null | grep -v '^\.claude/worktrees/' || true)"
  if [[ -n "$out" ]]; then
    printf 'gofmt -l .\n%s\n' "$out"
    return
  fi
  if ! out="$(go list -e ./... 2>&1)"; then
    printf 'go list ./...\n%s\n' "$out"
    return
  fi
  for tags in "" "integration,e2e,deploy"; do
    # go vet fails when nothing matches, as in a module that has no packages yet.
    if [[ -z "$(go list -e -tags="$tags" ./... 2>/dev/null)" ]]; then
      continue
    fi
    if ! out="$(go vet -tags="$tags" ./... 2>&1)"; then
      printf 'go vet %s./...\n%s\n' "${tags:+-tags=$tags }" "$out"
      return
    fi
  done
  if ! out="$(go build -o /dev/null ./... 2>&1)"; then
    printf 'go build -o /dev/null ./...\n%s\n' "$out"
  fi
}

# A factory turn that touched Go code has to say what happened to the tests.
omits_tests() {
  local text
  text="$(printf '%s' "$EVENT_JSON" | jq -r '
    (.last_assistant_message // .lastAssistantMessage // "") | ascii_downcase
  ')"
  case "$text" in
    *"go test"* | *"tests passed"*) return 1 ;;
    *factory* | *verify* | *tester* | *implement*) return 0 ;;
  esac
  return 1
}

main() {
  if ! factory_read_event; then
    exit 0
  fi

  # Skip the session-end Stop, whose reply is ignored, and a turn that only waits for
  # a subagent, which may be halfway through an edit: Stop fires again when it returns.
  if ! printf '%s' "$EVENT_JSON" | jq -e '
    ((.reason // "end_turn") == "end_turn")
    and ([(.backgroundTasks // [])[] | select(.type == "subagent")] | length == 0)
  ' >/dev/null; then
    exit 0
  fi

  cd "$(factory_workspace_root)" || exit 0
  if [[ ! -f go.mod ]] \
    || [[ -z "$(git status --porcelain --untracked-files=all -- '*.go' go.mod go.sum 2>/dev/null || true)" ]]; then
    exit 0
  fi
  if ! command -v go >/dev/null 2>&1 || ! command -v gofmt >/dev/null 2>&1; then
    factory_reply '{"systemMessage": "Factory stop gate skipped: go is not installed."}'
    exit 0
  fi

  local failure active id last
  failure="$(go_failure)"
  active="$(printf '%s' "$EVENT_JSON" | jq -r '.stop_hook_active // .stopHookActive // false')"

  if [[ -n "$failure" ]]; then
    id="$(printf '%s' "$EVENT_JSON" | jq -r '.session_id // .sessionId // ""') $(printf '%s' "$failure" | cksum)"
    last="$(cat "$LAST_FAILURE_FILE" 2>/dev/null || true)"
    # If the failure cannot be remembered, count it as seen, so that it blocks only once.
    if ! { mkdir -p "$LOG_DIR" && printf '%s\n' "$id" > "$LAST_FAILURE_FILE"; } 2>/dev/null; then
      last="$id"
    fi
    # The same failure after a continuation means no progress: let the turn end and tell the user.
    if [[ "$active" == "true" && "$last" == "$id" ]]; then
      factory_log_event '{"decision": "give-up"}'
      factory_reply "$(jq -nc --arg failure "${failure:0:2000}" '{
        systemMessage: ("Factory stop gate: Go code still fails.\n" + $failure)
      }')"
      exit 0
    fi
    factory_log_event '{"decision": "block"}'
    factory_reply "$(jq -nc --arg failure "${failure:0:8000}" '{
      decision: "block",
      reason: ("Changed Go code does not pass the checks in knowledge/README.md. Fix it, or say why it cannot be fixed now.\n" + $failure)
    }')"
    exit 0
  fi

  if [[ "$active" != "true" ]] && omits_tests; then
    factory_reply "$(jq -nc '{
      hookSpecificOutput: {
        hookEventName: "Stop",
        additionalContext: "Factory verify: state whether go test ran, with the command and its outcome. Do not call the work done if it was skipped."
      }
    }')"
  fi
  exit 0
}

main
