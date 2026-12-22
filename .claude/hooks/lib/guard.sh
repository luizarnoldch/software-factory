#!/usr/bin/env bash
# Reglas de seguridad para comandos y rutas. Requiere common.sh.
# Es una red contra errores, no una frontera de seguridad: analiza texto y se puede
# rodear. Para límites reales, usa permissions.deny y el sandbox.
#
# shellcheck disable=SC2034
# Ambas funciones dejan el resultado en GUARD (vacío, "ask" o "deny") y GUARD_REASON.

_B='(^|[^[:alnum:]_./-])' # inicio de palabra
_E='([[:space:];&|)]|$)'  # fin de palabra
_GIT="${_B}git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--[a-z-]+(=[^[:space:]]+)?))*[[:space:]]+"
_ARGS='([^;&|]*[[:space:]])?'

_verdict() { GUARD="$1"; GUARD_REASON="$2"; }

# Quita comillas de los argumentos sin espacios ("/" -> /) y sustituye por Q los
# textos con espacios, para que un mensaje de commit no active las reglas.
_normalize() {
  printf '%s' "$1" | tr '\n' ';' |
    sed -E "s/\"([^\"[:space:]]*)\"/\\1/g; s/'([^'[:space:]]*)'/\\1/g; s/\"[^\"]*\"/Q/g; s/'[^']*'/Q/g"
}

_has() { [[ "$TEXT" =~ $1 ]]; }

# `docker compose down` con -v o --volumes. Se libra el proyecto desechable de la fase Review
# (knowledge/README.md), pero solo si es el que manda: el último -p antes de `down`.
_compose_drops_volumes() {
  local TEXT
  TEXT="$(printf '%s' "$1" | sed -E "s/\\\\;/ /g
    s/compose[[:space:]]+${_ARGS}(-p|--project-name)([[:space:]]+|=)factory-review[[:space:]]+down/Q/g")"
  _has "${_B}docker(-|[[:space:]]+${_ARGS})compose[[:space:]]+${_ARGS}down[[:space:]]+${_ARGS}(--volumes(=[^[:space:]]*)?|-[[:alnum:]]*v[[:alnum:]]*)${_E}"
}

guard_command() {
  local raw="$1" TEXT branch protected
  GUARD="" GUARD_REASON=""
  TEXT="$(_normalize "$raw")"
  # Con un intérprete anidado o un trap, lo que va entre comillas también se ejecuta.
  if _has "${_B}(bash|sh|zsh|dash|eval|trap|xargs|ssh)[[:space:]]"; then
    TEXT="$TEXT;$(printf '%s' "$raw" | tr '\n"'"'" ';  ')"
  fi

  # --- Nunca ---
  local target='(/|/\*|~/?|~/\*|\$\{?HOME\}?/?|\$\{?HOME\}?/\*|\.{1,2}/?|\./\*|\*|\.git/?)'
  if _has "${_B}(/bin/|/usr/bin/)?rm[[:space:]]+${_ARGS}(-[[:alnum:]]*[rR][[:alnum:]]*|--recursive)[[:space:]]+${_ARGS}${target}${_E}"; then
    _verdict deny "Borrado recursivo sobre la raíz, el home, el directorio actual o .git. Indica rutas concretas dentro del proyecto."
    return
  fi
  if _has "${_B}(mkfs(\.[a-z0-9]+)?|wipefs)[[:space:]]" ||
    _has "${_B}dd[[:space:]]+${_ARGS}of=/dev/(sd|nvme|vd|hd|disk|mmcblk)" ||
    _has ">[[:space:]]*/dev/(sd|nvme|vd|hd|disk|mmcblk)"; then
    _verdict deny "Escritura directa sobre un dispositivo de bloques."
    return
  fi
  if _has "${_B}chmod[[:space:]]+${_ARGS}(-[[:alnum:]]*R[[:alnum:]]*|--recursive)[[:space:]]+${_ARGS}0?777${_E}"; then
    _verdict deny "chmod 777 recursivo. Asigna solo los permisos necesarios."
    return
  fi
  if _has "${_GIT}push[[:space:]]+${_ARGS}(--force|-[[:alpha:]]*f[[:alpha:]]*|\+[^[:space:]]+)${_E}"; then
    _verdict deny "Push forzado: puede borrar trabajo ajeno. Si hace falta reescribir la rama, usa --force-with-lease."
    return
  fi
  if _has "${_GIT}(commit|push|merge)[[:space:]]+${_ARGS}--no-verify${_E}" ||
    _has "${_GIT}commit[[:space:]]+${_ARGS}-[[:alpha:]]*n[[:alpha:]]*${_E}"; then
    _verdict deny "Saltarse los hooks de git no está permitido. Corrige lo que falla."
    return
  fi

  # --- Con confirmación ---
  if _has "${_GIT}push([[:space:]]|$|;)"; then
    if _has "--force-with-lease"; then
      _verdict ask "Push que reescribe el historial remoto (--force-with-lease)."
      return
    fi
    branch="$(git -C "$HOOK_CWD" branch --show-current 2>/dev/null || true)"
    for protected in $HARNESS_PROTECTED_BRANCHES; do
      if _has "${_GIT}push[[:space:]]+${_ARGS}([^[:space:]]*:)?(refs/heads/)?${protected}${_E}"; then
        _verdict ask "Push directo a la rama protegida '$protected'."
        return
      fi
      # Sin refspec explícito, o con HEAD, git sube la rama actual.
      if [ "$branch" = "$protected" ] && {
        _has "${_GIT}push[[:space:]]+${_ARGS}HEAD${_E}" ||
          ! _has "${_GIT}push[[:space:]]+(-[^[:space:]]+[[:space:]]+)*[^-;&|[:space:]][^;&|[:space:]]*[[:space:]]+[^-;&|[:space:]]"
      }; then
        _verdict ask "Push desde la rama protegida '$protected'."
        return
      fi
    done
  fi
  if _has "${_GIT}(reset[[:space:]]+${_ARGS}--hard|clean[[:space:]]+${_ARGS}(-[[:alpha:]]*f|--force)|branch[[:space:]]+${_ARGS}(-D|--delete[[:space:]]+--force)|stash[[:space:]]+(drop|clear)|checkout[[:space:]]+${_ARGS}(--[[:space:]]|\.${_E})|restore[[:space:]]|filter-branch|filter-repo|reflog[[:space:]]+expire|update-ref[[:space:]]+${_ARGS}-d)"; then
    if ! _has "${_GIT}restore[[:space:]]+${_ARGS}--staged${_E}" || _has "${_GIT}restore[[:space:]]+${_ARGS}--worktree${_E}"; then
      _verdict ask "Descarta cambios o historial de git que podrían no estar guardados en otro sitio."
      return
    fi
  fi
  if _has "${_B}(curl|wget)[[:space:]][^;]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|da|fi)?sh${_E}"; then
    _verdict ask "Descarga y ejecuta un script remoto sin revisarlo."
    return
  fi
  if _has "${_B}((npm|pnpm|yarn|bun|cargo|poetry|uv)[[:space:]]+publish|twine[[:space:]]+upload|gem[[:space:]]+push)${_E}"; then
    _verdict ask "Publica un paquete. Una versión publicada no se puede retirar del todo."
    return
  fi
  if _has "${_B}(terraform|tofu)[[:space:]]+${_ARGS}(destroy|apply)${_E}" ||
    _has "${_B}kubectl[[:space:]]+${_ARGS}delete${_E}" ||
    _has "${_B}docker[[:space:]]+(system|volume)[[:space:]]+(prune|rm)${_E}"; then
    _verdict ask "Modifica o destruye infraestructura."
    return
  fi
  if _compose_drops_volumes "$TEXT"; then
    _verdict ask "Borra los volúmenes de Docker Compose, y con ellos la base de datos desplegada."
    return
  fi
  if _has "${_B}(psql|mysql|mariadb|sqlite3|mongosh|sqlcmd|bq)[[:space:]]"; then
    if printf '%s' "$raw" | grep -qiE 'drop[[:space:]]+(table|database|schema)|truncate[[:space:]]|delete[[:space:]]+from|dropDatabase'; then
      _verdict ask "Borra datos de una base de datos."
      return
    fi
  fi
  # Los lectores habituales (cat, head, sed...) los cubren las reglas Read de permissions.deny.
  if _has "${_B}(grep|rg|awk|less|more|bat|xxd|od|base64|strings|scp|curl)[[:space:]]+[^;&|]*(^|[[:space:]/=@])\.env(\.(local|production|development|staging|test))?${_E}"; then
    _verdict ask "Lee un archivo .env, que puede contener credenciales."
    return
  fi
}

_matches_any() { # ruta "glob glob ..."
  local path="$1" base="${1##*/}" glob result=1
  set -f
  for glob in $2; do
    # shellcheck disable=SC2254  # el glob debe interpretarse como patrón
    case "$base" in $glob) result=0; break ;; esac
    # shellcheck disable=SC2254
    case "$path" in $glob) result=0; break ;; esac
  done
  set +f
  return "$result"
}

guard_path() {
  GUARD="" GUARD_REASON=""
  [ -n "$1" ] || return 0
  if _matches_any "$1" "$HARNESS_LOCKFILES"; then
    _verdict deny "'${1##*/}' lo genera el gestor de paquetes. Ejecuta su comando de instalación en vez de editarlo."
  elif _matches_any "$1" "$HARNESS_GENERATED_FILES"; then
    _verdict deny "'${1##*/}' es código generado. Cambia la consulta, la migración o la anotación de la que sale y ejecuta make generate."
  elif _matches_any "$1" "$HARNESS_PROTECTED_FILES" && ! _matches_any "$1" "$HARNESS_PROTECTED_EXCEPTIONS"; then
    _verdict deny "'${1##*/}' está protegido (HARNESS_PROTECTED_FILES en .claude/hooks/config.sh). Pide a la persona que lo edite."
  fi
}
