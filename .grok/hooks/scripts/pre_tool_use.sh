#!/usr/bin/env bash
# Deny destructive shell commands and hand edits of secrets, go.sum or generated code before they run.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

deny() {
  local reason="$1"
  factory_reply "$(jq -nc --arg reason "$reason" '{decision: "deny", reason: $reason}')"
  exit 0
}

# Only a person answers an ask, in every permission mode.
ask() {
  local reason="$1"
  factory_reply "$(jq -nc --arg reason "$reason" '{decision: "ask", reason: $reason}')"
  exit 0
}

matches() {
  local pattern="$1"
  local text="$2"
  printf '%s' "$text" | grep -Eiq -- "$pattern"
}

# True when the command runs `docker compose … down` with -v/--volumes on a project
# other than the throwaway review one. Checked per segment, so the allowed teardown
# cannot hide a second one. Quotes are dropped to see inside `bash -c "…"`.
wipes_deployed_data() {
  local continuation=$'\\\n' text segment word docker compose down project wants_project
  local -a words
  text=${1//"$continuation"/ }
  text="$(printf '%s' "$text" | tr -d "\"'" \
    | sed -e 's/>&/>/g' -e 's/&>/>/g' -e 's/>/ >/g' | tr ';&|()`' '[\n*]')"
  while IFS= read -r segment; do
    docker=0 compose=0 down=0 project="" wants_project=0
    read -ra words <<<"$segment"
    for word in ${words[@]+"${words[@]}"}; do
      if [[ "$wants_project" -eq 1 ]]; then
        project="$word" wants_project=0
        continue
      fi
      case "$word" in
        '#'*) break ;;
        docker | */docker) docker=1 compose=0 down=0 project="" ;;
        docker-compose | */docker-compose) compose=1 down=0 project="" ;;
        compose) [[ "$docker" -eq 0 ]] || compose=1 ;;
        down) down="$compose" ;;
        -p | --project-name) [[ "$compose" -eq 0 || "$down" -eq 1 ]] || wants_project=1 ;;
        --project-name=*) project="${word#*=}" ;;
        -p*) project="${word#-p}" project="${project#=}" ;;
        --volumes* | -v* | -[!-]*v*)
          if [[ "$down" -eq 1 && "$project" != "factory-review" ]]; then
            return 0
          fi
          ;;
      esac
    done
  done <<<"$text"
  return 1
}

main() {
  if ! factory_read_event; then
    exit 0
  fi

  local command path extra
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

    if wipes_deployed_data "$command"; then
      extra="$(printf '%s' "$extra" | jq -c '. + {decision: "ask", why: "compose-volumes"}')"
      factory_log_event "$extra"
      ask "This deletes the volumes of a deployed Compose project, database included. Only -p factory-review is disposable."
    fi
  else
    path="$(factory_tool_path)"
    extra="$(jq -nc --arg path "$path" '{path: $path}')"
    case "${path##*/}" in
      .env.example | .env.sample | .env.template) ;;
      .env | .env.* | *.pem | *.key | *.p12 | *.pfx | id_rsa | id_rsa.* | id_ed25519 | id_ed25519.*)
        extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "secret-edit"}')"
        factory_log_event "$extra"
        deny "Factory hook blocked an edit to a secret file. A person writes .env and keys."
        ;;
      go.sum | go.work.sum)
        extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "go-sum-edit"}')"
        factory_log_event "$extra"
        deny "Factory hook blocked a hand edit of ${path##*/}. Change go.mod and run go mod tidy."
        ;;
    esac
    case "$path" in
      */infrastructure/postgres/db/*.go | */docs/docs.go | */docs/swagger.json)
        extra="$(printf '%s' "$extra" | jq -c '. + {decision: "deny", why: "generated-edit"}')"
        factory_log_event "$extra"
        deny "Factory hook blocked a hand edit of generated code. Change the query, the migration or the annotation it comes from and run make generate."
        ;;
    esac
  fi

  extra="$(printf '%s' "$extra" | jq -c '. + {decision: "allow"}')"
  factory_log_event "$extra"
  exit 0
}

main
