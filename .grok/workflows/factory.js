/**
 * ---
 * name: factory
 * description: Run explore, plan, implement, then parallel review (bugs and tests) and merge the findings
 * when_to_use: When the user wants a factory pass on a feature or fix without driving each agent by hand
 * phase: Explore -- Read-only map of the repo for the task
 * phase: Plan -- Read-only implementation plan and critical files
 * phase: Implement -- Smallest change that solves the task
 * phase: Review -- Two reviewers: bugs and tests
 * ---
 */

export default async function factory(args) {
  const task = [args?.query, args?.objective, args?.task]
    .find((v) => typeof v === "string" && v.trim())
    ?.trim();
  if (!task) {
    return "No task given. Run /factory <task> or /workflow factory <task>.";
  }

  const explored = await host
    .agent(
      `You are the factory explorer. Read-only: do not edit files. Map this repository for the task below. Cite file paths. List key files, existing patterns to follow, and risks.\n\nTask: ${task}`,
      { label: "Explore/explorer", readonly: true },
    )
    .wait();
  const exploreText =
    explored.status === "completed"
      ? explored.text
      : `(explorer ${explored.status}: ${explored.text || "no reason given"})`;

  const planned = await host
    .agent(
      `You are the factory planner. Read-only: do not edit files. Using the explorer notes, write a step-by-step implementation plan for the task. Smallest approach that works. End with Critical Files for Implementation.\n\nTask: ${task}\n\n## Explorer notes\n${exploreText}`,
      { label: "Plan/planner", readonly: true },
    )
    .wait();
  const planText =
    planned.status === "completed"
      ? planned.text
      : `(planner ${planned.status}: ${planned.text || "no reason given"})`;

  const implemented = await host
    .agent(
      `You are the factory implementer. Follow existing patterns. Make the smallest change that solves the task. Do not add unrequested features or docs. Do not commit. When done, list files changed and how to verify.\n\nTask: ${task}\n\n## Plan\n${planText}`,
      { label: "Implement/implementer" },
    )
    .wait();
  const implText =
    implemented.status === "completed"
      ? implemented.text
      : `(implementer ${implemented.status}: ${implemented.text || "no reason given"})`;

  const angles = [
    {
      label: "Review/bugs",
      focus: "correctness, edge cases, and regressions only",
    },
    {
      label: "Review/tests",
      focus: "test coverage, missing cases, and whether the repo test runner was or should be run",
    },
  ];
  const reviews = await Promise.all(
    angles.map((angle) =>
      host
        .agent(
          `You are a factory reviewer. Do not patch code. Review the implementation for ${angle.focus}. List each finding as file:line, severity (bug|suggestion|nit), what is wrong, and a suggestion. If none, answer "No findings."\n\nTask: ${task}\n\n## Implementation summary\n${implText}`,
          { label: angle.label, readonly: true },
        )
        .wait(),
    ),
  );
  const notes = reviews.map((r, i) => {
    const body =
      r.status === "completed" ? r.text : `(reviewer ${r.status}: ${r.text || "no reason given"})`;
    return `## ${angles[i].label}\n${body}`;
  });

  return [
    `# Factory run`,
    `Task: ${task}`,
    "",
    "## Plan",
    planText,
    "",
    "## Implementation",
    implText,
    "",
    ...notes,
  ].join("\n");
}
