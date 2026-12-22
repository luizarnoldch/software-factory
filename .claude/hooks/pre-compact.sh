#!/usr/bin/env bash
# PreCompact · antes de compactar. Su salida se usa como instrucciones para el resumen.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
log_event '{trigger}'
cat <<'TXT'
Conserva en el resumen:
- El objetivo actual y las restricciones que ha puesto la persona, con sus palabras.
- Las decisiones tomadas y su motivo, incluidas las alternativas descartadas.
- Los archivos modificados y qué falta en cada uno.
- Los comandos de verificación usados y su último resultado, con los errores pendientes tal cual.
Descarta el contenido de archivos ya leídos y la salida de comandos que no aporte.
TXT
