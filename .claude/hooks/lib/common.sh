#!/usr/bin/env bash
# Funciones compartidas por los hooks. Compatible con Bash 3.2 (macOS).
# Uso:  . "${BASH_SOURCE[0]%/*}/lib/common.sh"; hook_init [código si no puede leer la entrada]

HOOKS_DIR="$(cd "${BASH_SOURCE[0]%/*}/.." && pwd)"
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$HOOKS_DIR/../.." && pwd)}"
LOG_DIR="$PROJECT_DIR/.claude/logs"
LOG_FILE="$LOG_DIR/events.jsonl"

. "$HOOKS_DIR/config.sh"
if [ -f "$HOOKS_DIR/config.local.sh" ]; then . "$HOOKS_DIR/config.local.sh"; fi

# Lee stdin y define INPUT, EVENT, SESSION_ID, HOOK_CWD y STATE_DIR.
# $1: código de salida si falta jq o el JSON no es válido (0 = seguir sin hacer nada;
#     2 en los hooks de seguridad, para que fallen cerrados).
hook_init() {
  local on_error="${1:-0}"
  umask 077
  if ! command -v jq >/dev/null 2>&1; then
    echo "Los hooks de .claude/ necesitan jq. Instálalo (https://jqlang.org) y repite la acción." >&2
    exit "$on_error"
  fi
  INPUT="$(cat)"
  if ! jq -e 'type == "object"' <<<"$INPUT" >/dev/null 2>&1; then
    echo "El hook no recibió un JSON válido por stdin." >&2
    exit "$on_error"
  fi
  load EVENT='.hook_event_name' SESSION_ID='.session_id' HOOK_CWD='.cwd'
  SESSION_ID="${SESSION_ID//[^A-Za-z0-9_-]/_}"
  STATE_DIR="$PROJECT_DIR/.claude/state/${SESSION_ID:-unknown}"
  if [ ! -d "$HOOK_CWD" ]; then HOOK_CWD="$PROJECT_DIR"; fi
}

# load VAR='.filtro' ...: asigna variables desde INPUT con una sola llamada a jq.
# @sh entrecomilla los valores, así que el eval no interpreta contenido de la entrada.
load() {
  local pair prog='""'
  for pair in "$@"; do
    prog="$prog + \"${pair%%=*}=\" + ((${pair#*=}) // \"\" | tostring | @sh) + \"\\n\""
  done
  eval "$(jq -r "$prog" <<<"$INPUT")"
}

# --- Salida ----------------------------------------------------------------
block() { printf '%s\n' "$1" >&2; exit 2; }

emit_context() {
  jq -nc --arg e "$EVENT" --arg c "$1" \
    '{hookSpecificOutput: {hookEventName: $e, additionalContext: $c}}'
}

emit_permission() { # allow|ask|deny  motivo
  jq -nc --arg e "$EVENT" --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput: {hookEventName: $e, permissionDecision: $d, permissionDecisionReason: $r}}'
}

emit_system() { jq -nc --arg m "$1" '{systemMessage: $m}'; }

# Notificación de escritorio por secuencia OSC, según el terminal, más BEL.
emit_notification() {
  local style=9
  case "${TERM:-}:${TERM_PROGRAM:-}" in
    *kitty*) style=99 ;;
    *ghostty* | *rxvt* | *foot* | *Warp*) style=777 ;;
  esac
  jq -nc --arg body "$1" --argjson style "$style" '
    ($body | gsub("[[:cntrl:];]"; " ") | .[0:200]) as $b
    | {terminalSequence: (
        (if   $style == 99  then "\u001b]99;;Claude Code: \($b)\u001b\\"
         elif $style == 777 then "\u001b]777;notify;Claude Code;\($b)\u0007"
         else                    "\u001b]9;Claude Code: \($b)\u0007" end) + "\u0007")}'
}

# --- Registro --------------------------------------------------------------
# log_event '{campo: .campo}': añade una línea a events.jsonl con los secretos tapados.
# Nunca hace fallar al hook.
log_event() {
  mkdir -p "$LOG_DIR" 2>/dev/null || return 0
  jq -c -L "$HOOKS_DIR/lib" --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "include \"secrets\";
    ({ts: \$ts, event: .hook_event_name, session: .session_id, agent: .agent_type} + (${1:-null}))
    | with_entries(select(.value != null))
    | redact
    | walk(if type == \"string\" then .[0:500] else . end)" <<<"$INPUT" >>"$LOG_FILE" 2>/dev/null || return 0
}

# --- Estado de la sesión: un archivo por contador, una línea por incremento ---
count() { # nombre
  if [ -f "$STATE_DIR/$1" ]; then wc -l <"$STATE_DIR/$1" | tr -d ' '; else echo 0; fi
}
bump() { mkdir -p "$STATE_DIR" && echo x >>"$STATE_DIR/$1"; }
mark() { mkdir -p "$STATE_DIR" && printf '%s' "$2" >"$STATE_DIR/$1"; }
marked() { if [ -f "$STATE_DIR/$1" ]; then cat "$STATE_DIR/$1"; else echo 0; fi; }

# --- Proyecto --------------------------------------------------------------
# Raíz del árbol en el que trabaja Claude: el worktree, si está en uno.
work_root() { git -C "$HOOK_CWD" rev-parse --show-toplevel 2>/dev/null || echo "$HOOK_CWD"; }

# gate marca comando: ejecuta el comando si hubo ediciones desde la última vez que pasó.
# Devuelve 1 y deja la cola de la salida en GATE_OUTPUT si falla.
# shellcheck disable=SC2034  # GATE_OUTPUT lo leen stop.sh y task-completed.sh
gate() {
  local edits out
  GATE_OUTPUT=""
  [ -n "$2" ] || return 0
  edits="$(count edits)"
  [ "$edits" -gt "$(marked "$1")" ] || return 0
  if out="$(cd "$(work_root)" && bash -c "$2" 2>&1)"; then
    mark "$1" "$edits"
    return 0
  fi
  GATE_OUTPUT="$(printf '%s\n' "$out" | tail -n 40)"
  return 1
}

# Carga .envrc con direnv, que solo aplica los archivos aprobados con `direnv allow`.
load_direnv() { # directorio
  [ -n "${CLAUDE_ENV_FILE:-}" ] && command -v direnv >/dev/null 2>&1 || return 0
  (cd "$1" && direnv export bash 2>/dev/null) >>"$CLAUDE_ENV_FILE" || return 0
}

rotate_log() {
  [ -f "$LOG_FILE" ] || return 0
  if [ "$(($(wc -c <"$LOG_FILE") / 1024))" -ge "$HARNESS_LOG_MAX_KB" ]; then
    mv -f "$LOG_FILE" "$LOG_FILE.1"
  fi
}
