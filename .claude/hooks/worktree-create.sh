#!/usr/bin/env bash
# WorktreeCreate · SUSTITUYE la creación de worktrees de Claude Code. La última línea de
# stdout es la ruta; cualquier código distinto de 0 cancela la creación.
# Reproduce el comportamiento por defecto: .claude/worktrees/<nombre>, rama worktree-<nombre>
# desde la rama por defecto del remoto, y copia de .worktreeinclude.
# Diferencias: si la rama ya existe la reutiliza (no la sobrescribe) y, si el worktree ya
# existe, lo abre tal cual.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 1
fail() { echo "worktree-create: $1" >&2; exit 1; }

load NAME='.name'
case "$NAME" in
  "" | -* | /* | *..* | *[!A-Za-z0-9._/+-]*) fail "nombre no válido: '$NAME'" ;;
esac
slug="${NAME//\//+}"
branch="worktree-$slug"

root="$(git -C "$HOOK_CWD" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')"
[ -n "$root" ] || fail "esto no es un repositorio git"
git -C "$root" rev-parse --verify -q HEAD >/dev/null || fail "el repositorio no tiene commits todavía"
dir="$root/.claude/worktrees/$slug"
for path in "$root/.claude" "$root/.claude/worktrees" "$dir"; do
  [ ! -L "$path" ] || fail "$path es un enlace simbólico"
done

if [ -e "$dir" ]; then
  [ "$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" = "$dir" ] || fail "$dir existe y no es un worktree"
  echo "$dir"
  exit 0
fi

base="HEAD"
if [ "$HARNESS_WORKTREE_BASE" = "fresh" ] && git -C "$root" remote get-url origin >/dev/null 2>&1; then
  # Red acotada y sin pedir credenciales. Si falla, se usa lo que haya en local.
  export GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="ssh -oBatchMode=yes -oConnectTimeout=5"
  git_net() { git -C "$root" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=5 "$@" >/dev/null 2>&1; }
  default="$(git -C "$root" symbolic-ref -q --short refs/remotes/origin/HEAD)"
  if [ -z "$default" ]; then
    git_net fetch origin && git_net remote set-head origin --auto
    default="$(git -C "$root" symbolic-ref -q --short refs/remotes/origin/HEAD)"
  fi
  if [ -n "$default" ]; then
    fetch_head="$(git -C "$root" rev-parse --git-common-dir)/FETCH_HEAD"
    case "$fetch_head" in /*) ;; *) fetch_head="$root/$fetch_head" ;; esac
    if [ -z "$(find "$fetch_head" -mmin -1440 2>/dev/null)" ]; then
      git_net fetch origin "${default#origin/}" || echo "worktree-create: sin conexión; uso $default en caché" >&2
    fi
    if git -C "$root" rev-parse --verify -q "$default" >/dev/null; then base="$default"; fi
  fi
fi

mkdir -p "$root/.claude/worktrees"
if git -C "$root" show-ref --verify -q "refs/heads/$branch"; then
  git -C "$root" worktree add "$dir" "$branch" >&2 || fail "git worktree add falló"
else
  git -C "$root" worktree add --no-track -b "$branch" "$dir" "$base" >&2 || fail "git worktree add falló"
fi

# .worktreeinclude: copia lo que coincide con un patrón y además está ignorado por git.
if [ -f "$root/.worktreeinclude" ]; then
  git -C "$root" ls-files -z --others --ignored --exclude-from="$root/.worktreeinclude" |
    git -C "$root" check-ignore -z --stdin |
    while IFS= read -r -d '' file; do
      case "$file" in .claude/worktrees/*) continue ;; esac
      mkdir -p "$dir/$(dirname "$file")" && cp -pP "$root/$file" "$dir/$file" >&2
    done
fi

log_event "{name, base: \"$base\"}"
echo "$dir"
