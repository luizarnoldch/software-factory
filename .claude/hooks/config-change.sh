#!/usr/bin/env bash
# ConfigChange · cuando cambia un archivo de configuración con la sesión abierta.
# Bloquea la recarga si el JSON está roto; el motivo solo se ve en la notificación y el log.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load SOURCE='.source' FILE='.file_path'
case "$SOURCE:$FILE" in
  policy_settings:*) log_event '{source, file: .file_path}'; exit 0 ;;
  *.json)
    if [ -f "$FILE" ] && ! jq empty "$FILE" >/dev/null 2>&1; then
      log_event '{source, file: .file_path, blocked: "JSON no válido"}'
      emit_notification "Recarga bloqueada: ${FILE##*/} no es JSON válido" |
        jq -c '. + {decision: "block", reason: "JSON no válido"}'
      exit 0
    fi
    ;;
esac
log_event '{source, file: .file_path}'
exit 0
