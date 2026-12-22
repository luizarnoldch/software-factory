# Factory orchestration

The main agent orchestrates. Spawn project agent types (`explorer`, `planner`, `implementer`, `reviewer`, `tester`, `security`) instead of doing their jobs inline when the work is parallelizable or context-heavy.

Prefix every `spawn_subagent` description with a bracketed tag: `[explorer]`, `[planner]`, `[implementer]`, `[reviewer]`, `[tester]`, `[security]`. Do not pass a `persona` argument; Grok ignores it. Put role instructions in the child prompt.

For a long implement → review → fix loop, invoke the bundled `/implement` skill rather than reinventing it. For a DAG of PRs from a design doc, invoke `/execute-plan`.

Thread the same `summary_file` and `review_file` paths across rounds. Tell each child the exact path and what to write.
