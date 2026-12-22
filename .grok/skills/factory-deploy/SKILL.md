---
name: factory-deploy
description: >
  Deploy and monitoring phase of the factory: deploy a reviewed PRD with Docker
  Compose, test what is deployed, query Prometheus, and write the report in
  knowledge/monitoring/. Use only when the user wants /factory-deploy, to deploy
  a PRD, or as the last phase of /factory.
when-to-use: /factory-deploy, deploy PRD 0003
argument-hint: "<PRD number or path>"
---

# Factory deploy

Phase 4 of `knowledge/README.md`. Read it and follow its steps; this file only says who does them. Nobody fixes code in this phase.

Check the entry first: the PRD is `revisado` and has no pending `bug` of its own. Otherwise stop and say what is missing.

1. `[deployer]` runs `make deploy` and `make bruno`, queries Prometheus six minutes after the deployment, and writes the report and what goes to `knowledge/practices/`. Give it the exact report path.
2. If it returns a missing variable, ask the user to set it in `.env`. Do not read or write that file.
3. Check that the report has a real result in every row.

Gate: everything passes. Then set the PRD to `desplegado`. If something fails, leave the state as it is: its `bug` findings go back to Build. The failed version is still running: say so, and ask the user whether to fix it or to deploy the last commit that worked, if there is one. Do neither on your own.
