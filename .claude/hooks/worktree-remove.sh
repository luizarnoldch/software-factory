#!/usr/bin/env bash
# WorktreeRemove · elimina los worktrees creados por worktree-create.sh.
# Se niega si hay cambios sin confirmar, y conserva la rama si tiene commits sin fusionar.
. "${BASH_SOURCE[0]%/*}/lib/common.sh"
hook_init 1
fail() { echo "worktree-remove: $1" >&2; exit 1; }

load DIR='.worktree_path'
[ -d "$DIR" ] || exit 0
root="$(git -C "$DIR" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')"
[ -n "$root" ] || fail "$DIR no pertenece a un repositorio git; bórralo a mano"
case "$DIR" in
  "$root/.claude/worktrees/"*) ;;
  *) fail "$DIR está fuera de .claude/worktrees; bórralo a mano" ;;
esac
branch="$(git -C "$DIR" branch --show-current)"
cd "$root" || exit 1

if [ -n "$(git -C "$DIR" status --porcelain 2>/dev/null)" ]; then
  fail "hay cambios sin confirmar en $DIR. Para descartarlos: git worktree remove --force '$DIR'"
fi
git worktree remove "$DIR" >&2 || fail "git worktree remove falló"
case "$branch" in
  worktree-*) git branch -d "$branch" >&2 2>&1 || echo "worktree-remove: conservo la rama $branch, con commits sin fusionar" >&2 ;;
esac
log_event '{path: .worktree_path}'
exit 0
