#!/usr/bin/env bash
# TaskCreated · al crear una tarea. Rechaza títulos demasiado cortos para saber cuándo está hecha.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load SUBJECT='.task_subject'
log_event '{task: .task_id, subject: .task_subject}'
if [ "${#SUBJECT}" -lt "$HARNESS_TASK_MIN_SUBJECT" ]; then
  block "Título de tarea demasiado vago: '$SUBJECT'. Describe un resultado comprobable."
fi
exit 0
