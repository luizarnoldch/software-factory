---
name: factory-ship
description: >
  Create a conventional-commit from the current diff and open a PR with gh
  when available. Use when the user wants /ship, "commit this", or "open a PR".
when-to-use: /ship, commit this, open a PR, push this branch
argument-hint: "[optional commit message]"
---

# Factory ship

Only run this skill when the user asked to commit, ship, or open a PR.

1. `git status` and `git diff` (staged and unstaged). If nothing to commit, stop.
2. Do not stage `.env`, `*.pem`, credentials, or files the user did not intend.
3. Draft a conventional commit (`feat`/`fix`/`chore`/`docs`/`test`/`refactor`). If `$ARGUMENTS` is a message, use it as the subject after the type, or as the whole message if it already has a type.
4. Commit. Do not `--amend` unless the user asked and the commit is yours and unpushed.
5. Never `git push --force` without `--force-with-lease`.
6. If `gh` exists and the user asked for a PR (or `/ship` with no "commit only"), push the current branch and `gh pr create` with a short summary. If `gh` is missing, print the push command and a compare URL if origin is GitHub.

Do not merge the PR.
