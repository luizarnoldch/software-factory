#!/usr/bin/env bash
# Deny destructive shell commands before they run.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

deny() {
  local reason="$1"
  factory_reply "$(jq -nc --arg reason "$reason" '{decision: "deny", reason: $reason}')"
  exit 0
}

matches() {
  local pattern="$1"
  local text="$2"
  printf '%s' "$text" | grep -Eiq -- "$pattern"
}

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local command extra
  command="$(factory_tool_command)"
  extra="$(jq -nc --arg command "${command:0:500}" '{command: $command}')"

  if [[ -n "$command" ]]; then
    # rm -rf targeting filesystem root (not a project subdir)
    if matches '\brm\b' "$command" \
      && matches '(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|-r[[:space:]]+-f|-f[[:space:]]+-r)' "$command" \
      && matches '([[:space:]]|^)(/|/\*|/"/"|'"'"'/'"'"')([[:space:]]|$)' "$command"; then
      extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "rm-root"}')"
      factory_log_event "$extra"
      deny "Factory hook blocked rm -rf targeting the filesystem root."
    fi

    if matches '\bgit[[:space:]]+push\b' "$command" \
      && matches '(--force([[:space:]=]|$)|[[:space:]]-f([[:space:]]|$))' "$command" \
      && ! matches '--force-with-lease' "$command"; then
      extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "force-push"}')"
      factory_log_event "$extra"
      deny "Factory hook blocked git push --force without --force-with-lease."
    fi

    if matches '\b(curl|wget)\b[^|&;]*\|[[:space:]]*(sudo[[:space:]]+)?(bash|sh|zsh)\b' "$command"; then
      extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "pipe-shell"}')"
      factory_log_event "$extra"
      deny "Factory hook blocked piping curl/wget into a shell."
    fi

    if matches '(^|[[:space:]])(tee|cp|mv|install)\b.*(\.env(\.[A-Za-z0-9]+)?|\.pem|id_rsa|id_ed25519)\b|(>>|>)[[:space:]]*["'\'']?(\.env(\.[A-Za-z0-9]+)?|.*\.pem)\b' "$command"; then
      extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "secret-write"}')"
      factory_log_event "$extra"
      deny "Factory hook blocked a write that looks like a secret file (.env, keys, pem)."
    fi
  fi

  extra="$(printf '%s' "$extra" | jq -c '. + {decision: "allow"}')"
  factory_log_event "$extra"
  exit 0
}

main
