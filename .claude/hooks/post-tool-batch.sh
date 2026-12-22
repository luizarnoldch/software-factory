#!/usr/bin/env bash
# PostToolBatch · tras cada tanda de herramientas en paralelo, antes de volver al modelo.
# Cada HARNESS_EDIT_CHECKPOINT ediciones recuerda verificar antes de seguir acumulando.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
[ "$HARNESS_EDIT_CHECKPOINT" -gt 0 ] || exit 0
edits="$(count edits)"
[ "$((edits - $(marked checkpoint)))" -ge "$HARNESS_EDIT_CHECKPOINT" ] || exit 0
mark checkpoint "$edits"
emit_context "Llevas $edits ediciones en esta sesión. Antes de seguir, revisa el diff y ejecuta las pruebas de lo que has tocado."
