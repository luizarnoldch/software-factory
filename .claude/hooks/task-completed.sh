#!/usr/bin/env bash
# TaskCompleted · al cerrar una tarea. Si hubo ediciones, HARNESS_TEST_CMD tiene que pasar.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load SUBJECT='.task_subject'
log_event '{task: .task_id, subject: .task_subject}'
gate tested "$HARNESS_TEST_CMD" && exit 0
block "No se puede cerrar '$SUBJECT': las pruebas fallan ($HARNESS_TEST_CMD).
$GATE_OUTPUT"
