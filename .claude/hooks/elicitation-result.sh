#!/usr/bin/env bash
# ElicitationResult · tu respuesta, antes de llegar al servidor MCP.
# La rechaza si contiene una credencial: MCP no permite pedirlas por formulario.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 2
log_event '{server: .mcp_server_name, action}'
jq -c -L "$HOOKS_DIR/lib" 'include "secrets";
  if .action == "accept" and (.content | has_secret)
  then {hookSpecificOutput: {hookEventName: "ElicitationResult", action: "decline"}}
  else empty end' <<<"$INPUT"
