---
name: factory-build
description: >
  Build phase of the factory: implement an approved PRD in Go with unit,
  integration and e2e tests and Bruno requests, or fix the pending bugs of its reports. Use when
  the user wants /factory-build or to implement a PRD.
when-to-use: /factory-build, implement PRD 0003, fix the bugs of the review
argument-hint: "<PRD number or path>"
---

# Factory build

Phase 2 of `knowledge/README.md`. Read it and follow its steps; this file only says who does them.

Check the entry first. The PRD is `aprobado`, or this is a fix round: it is `construido` or `revisado` and has pending `bug` findings in its reports. Otherwise stop and say what is missing.

1. `[implementer]` copies the missing base files and implements the PRD's steps with unit and integration tests. In a fix round, its prompt lists the pending findings instead.
2. `[tester]` writes the e2e test of each acceptance criterion and the Bruno request of each endpoint, and runs `make check`, `make generate-check` and `make test-integration`.
3. If something fails in the product, resume the implementer with the output, then the tester. If the same failure comes back, stop and show it.
4. If either returns a decision that no ADR covers, or the PRD has to change, stop. Set the PRD to `borrador`, add a line `Vuelve de Build:` with the question to its section "Riesgos y preguntas abiertas", and tell the user that it needs planning and another approval.

Gate: every criterion has its e2e test, every endpoint has its Bruno request, and the tester's output shows all those commands passing on the final code. Then set the PRD to `construido`, also after a fix round, so that Review runs again.
