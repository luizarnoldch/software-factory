#!/usr/bin/env bash
# Elicitation · cuando un servidor MCP te pide datos.
# Rechaza URLs sin cifrar (salvo localhost); lo demás lo decides en el diálogo.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 2
load MODE='.mode' URL='.url'
log_event '{server: .mcp_server_name, mode, message}'
[ "$MODE" = "url" ] || exit 0
case "$URL" in
  https://* | http://localhost[:/]* | http://127.0.0.1[:/]*) exit 0 ;;
esac
emit_notification "Petición MCP rechazada: URL no segura" |
  jq -c '. + {hookSpecificOutput: {hookEventName: "Elicitation", action: "decline"}}'
