#!/usr/bin/env bash
# UserPromptExpansion · cuando escribes /comando, antes de expandirlo.
# Registra el uso y bloquea los nombres de HARNESS_DISABLED_COMMANDS.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load NAME='.command_name'
log_event '{command: .command_name, source: .command_source}'
for disabled in $HARNESS_DISABLED_COMMANDS; do
  if [ "$NAME" = "$disabled" ]; then block "/$NAME está desactivado en este proyecto (HARNESS_DISABLED_COMMANDS)."; fi
done
exit 0
