#!/usr/bin/env bash
# Inject factory conventions into every spawned subagent.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

CONTEXT='Factory conventions for this child:
- knowledge/README.md is the contract: phases, PRD states, findings format, commands. Go rules are in knowledge/practices/.
- Stay in your role. Explorer/planner/security: write no files. Reviewer: write only in knowledge/. Deployer: write only in knowledge/monitoring/.
- Never change the Estado line of a PRD or ADR. The main agent does it; only a person approves a PRD.
- Cite file paths. Smallest change that works. No unrequested docs or features.
- Report what you ran and its real result. What you could not run did not pass.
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
