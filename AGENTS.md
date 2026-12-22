# Software Factory

This repository is a Grok software factory. The main agent **orchestrates**. It does not reimplement bundled `/implement` or `/execute-plan`. For a long implement-review loop, invoke those skills. For a factory run, spawn the project agents below.

## When to spawn which agent

Prefix every `spawn_subagent` description with a bracketed role tag so the pager labels the row. Grok does not take a persona argument on spawn; put role instructions in the prompt (or rely on the agent type).

| Type | Tag | Does | Does not |
|------|-----|------|----------|
| `explorer` | `[explorer]` | Map the repo, cite files, answer "where/how" | Edit files |
| `planner` | `[planner]` | Produce a step-by-step plan and critical files | Edit files |
| `implementer` | `[implementer]` | Smallest change that solves the task; write a summary | Review its own work as done |
| `reviewer` | `[reviewer]` | Structured review notes (`bug` / `suggestion` / `nit`) | Fix the code |
| `tester` | `[tester]` | Add and run tests with the repo's runner | Ship without a passing run |
| `security` | `[security]` | Vulnerability findings only | Fix the code |

Built-in `explore` and `plan` still exist. Prefer the project types so factory conventions apply.

## Git

- Conventional commits: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
- Never `git push --force` without `--force-with-lease`.
- Never commit `.env`, `*.pem`, keys, or credentials.
- Do not commit unless the user asked.

## Code

- Follow existing patterns. Smallest change that works.
- Do not create documentation files unless asked.
- Do not add features that were not requested.

## Verify before done

Detect the repo's test/lint runner and run it:

1. `package.json` scripts → `npm test` / `pnpm test` / `yarn test`
2. `Cargo.toml` → `cargo test`
3. `pyproject.toml` / `pytest.ini` → `pytest`
4. `go.mod` → `go test ./...`
5. Otherwise say what you could not run.

A factory run is not complete if tests were skipped or failed.
