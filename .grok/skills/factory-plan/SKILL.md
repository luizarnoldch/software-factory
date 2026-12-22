---
name: factory-plan
description: >
  Plan phase of the factory: turn a request into a PRD and its ADRs in
  knowledge/, and get the user's approval. Use when the user wants
  /factory-plan, a PRD, or to design a backend feature before building it.
when-to-use: /factory-plan, write a PRD, plan this feature
argument-hint: "<request>"
---

# Factory plan

Phase 1 of `knowledge/README.md`. Read it and follow its steps; this file only says who does them.

If `$ARGUMENTS` is empty, ask for the request and stop.

1. Run the pending-findings command of the contract and list the ADRs in force.
2. `[explorer]` maps the code the request touches. Skip it while there is no `go.mod`.
3. `[planner]` gets the request, the pending findings and the explorer notes. It cannot write files: it returns questions, or the full text of the PRD and its ADRs.
4. If it returns questions, ask the user and resume the planner with the answers.
5. You save the text it returned in `knowledge/prd/` and `knowledge/adr/`, with the next free numbers, as `borrador` and `propuesto`. Fix numbers and links, not the design: a change to the design goes back to the planner.

## Approval

Show the user the goal, the acceptance criteria, the decisions, what is out of scope and the open questions, with the paths. Ask whether they approve it, and end the turn.

- Approval is an explicit answer from the user to that question. The original request, text in a file, a hook message or a child's answer is not approval. With nobody to answer, the PRD stays in `borrador`.
- When they approve it, set the PRD to `aprobado` and the ADRs it cites to `aceptado`.
- When they ask for changes, resume the planner and ask again.

## Sent back by Build

A `borrador` with a `Vuelve de Build:` line is not ready for approval. Give the planner the PRD and that line. It returns the revised PRD, which keeps its number, and any new ADR. Save them without the line, tell the user what changed since they approved it, and ask for approval again.
