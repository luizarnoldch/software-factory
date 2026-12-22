#!/usr/bin/env bash
# No es un evento: lo usan code-reviewer y security-auditor desde su frontmatter
# (PreToolUse sobre Bash). Solo permite consultar git y leer archivos.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 2
load COMMAND='.tool_input.command'
reject() { emit_permission deny "Agente de solo lectura: $1. Usa git diff/log/show/status/blame, o Read, Grep y Glob."; exit 0; }

case "$COMMAND" in
  *'>'* | *';'* | *'&'* | *'`'* | *'$('* | *'<('* | *$'\n'*) reject "sin redirecciones, sustituciones ni comandos encadenados" ;;
  *--output* | *--ext-diff* | *--textconv* | *--open-files-in-pager* | *' -O'*) reject "esa opción de git escribe o ejecuta programas" ;;
esac
while IFS= read -r segment; do
  read -r program sub _ <<<"$segment"
  case "$program" in
    git) case "$sub" in
      diff | log | show | status | blame | ls-files | grep | rev-parse | merge-base | shortlog) ;;
      *) reject "'git $sub' no está en la lista" ;;
    esac ;;
    cat | head | tail | wc | grep | ls | cut | uniq | tr) ;;
    *) reject "'$program' no está en la lista" ;;
  esac
done <<<"${COMMAND//|/$'\n'}"
exit 0
