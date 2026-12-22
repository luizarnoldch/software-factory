#!/usr/bin/env bash
# FileChanged · cuando cambia en disco un archivo vigilado (ver `matcher` en settings.json).
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load FILE='.file_path' CHANGE='.event'
log_event '{file: .file_path, change: .event}'
name="${FILE##*/}"
case "$name" in
  .envrc)
    load_direnv "${FILE%/*}"
    emit_system "$name cambió. Si direnv lo pide, apruébalo con 'direnv allow'."
    ;;
  .env) emit_system "$name cambió. Reinicia los procesos que lo lean." ;;
  *) if [ "$CHANGE" != "unlink" ]; then emit_system "$name cambió. Reinstala las dependencias si hace falta."; fi ;;
esac
exit 0
