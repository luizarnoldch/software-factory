---
name: verify
description: >
  Run this repo's Go checks and tests outside a factory phase. Use when the
  user wants /verify, "run the tests", or to confirm a change before calling it
  done.
when-to-use: /verify, run the tests, lint this, did tests pass
argument-hint: "[optional focus]"
---

# Verify

1. If there is no `go.mod`, or no package yet, say there is nothing to verify and stop.
2. Run the format, check, unit test, integration test and linter commands of `knowledge/README.md`, exactly as written. `$ARGUMENTS` may name a narrower target; honor it.
3. Paste each command and its outcome.
4. If one fails, diagnose from the output. Fix only if the user asked to fix; otherwise report.

This does not change the state of any PRD. A verify step is not complete if you skipped a command: say which and why.
