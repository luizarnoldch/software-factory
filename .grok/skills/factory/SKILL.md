---
name: factory
description: >
  Run the software factory for a Go backend through its four phases: plan,
  build, review, deploy. Takes a task, or an existing PRD and continues from
  its state. Use when the user wants /factory, "run the factory", "factory
  this", or an end-to-end feature/fix through project agents.
when-to-use: /factory, run the factory, factory this, build this end to end, continue PRD 0003
argument-hint: "<task | PRD number or path>"
---

# Factory

`knowledge/README.md` is the contract: phases, PRD states, gates, findings format, commands. Read it first and follow it. These skills only say who does each step in Grok.

You orchestrate. You do not design, implement, review, test, or deploy yourself.

If `$ARGUMENTS` is empty, ask for the task or the PRD and stop.

## Which phase is next

`$ARGUMENTS` names a PRD when it is a number or a path that matches a file in `knowledge/prd/`. A number that matches none is an error, not a task. Anything else is a task: start at Plan.

| PRD | Next | Follow |
|-----|------|--------|
| None yet | Plan | `.grok/skills/factory-plan/SKILL.md` |
| `borrador` | Ask for approval; plan again first if Build sent it back | "Approval" and "Sent back by Build" in the same file |
| `aprobado`; or `construido` or `revisado` with pending `bug` findings of this PRD | Build | `.grok/skills/factory-build/SKILL.md` |
| `construido` | Review | `.grok/skills/factory-review/SKILL.md` |
| `revisado` | Deploy | `.grok/skills/factory-deploy/SKILL.md` |
| `desplegado` | Nothing: say so and stop | |

The reports of a PRD are the files in `knowledge/reviews/` and `knowledge/monitoring/` whose name ends in `prd-NNNN.md`.

Read the skill of the phase, follow it, and when its gate holds go on to the next one without asking.

## When to stop

- The PRD needs approval. Only the user gives it.
- Review leaves a pending `bug`: show it. The next `/factory NNNN` continues in Build.
- Any other gate does not hold: say which one, with the evidence, and what the next `/factory NNNN` will do.
- Build needs a decision that no ADR covers, or a change to the PRD: it goes back to `borrador`, to Plan, and to the user for another approval.

## State

Only you change the state in a PRD, after checking the evidence of the gate yourself. A child saying "done" is not evidence; the command and its output are. The state never moves on a check that did not run.

## Spawning

- Use the project agent types and prefix every `spawn_subagent` description with its tag: `[explorer]`, `[planner]`, `[implementer]`, `[tester]`, `[security]`, `[reviewer]`, `[deployer]`.
- Each child starts cold. Its prompt carries the PRD path, what it has to do, and what earlier children returned.
- Send corrections to the same child with `resume_from`.
- Never end a turn claiming a subagent launched unless `spawn_subagent` is in that same response.

## Final report

- PRD, its state, and the phases that ran
- What changed, and the verdict of each report with its path
- Commands and results
- Pending findings, and anything blocked or deferred
