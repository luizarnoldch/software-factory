#!/usr/bin/env bash
# PostCompact · tras compactar. Registra el tamaño del resumen; el contenido no se guarda.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{trigger, summary_length: (.compact_summary | length)}'
exit 0
