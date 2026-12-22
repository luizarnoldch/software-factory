#!/usr/bin/env bash
# Stop · cuando Claude termina de responder.
# Si editó archivos, HARNESS_CHECK_CMD tiene que pasar. Insiste una vez; si vuelve a
# fallar, deja terminar y avisa a la persona, para no entrar en bucle.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load ACTIVE='.stop_hook_active' BACKGROUND='.background_tasks | length'
log_event "{edits: $(count edits), background: (.background_tasks | length)}"
[ "$BACKGROUND" -eq 0 ] || exit 0 # aún hay trabajo en curso
gate checked "$HARNESS_CHECK_CMD" && exit 0
if [ "$ACTIVE" = "true" ]; then
  emit_system "Claude terminó con las comprobaciones en rojo: $HARNESS_CHECK_CMD"
  exit 0
fi
block "Las comprobaciones fallan ($HARNESS_CHECK_CMD). Corrígelas antes de terminar, o explica por qué no se puede:
$GATE_OUTPUT"
