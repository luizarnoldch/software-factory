#!/usr/bin/env bash
# PostModelSwitch · tras cambiar de modelo, también si el cambio es automático.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load TO='.to_model'
log_event '{from: .from_model, to: .to_model, source}'
note="$(harness_model_note "$TO")"
if [ -n "$note" ]; then emit_context "$note"; fi
exit 0
