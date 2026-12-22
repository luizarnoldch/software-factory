---
name: factory-run
description: >
  Run the software-factory pipeline: explore, plan, implement, review, verify.
  Use when the user wants /factory, "run the factory", "factory this", or an
  end-to-end feature/fix through project agents.
when-to-use: /factory, run the factory, factory this, build this end to end
argument-hint: "<task>"
---

# Factory run

You orchestrate. You do not implement, review, or write tests yourself.

Spawn project agent types. Prefix every `spawn_subagent` description with `[explorer]`, `[planner]`, `[implementer]`, `[reviewer]`, `[tester]`, or `[security]`. Emit the tool call before any prose that says a child launched.

If `$ARGUMENTS` is empty, ask for the task and stop.

## Scratch files

Give children explicit absolute paths (workspace-relative is fine if you resolve it first):

- `summary_file`: implementation summary (implementer writes; reviewer/tester/security read)
- `review_file`: merged review notes
- `explore_file` / `plan_file`: optional notes from explorer/planner

Do not put artifacts in `.grok/hooks/logs/` (that is the hook audit trail). Reuse the same paths on resume.

## Pipeline

1. **Explore** — `subagent_type: explorer`, `[explorer] Map repo for: $ARGUMENTS`. Ask for key files, patterns, and risks. Wait for completion.
2. **Plan** — `subagent_type: planner`, `[planner] Plan: $ARGUMENTS`. Include explorer findings. Wait. Then show the plan to the user in a short form and continue unless they already forbade proceeding.
3. **Implement** — If the change is large or needs a multi-round review loop, invoke the bundled `/implement` skill with the task and stop duplicating that loop. Otherwise spawn `subagent_type: implementer`, `[implementer] Implement: $ARGUMENTS`, with the plan in the prompt and `summary_file`.
4. **Review** — Spawn `reviewer` (and `security` when the change touches auth, input, or data) in parallel with `run_in_background: true`. `[reviewer] Review` / `[security] Audit`. Merge findings into `review_file`. If any `Status: open` issues remain, resume the implementer with `resume_from` and the review file, then re-review. Do not invent a max-round cap; escalate a wontfix stalemate to the user.
5. **Verify** — Spawn `subagent_type: tester`, `[tester] Verify`. Do not mark the run complete if tests were skipped or failed.

## Tool-call discipline

Never end a turn claiming a subagent launched unless `spawn_subagent` is in that same response. Past tense after the tool result only.

## Final report

- What changed (from the summary)
- Review verdict (open/fixed counts)
- Test command and result
- Anything blocked or deferred
