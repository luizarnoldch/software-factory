#!/usr/bin/env bash
# Línea de estado: directorio, rama, modelo, contexto usado y coste de la sesión.
command -v jq >/dev/null 2>&1 || { echo "Claude Code (instala jq)"; exit 0; }
IFS=$'\t' read -r dir model used cost < <(jq -r '[
  .workspace.current_dir // .cwd // ".",
  .model.display_name // "?",
  (.context_window.used_percentage // 0 | round),
  (.cost.total_cost_usd // 0 | . * 100 | round / 100)
] | @tsv')
branch="$(git -C "$dir" branch --show-current 2>/dev/null)"
color=32
if [ "$used" -ge 80 ]; then color=31; elif [ "$used" -ge 60 ]; then color=33; fi
printf '\033[36m%s\033[0m' "${dir##*/}"
[ -z "$branch" ] || printf ' \033[35m%s\033[0m' "$branch"
printf ' · %s · \033[%sm%s%%\033[0m contexto · $%s\n' "$model" "$color" "$used" "$cost"
