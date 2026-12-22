#!/usr/bin/env bash
# Setup · `claude --init-only`, o `-p` con --init / --maintenance.
# init: comprueba dependencias y ejecuta HARNESS_SETUP_CMD. maintenance: limpia logs y estado.
# No puede bloquear; la salida queda en .claude/logs/setup.log.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load TRIGGER='.trigger'
log_event '{trigger}'
mkdir -p "$LOG_DIR"

{
  echo "== $(date -u +%Y-%m-%dT%H:%M:%SZ) $TRIGGER"
  case "$TRIGGER" in
    init)
      for tool in git jq; do
        command -v "$tool" >/dev/null 2>&1 || echo "FALTA: $tool"
      done
      if [ -n "$HARNESS_SETUP_CMD" ]; then
        (cd "$PROJECT_DIR" && bash -c "$HARNESS_SETUP_CMD")
        echo "HARNESS_SETUP_CMD terminó con código $?"
      fi
      ;;
    maintenance)
      rotate_log
      find "$PROJECT_DIR/.claude/state" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} + 2>/dev/null
      git -C "$PROJECT_DIR" worktree prune --verbose 2>&1
      ;;
  esac
} >>"$LOG_DIR/setup.log" 2>&1
exit 0
