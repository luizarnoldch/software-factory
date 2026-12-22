#!/usr/bin/env bash
# Notification · cuando Claude Code avisa de algo. Lo reenvía como notificación de escritorio.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load TYPE='.notification_type' MESSAGE='.message'
log_event '{type: .notification_type}'
case "$TYPE" in
  auth_success | elicitation_complete | elicitation_response) exit 0 ;; # ya lo has visto
esac
emit_notification "${MESSAGE:-Necesita tu atención}"
