#!/usr/bin/env bash
# InstructionsLoaded · al cargar CLAUDE.md, AGENTS.md o una regla. Solo observa.
# Sirve para comprobar qué reglas con `paths` se activan de verdad.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{file: .file_path, load_reason, trigger: .trigger_file_path}'
exit 0
