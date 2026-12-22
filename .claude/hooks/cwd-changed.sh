#!/usr/bin/env bash
# CwdChanged · cuando un `cd` de Claude cambia el directorio de trabajo.
# Carga el entorno de direnv del nuevo directorio y vigila sus archivos de entorno.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init
load NEW_CWD='.new_cwd'
[ -d "$NEW_CWD" ] || exit 0
load_direnv "$NEW_CWD"
jq -nc --arg d "$NEW_CWD" \
  '{hookSpecificOutput: {hookEventName: "CwdChanged", watchPaths: ["\($d)/.envrc", "\($d)/.env"]}}'
