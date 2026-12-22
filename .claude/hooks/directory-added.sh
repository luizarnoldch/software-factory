#!/usr/bin/env bash
# DirectoryAdded · al añadir un directorio con /add-dir. Claude lee el systemMessage.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load DIR='.directory'
log_event '{directory, source}'
message="Directorio añadido: $DIR."
branch="$(git -C "$DIR" branch --show-current 2>/dev/null || true)"
if [ -n "$branch" ]; then message="$message Rama: $branch."; fi
for file in AGENTS.md CLAUDE.md README.md; do
  if [ -f "$DIR/$file" ]; then
    message="$message Lee $DIR/$file antes de modificar nada ahí."
    break
  fi
done
emit_system "$message"
