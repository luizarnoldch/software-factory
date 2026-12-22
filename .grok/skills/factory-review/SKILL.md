---
name: factory-review
description: >
  Review phase of the factory: run the e2e tests and Bruno in a throwaway environment,
  review the change against its PRD, ADRs and Go practices, and write the
  report in knowledge/reviews/. Use when the user wants /factory-review or to
  review a built PRD.
when-to-use: /factory-review, review PRD 0003
argument-hint: "<PRD number or path>"
---

# Factory review

Phase 3 of `knowledge/README.md`. Read it and follow its steps; this file only says who does them. Nobody fixes code in this phase.

Check the entry first: the PRD is `construido`. Otherwise stop and say what is missing.

1. In parallel, with `run_in_background: true`:
   - `[tester]` runs every check of the report's verification table, review environment included, and returns the real results.
   - `[security]` audits the change and returns its findings.
2. `[reviewer]` gets both answers, reviews the change, and is the only one who writes: the report, the findings it closes, and what goes to `knowledge/practices/`. Give it the exact report path.
3. Check that the report says what the tester's output says, and that the review environment is down: `docker compose -p factory-review ps` lists nothing.

Gate: e2e and Bruno passing, and no pending `bug` for this PRD. Then set it to `revisado`. If a check could not run, or there are bugs, leave the state as it is and stop: show the bugs, and say that the next `/factory-build` or `/factory` with this PRD fixes them.
