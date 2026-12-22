# Factory orchestration

`knowledge/README.md` is the contract of the factory: phases, PRD states, gates, findings format, commands. If it disagrees with a skill, an agent, or this file, the contract wins: say so.

The main agent orchestrates. Spawn project agent types (`explorer`, `planner`, `implementer`, `tester`, `security`, `reviewer`, `deployer`) instead of doing their jobs inline when the work is parallelizable or context-heavy.

Prefix every `spawn_subagent` description with a bracketed tag: `[explorer]`, `[planner]`, `[implementer]`, `[tester]`, `[security]`, `[reviewer]`, `[deployer]`. Do not pass a `persona` argument; Grok ignores it. Put role instructions in the child prompt.

Only the main agent changes the state of a PRD or an ADR. Only the user approves a PRD: write `aprobado` after an explicit answer from them in this conversation, never on your own judgment.

Tell each child the exact path of the PRD and of any report it must read or write.
