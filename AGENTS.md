# Software Factory

This repository is a software factory for Go backends. The main agent **orchestrates** and spawns the project agents below.

## Lifecycle

`knowledge/README.md` is the contract, shared with the Claude Code harness: phases, PRD states, gates, findings format, commands. Read it before a factory run and follow it as written.

| Phase | Entry | PRD state it needs → leaves | Output |
|-------|-------|-----------------------------|--------|
| Plan | `/factory-plan <request>` | none → `borrador` | `knowledge/prd/`, `knowledge/adr/` |
| Build | `/factory-build <PRD>` | `aprobado`, or `construido`/`revisado` with a pending `bug` → `construido` | Go code, `migrations/`, `docs/`, `bruno/`, `e2e/` |
| Review | `/factory-review <PRD>` | `construido` → `revisado` | `knowledge/reviews/`, `knowledge/practices/` |
| Deploy | `/factory-deploy <PRD>` | `revisado` → `desplegado` | `knowledge/monitoring/`, `knowledge/practices/` |

`/factory <task or PRD>` chains them. Only the user moves a PRD from `borrador` to `aprobado`. A phase whose gate does not hold does not advance the state. When Review leaves a pending `bug`, `/factory` stops; run again with the same PRD, it continues in Build. When Build needs a decision that no ADR covers, or a change to the PRD, the PRD goes back to `borrador` and needs another approval.

`knowledge/` documents are written in Spanish. `templates/` is the base that Build copies into a new project.

## When to spawn which agent

Prefix every `spawn_subagent` description with a bracketed role tag so the pager labels the row. Grok does not take a persona argument on spawn; put role instructions in the prompt (or rely on the agent type).

| Type | Tag | Does | Does not |
|------|-----|------|----------|
| `explorer` | `[explorer]` | Map the repo, cite files, answer "where/how" | Edit files |
| `planner` | `[planner]` | Return the text of the PRD and its ADRs, or questions | Edit files: the main agent saves them |
| `implementer` | `[implementer]` | Implement the PRD with unit and integration tests; fix pending bugs | Review its own work as done |
| `tester` | `[tester]` | Write the e2e tests and the Bruno requests; run the contract's commands and the review environment | Fix the product |
| `security` | `[security]` | Return vulnerability findings | Edit files |
| `reviewer` | `[reviewer]` | Review the change and write the report in `knowledge/reviews/` | Fix the code |
| `deployer` | `[deployer]` | Deploy, verify, query Prometheus, write the report in `knowledge/monitoring/` | Fix the code |

Built-in `explore` and `plan` still exist. Prefer the project types so factory conventions apply.

## Git

- Conventional commits: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
- Never `git push --force` without `--force-with-lease`.
- Never commit `.env`, `*.pem`, keys, or credentials.
- Do not commit unless the user asked.

## Code

- Follow `knowledge/practices/` and existing patterns. Smallest change that works.
- DDD layout: `internal/<context>/{domain,application,infrastructure/{http,postgres}}`, with dependencies pointing to `domain`.
- Never edit generated code (`infrastructure/postgres/db/`, `docs/`): change its source and run `make generate`.
- Do not create documentation files unless asked. The documents of each phase in `knowledge/` are part of the work.
- Do not add features that were not requested.

## Verify before done

Run `make check`, `make generate-check` and `make test-integration`, as `knowledge/README.md` says. They need a `go.mod` and some package; without them, say there was nothing to run.

A factory run is not complete if tests were skipped or failed.
