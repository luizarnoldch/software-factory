#!/usr/bin/env bash
# Inject factory conventions into every spawned subagent.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

CONTEXT='Factory conventions for this child:
- Stay in your role. Explorer/planner/security: do not edit source. Reviewer/security: do not patch.
- Cite file paths. Smallest change that works. No unrequested docs or features.
- If given summary_file or review_file paths, read/write those exact paths.
- Review issues use severity bug|suggestion|nit and Status: open|fixed|wontfix.
- Do not git push --force without --force-with-lease. Do not commit secrets.'

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local subagent extra
  subagent="$(printf '%s' "$EVENT_JSON" | jq -r '
    .subagentType // .subagent_type // .agent_type // empty
  ')"
  extra="$(jq -nc --arg subagent "$subagent" '{subagent: $subagent}')"
  factory_log_event "$extra"
  factory_reply "$(jq -nc --arg context "$CONTEXT" '{
    hookSpecificOutput: {
      hookEventName: "SubagentStart",
      additionalContext: $context
    }
  }')"
  exit 0
}

main
