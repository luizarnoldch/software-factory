/**
 * ---
 * name: factory
 * description: With a task, draft its PRD and stop for approval; with an approved PRD, continue from its state through build, review and deploy
 * when_to_use: When the user wants a factory run in the background instead of driving the phases in the conversation
 * phase: Plan -- Map the code, design, and save the PRD and its ADRs as drafts
 * phase: Build -- Implement the PRD with its tests until the checks pass
 * phase: Review -- Run the review environment, audit the change, and write the report
 * phase: Deploy -- Deploy, verify, and write the monitoring report
 * ---
 */

// The contract is knowledge/README.md. A run cannot ask the user anything, so it never
// approves: a task ends in a draft PRD, and a person approves it in the conversation.
const PHASES = [
  { name: "Build", from: "aprobado", to: "construido", run: build },
  { name: "Review", from: "construido", to: "revisado", run: review },
  { name: "Deploy", from: "revisado", to: "desplegado", run: deploy },
];
const BUILD_ROUNDS = 2;
const STATE = /^(- \*\*Estado:\*\* *)(\S+)/m;

const VERDICT = {
  type: "object",
  properties: { passed: { type: "boolean" }, report: { type: "string" } },
  required: ["passed", "report"],
  additionalProperties: false,
};
// "replan" is the way out of Build when the PRD or an ADR has to change first.
const BUILD_VERDICT = {
  ...VERDICT,
  properties: { ...VERDICT.properties, replan: { type: "string" } },
  required: [...VERDICT.required, "replan"],
};
const REPLAN =
  'If a decision comes up that no ADR covers, or the PRD has to change, stop and put the question in "replan". Otherwise leave "replan" empty.';
const DRAFT = {
  type: "object",
  properties: {
    files: {
      type: "array",
      items: {
        type: "object",
        properties: { path: { type: "string" }, text: { type: "string" } },
        required: ["path", "text"],
        additionalProperties: false,
      },
    },
    questions: { type: "array", items: { type: "string" } },
  },
  required: ["files", "questions"],
  additionalProperties: false,
};

export default async function factory(args) {
  const input = [args?.prd, args?.query, args?.objective, args?.task]
    .find((v) => typeof v === "string" && v.trim())
    ?.trim();
  if (!input) {
    return "No task or PRD given. Run /workflow factory <task | PRD number>.";
  }

  const number = (input.match(/^(?:prd[ -]?)?(\d{1,4})$/i) ??
    input.match(/^(?:\.\/)?(?:knowledge\/prd\/)?(\d{4})-[^/]+\.md$/))?.[1].padStart(4, "0");
  if (!number) {
    return plan(input);
  }
  const file = (await list("knowledge/prd")).find((name) => name.startsWith(`${number}-`));
  if (!file) {
    return `There is no PRD ${number} in knowledge/prd/.`;
  }

  const path = `knowledge/prd/${file}`;
  const state = (await host.read(path)).match(STATE)?.[2];
  const bugs = await pendingBugs(number);
  let first = PHASES.findIndex((phase) => phase.from === state);
  if (first === -1) {
    return state === "borrador"
      ? `${path} is a draft. Continue it in the conversation with /factory ${number}, and run this again once it is approved.`
      : `${path} is in state "${state}": there is nothing to run.`;
  }
  if (bugs.length > 0) {
    first = 0;
  }

  const log = [`# Factory run: ${path}`];
  for (const phase of PHASES.slice(first)) {
    let result;
    try {
      result = await phase.run({ path, number, bugs });
    } catch (error) {
      result = { passed: false, report: String(error?.message ?? error) };
    }
    log.push(`## ${phase.name}`, result.report);
    if (result.replan) {
      const text = (await host.read(path)).replace(STATE, "$1borrador");
      await host.write(path, `${text.trimEnd()}\n\n- Vuelve de Build: ${result.replan}\n`);
      log.push(
        `Stopped: Build needs a decision, so ${path} is back in "borrador". Plan it again in the conversation with /factory ${number}; it needs another approval.`,
      );
      return log.join("\n\n");
    }
    if (!result.passed) {
      log.push(
        `Stopped: the gate of ${phase.name} does not hold, so the PRD state was not advanced. Run again with the same PRD, it continues in Build while there is a pending bug.`,
      );
      if (phase.name === "Deploy") {
        log.push("The version that failed is still running. The user decides whether to fix it or to deploy the last commit that worked.");
      }
      return log.join("\n\n");
    }
    await host.write(path, (await host.read(path)).replace(STATE, `$1${phase.to}`));
  }
  log.push(`${path} is now "desplegado".`);
  return log.join("\n\n");
}

async function plan(task) {
  const map = await agent("Plan/explorer", "explorer", `Map the code this request touches.\n\nRequest: ${task}`, {
    readonly: true,
  });
  const design = await agent(
    "Plan/planner",
    "planner",
    `Design this request. Read the pending findings yourself in knowledge/reviews/ and knowledge/monitoring/. You cannot ask now: return the questions in "questions" and also list them in the PRD as open. Return in "files" the PRD (knowledge/prd/NNNN-<name>.md) and any ADR (knowledge/adr/NNNN-<decision>.md), with the next free numbers.\n\nRequest: ${task}\n\n## Explorer notes\n${map.text}`,
    { readonly: true, schema: DRAFT },
  );

  const { files, questions } = design.structured;
  const taken = [
    ...(await list("knowledge/prd")).map((name) => `knowledge/prd/${name}`),
    ...(await list("knowledge/adr")).map((name) => `knowledge/adr/${name}`),
  ];
  for (const { path, text } of files) {
    const kind = path.match(/^knowledge\/(prd|adr)\/\d{4}-[a-z0-9-]+\.md$/)?.[1];
    const state = text.match(STATE)?.[2];
    if (!kind || taken.includes(path) || state !== (kind === "prd" ? "borrador" : "propuesto")) {
      throw new Error(`The planner returned a file that is not a new draft: ${path} (state "${state}").`);
    }
  }
  const prds = files.filter(({ path }) => path.startsWith("knowledge/prd/"));
  if (prds.length !== 1) {
    throw new Error(`The planner returned ${prds.length} PRDs instead of one.`);
  }
  for (const { path, text } of files) {
    await host.write(path, text);
  }

  return [
    `# Draft: ${prds[0].path}`,
    `Files:\n${files.map(({ path }) => `- ${path}`).join("\n")}`,
    questions.length > 0 ? `Open questions:\n${questions.map((q) => `- ${q}`).join("\n")}` : "No open questions.",
    "It needs the user's approval. Once approved in the conversation, run /factory or /workflow factory with its number.",
  ].join("\n\n");
}

async function build({ path, bugs }) {
  let task =
    bugs.length > 0
      ? `This is a fix round. Fix these pending findings:\n${bugs.join("\n")}`
      : "Implement every step, with unit and integration tests.";
  let check;
  for (let round = 1; round <= BUILD_ROUNDS; round += 1) {
    const done = await agent(
      `Build/implementer-${round}`,
      "implementer",
      `PRD: ${path}\n\n${task}\n\n${REPLAN} "report" is your summary, and "passed" is true if your own run of the commands passed.`,
      { schema: BUILD_VERDICT },
    );
    if (done.structured.replan) {
      return { ...done.structured, passed: false };
    }
    check = await agent(
      `Build/tester-${round}`,
      "tester",
      `Phase: Build. PRD: ${path}\n\nWrite the missing e2e tests and Bruno requests, and run make check, make generate-check and make test-integration. "passed" is true only if all of them pass, every acceptance criterion has its e2e test and every endpoint has its Bruno request. "report" holds each command and its real output. ${REPLAN}\n\n## Implementer summary\n${done.structured.report}`,
      { schema: BUILD_VERDICT },
    );
    if (check.structured.passed || check.structured.replan) {
      break;
    }
    task = `The checks do not pass. Fix the product:\n${check.structured.report}`;
  }
  return check.structured;
}

async function review({ path, number }) {
  const [tests, audit] = await Promise.all([
    agent(
      "Review/tester",
      "tester",
      `Phase: Review. PRD: ${path}\n\nRun every check of the verification table in knowledge/reviews/_template.md. "passed" is true only if all of them ran, and the e2e tests and Bruno pass. "report" holds each command and its real output.`,
      { schema: VERDICT },
    ),
    agent("Review/security", "security", `Audit the change that implements ${path}.`),
  ]);
  const verdict = await agent(
    "Review/reviewer",
    "reviewer",
    `Review the change that implements ${path} and write its report. "passed" is true only if it is ready to deploy.\n\n## Tester results\n${tests.structured.report}\n\n## Security findings\n${audit.text}`,
    { schema: VERDICT },
  );
  return gate(number, verdict.structured, tests.structured.passed);
}

async function deploy({ path, number }) {
  const verdict = await agent(
    "Deploy/deployer",
    "deployer",
    `Deploy ${path} and write its report, with the Prometheus signals read six minutes after the deployment, and what goes to knowledge/practices/. "passed" is true only if every check of the phase ran and passed.`,
    { schema: VERDICT },
  );
  return gate(number, verdict.structured, true);
}

// The reports decide, not the agent that wrote them: a pending bug closes the gate.
async function gate(number, { passed, report }, checksPassed) {
  const bugs = await pendingBugs(number);
  const notes = [report, checksPassed ? "" : "Some checks did not run or did not pass.", ...bugs].filter(Boolean);
  return { passed: passed && checksPassed && bugs.length === 0, report: notes.join("\n") };
}

async function pendingBugs(number) {
  const bugs = [];
  for (const folder of ["knowledge/reviews", "knowledge/monitoring"]) {
    for (const name of (await list(folder)).filter((entry) => entry.endsWith(`prd-${number}.md`))) {
      const text = await host.read(`${folder}/${name}`);
      bugs.push(...text.split("\n").filter((line) => line.startsWith("- [ ] **bug**")));
    }
  }
  return bugs;
}

async function list(folder) {
  const out = await host.run(`ls ${folder}`).wait();
  return out.text.split("\n").map((name) => name.trim());
}

// host.agent takes no agent type, so the role comes from its definition file.
async function agent(label, role, prompt, options = {}) {
  const done = await host
    .agent(
      `You are the factory ${role}. Read .grok/agents/${role}.md and knowledge/README.md and follow them. Do not commit. Do not change the Estado line of any PRD or ADR.\n\n${prompt}`,
      { label, ...options },
    )
    .wait();
  if (done.status !== "completed") {
    throw new Error(`${label} ${done.status}: ${done.text || "no reason given"}`);
  }
  return done;
}
