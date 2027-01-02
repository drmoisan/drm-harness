# Gated UX workflow — implementation handoff

Prepared for Dan Moisan · December 30, 2026

**Target:** the existing `drm-harness` repository, using local Codex orchestration.

**Purpose:** implement a reusable UX workflow and its supporting tools. This document supplies the UX-specific requirements and design proposal. The current repository supplies engineering policy, orchestration, planning, model routing, delegation, environment setup, validation, packaging, and delivery procedures.

This is intake material. It is not an approved engineering plan, an application UX approval, or an execution receipt.

## 1. Objective and scope

The motivating application is nearly complete and uses an **Electron shell, React renderer, and Python background service called the sidecar**. The user wants to improve its UX through a systematic process that explores meaningful alternatives, converges on a clear brief, settles structure and appearance with little code churn, adds behavioral complexity after visual approval, and then implements the approved experience incrementally.

The requested change belongs in `drm-harness`. It creates a reusable capability for consuming application repositories. The application repository, its current screens, user research, service interfaces, and design assets have not been supplied as part of this handoff. Treat the stack as a configurable motivating profile; do not infer product behavior from the harness repository or make Electron mandatory for every future project.

### Requirements from the user

- A coherent staged workflow with one coordinating entry point.
- UX-specific questioning and synthesis that produce a useful brief. The general `grill-me` questioning style alone is insufficient.
- Consideration of alternatives before committing to a design.
- Little code development while look and feel are being aligned.
- Behavioral complexity added after visual decisions, followed by implementation that matches the approved design.
- Incremental adoption in an existing application, with existing functionality considered throughout.
- A useful free design-tool path; Figma's limitations prompted the request for an alternative.
- Integration with the existing harness orchestration, using local Codex.
- No duplication of instructions, mechanisms, or tooling already maintained in the repository.

### Proposed design carried forward

The working proposal is five focused skills, four human decision gates, Penpot as the preferred optional design canvas, a small actual-framework prototype after visual approval, and a handoff into existing engineering orchestration. These are the implementation starting point, not claims that the user independently specified every name or data field.

Local Codex should use the smallest compatible extension to the current harness. Exact artifact paths, schemas, commands, adapters, and child boundaries are engineering decisions. Resolve them from the repository without asking the user routine architecture questions. Escalate changes that would materially reduce the requested workflow or change its approval boundaries.

### Execution preference and history

Local Codex execution supersedes the earlier request for Codex Cloud. A prior cloud attempt stopped during environment readiness checks, before native planning or UX implementation; it produced no UX feature PR. Its environment-specific diagnostics are not prerequisites for this local effort. Reassess readiness in the current local checkout using the repository's own process.

## 2. Integration and expected work size

Use `AGENTS.md` and the existing `orchestrate` entry point in the current checkout. If the native planner classifies the change as an epic, use the repository's existing epic preparation and execution path.

**Expected size: a small epic.** The scope spans workflow behavior, state and approval semantics, specialist instructions, an optional external tool integration, and engineering handoff. A candidate decomposition is:

| Candidate work area | Intended result |
| --- | --- |
| Workflow foundation | UX artifact extensions, gate transitions, approval bindings, selective invalidation, and resumption. |
| UX capabilities | Brief interview, design exploration, independent review, and the coordinating entry point. |
| Design tools | Optional Penpot integration, usable visual evidence, and bounded prototype support. |
| Engineering integration | Approved-scope handoff, complete supported distribution, documentation, and lifecycle validation. |

This is a sizing aid. The native planner owns the actual route, dependencies, ownership, and independently reviewable children. Avoid creating separate runtime, scheduler, checkpoint, approval, or delivery systems where the harness already provides the needed mechanism.

### Proposed skills and responsibilities

| Skill | UX-specific responsibility |
| --- | --- |
| `ux-orchestrate` | Coordinate intake, stages, decisions, status, resumption, revisions, and the engineering handoff. |
| `ux-brief` | Inspect context, conduct a UX-specific interview, surface tradeoffs, and synthesize an actionable brief. |
| `ux-design` | Develop structural and visual alternatives, refine selections, and specify states and interactions. |
| `ux-review` | Independently assess the design against the brief, feasibility, accessibility, and required state coverage. |
| `ux-implementation-handoff` | Translate approved UX decisions into a bounded, verifiable input for the native engineering workflow. |

Use a small specialist set: brief facilitator, designer, and independent reviewer. Keep shared behavior in the appropriate skills and use the harness's existing role/delegation mechanisms. Existing engineering specialists implement production changes.

The user should be able to start, resume, ask for status, revise a decision, select an alternative, approve a gate, or request the implementation handoff through the coordinating entry point. Exact invocation syntax should follow current conventions.

## 3. UX discovery and the brief

### Begin with an application audit

Inspect available code, documentation, screens, components, and existing research before asking questions. Record what is known about the selected workflow and its current implementation. Identify behavior and contracts to preserve, existing design assets to reuse, and uncertainties that affect feasibility.

For the motivating stack, inspect the actual boundary between React, Electron, and the Python sidecar. Establish which behavior uses HTTP, IPC, events, or another interface. Record asynchronous operations and relevant failure/recovery behavior. The stack description alone does not establish those interfaces.

Limit the initial scope to a representative workflow or bounded product area. A full application inventory can be shallow while the selected workflow receives deeper analysis.

### Interview behavior

The brief skill must do more than present a generic questionnaire or fill blanks. It should:

1. State what it already knows and identify the highest-impact uncertainties.
2. Ask a small batch of relevant questions, using concrete options when that helps the user decide.
3. Explain the design consequence of important tradeoffs, including a recommendation when justified.
4. Synthesize the answers into decisions, constraints, and remaining uncertainties.
5. Reconcile contradictions and return for clarification only where they materially affect the design.
6. Present a brief that the user can actually approve.

Keep observations, user statements, preferences, assumptions, recommendations, and decisions distinguishable. Label missing research and unverified assumptions. Agent critique is heuristic review; it is not representative-user testing.

### Required substance of the brief

| Area | Questions the brief must resolve or explicitly leave open |
| --- | --- |
| Users and setting | Who performs the work? What expertise, frequency, environment, and accessibility needs matter? |
| Problem and outcomes | What is difficult today? Which outcomes would make the redesign worthwhile? |
| Priority tasks | What are the principal tasks, entry points, decision points, and completion conditions? |
| Scope | What is the first workflow or product area? What is excluded? |
| Existing application | What functionality, terminology, components, integrations, and user habits should be preserved? |
| Information and content | What information is needed at each step? What realistic content, density, and edge cases must designs show? |
| Interaction constraints | What do desktop input, keyboard use, window sizing, native UI, asynchronous work, and service capabilities imply? |
| Visual direction | What brand assets, visual preferences, references, and usability priorities exist? Which are preferences versus constraints? |
| Success and evidence | What can be checked by inspection, implementation tests, or actual user task testing? What evidence is still missing? |
| Delivery | What bounded slice should be designed and implemented first? What assumptions could force reconsideration? |

The reusable harness must be implementable before this product-specific discovery happens. Use an explicitly synthetic application fixture for examples and tests.

## 4. Stages, gates, and code boundaries

Each gate should present the actual review material, a recommendation, meaningful tradeoffs, unresolved uncertainties, and the scope of the next permitted work. Routine work within an authorized stage proceeds autonomously. Human approval is needed at the decision gates, not after each tool operation.

| Stage and gate | Work and evidence | Decision |
| --- | --- | --- |
| Audit and discovery → **G1: brief** | Current-state findings, priority tasks, scope, constraints, success criteria, preserved behavior, and open questions. | Approve the problem and design brief for the selected scope. |
| Structural exploration → **G2: structure** | Information architecture, navigation, principal flows, and low-fidelity layouts. Compare alternatives with equivalent tasks and content. | Select and approve the structure. |
| Visual exploration → **G3: visual direction** | Representative screens on the chosen structure, showing hierarchy, typography, spacing, density, color, components, and relevant window sizes. | Approve the visual direction. |
| Interaction refinement → **G4: interaction and readiness** | State/transition specification, a bounded prototype where needed, and independent review with resolved or explicitly dispositioned findings. | Approve the interaction design and release the bounded scope for engineering implementation. |
| Incremental implementation and review | Native engineering work implements an approved slice; actual application evidence is compared with the approved UX. | Accept the slice or return affected decisions for revision. |

Two or three materially different alternatives is a useful default for structural and visual exploration. Avoid producing extra options merely to meet a count. Structural alternatives should differ in how users accomplish their work; visual alternatives should preserve the selected structure so appearance can be judged fairly.

If the user requests a combination, such as the layout from one option and the visual treatment from another, render and review that combined candidate before recording approval of it.

### Phase-specific write boundaries

| Current approval | Permitted work in a consuming application |
| --- | --- |
| Before G3 | Read the application; create briefs, specifications, editable designs, and visual review exports. Do not develop a new application prototype or alter production behavior. |
| G3 approved, G4 pending | Create the smallest isolated preview, story, fixture, or prototype needed to resolve interaction uncertainty. Reuse existing components where feasible. |
| G4 approved | Implement the approved scope in bounded production slices through native engineering orchestration. |

A preview may import an existing component. Refactoring production components or changing service behavior to make that preview work is production implementation and belongs after G4. Avoid developing a second complete application as the prototype.

These restrictions govern future application UX runs. They do not prevent Codex from writing the harness implementation, templates, and tests requested by this handoff.

### Interaction coverage

For the selected workflow, cover relevant default, loading, empty, success, error, cancellation, recovery, and unavailable-service states. Include keyboard navigation, focus, important transitions, and asynchronous sidecar behavior. Mark genuinely inapplicable states with a reason.

Use realistic sample content and bounded scenarios. Separate automatic checks, heuristic review, and any actual user testing. A visual export or an agent recommendation does not establish that a real user successfully completed a task.

### Incremental adoption

Approve a shared visual foundation and a first representative workflow, then expand in bounded slices. Later workflows can reuse valid shared decisions and need only the relevant new review. A change in one workflow should not automatically reopen every unrelated decision in the product.

## 5. Tool requirements

The tool choices should serve the workflow and remain optional where appropriate. The user should not have to coordinate several disconnected applications manually.

### Preferred design canvas: Penpot

Penpot is the proposed free-first editable canvas. Support an optional integration with its [official MCP capabilities](https://help.penpot.dev/mcp/), using current documentation when implementing. Do not require Penpot for ordinary harness startup, brief creation, status, or resumption. A mandatory paid design subscription is outside the intended tool path.

The adapter should verify actual connection and target scope, operate on explicit design targets, provide editable output plus inspectable review evidence, and report unavailable operations accurately. Its useful behaviors include:

- Identify the connected session and intended file/page/board before modification.
- Preserve a traceable link between the approved design and its review evidence.
- Serialize writes to shared targets and resume without unintended duplication or overwrite.
- Handle disconnects, suspended tabs, missing exports, and unsupported operations with actionable, resumable status.
- Keep credentials in the host's supported configuration rather than committed UX artifacts.

A successful tool invocation is insufficient proof that the intended design or export exists; inspect the resulting artifacts. Documented inspectable code or asset exports still require implementation work to become the application's React/Electron experience.

Discover the actual local tools and integration limits. Tools available in this ChatGPT conversation are not evidence that local Codex has the same capabilities. Prefer the smallest supported configuration and adapter; mandatory self-hosting or a general MCP platform redesign is not part of this request.

If Penpot is unavailable, continue stages that can proceed with repository-owned design material and reviewable visual artifacts. Clearly identify any blocked Penpot-specific work. If a gate requires evidence that cannot be produced, leave that gate pending. Do not substitute a prose description for visual review.

Relevant patterns from Penpot's official AI Kit may be adapted selectively. Preserve attribution and license requirements for reused material. Its installation and orchestration should not become a second workflow authority inside the harness.

### Preview and verification tools

For the React profile, [Storybook](https://storybook.js.org/docs) is a useful proposed preview environment after G3. Reuse an existing suitable preview setup if available. Add tooling only when it resolves an identified need.

Mock the actual service boundary. [MSW](https://mswjs.io/docs/) is a candidate for HTTP interactions; it is not a generic replacement for Electron IPC. Use appropriate IPC or sidecar adapters and representative responses where needed.

Component previews establish only the behavior they exercise. Validate Electron-specific focus, shortcuts, native dialogs, window sizing/scaling, and sidecar lifecycle/error handling in the actual shell when implementing the relevant slice. Record checks that could not be performed.

## 6. UX artifact, decision, and resumption semantics

Reuse the harness's current artifact, checkpoint, approval, and handoff contracts. Add only missing UX-specific structure. The following are information requirements, not a demand for one new file or schema per bullet:

- Application profile and baseline evidence for the selected scope.
- Brief, assumptions, open questions, and design constraints.
- Structural and visual alternatives, tradeoffs, and selections.
- Design references, component/token mappings, and review exports.
- State/transition coverage and prototype boundaries.
- Review findings, dispositions, and accepted uncertainties.
- Human decisions tied to the material actually reviewed.
- A bounded implementation scope and its acceptance criteria.
- Current stage, next action, pending decision or blocker, and affected dependencies.

Keep portable design evidence and decisions distinct from disposable runtime checkpoints, following existing repository conventions. Retain enough context to resume after interruption without repeating settled questions or silently skipping missing evidence.

### Approval binding

An approval must identify the gate, application/repository and workflow scope, selected option, exact reviewed artifact revision, the actual human decision source and time, accepted uncertainties, and the next permitted scope. Bind to revision identifiers or content hashes as appropriate to the existing system.

Where an external design tool is used, retain stable target references and pinned version/export evidence sufficient to identify what was reviewed. Do not assume an unversioned live canvas will remain unchanged.

The approval mechanism must not infer consent merely from an agent recommendation, a planning directive, successful validation, or the existence of a hash. A hash identifies content; it does not independently authenticate a human decision. Use the harness's supported decision capture mechanism. Test approvals must remain clearly synthetic.

Scope approval narrowly enough to prevent reuse for unrelated repositories, workflows, or revisions. Reuse an approved shared visual foundation explicitly, with its dependencies, rather than copying approval records into unrelated runs.

### Revision and invalidation

Material changes reopen the affected decisions and dependent handoffs:

| Change | Expected reconsideration |
| --- | --- |
| Users, problem, or major scope changes | Relevant G1 decisions and their downstream dependencies. |
| Navigation, information architecture, or principal flow changes | Relevant G2 decisions and downstream design/interaction approvals. |
| Material visual changes, such as density or palette | Relevant G3 decisions and dependent interaction evidence. |
| A service capability or contract change | Affected feasibility, interaction, and implementation assumptions. |
| Unrelated code changes | Recheck dependencies; do not automatically invalidate every UX decision. |
| A correction within approved design rules | Record the correction; reopen a gate only if its decision or evidence is materially affected. |

Resumption must verify that referenced artifacts still exist and approvals still apply. Clearly distinguish waiting for a human design decision from a technical execution failure using the harness's supported states.

## 7. Review and engineering handoff

The independent reviewer should assess alignment with the brief, task clarity, consistency, information density, relevant accessibility concerns, state coverage, and feasibility against known application constraints. The reviewer should not approve its own design work on behalf of the user.

Findings should identify the affected artifact or state, severity, evidence, and required disposition. Prevent an implementation-ready result while a finding designated blocking under the adopted review contract remains unresolved. Record consciously accepted uncertainty without portraying it as tested fact.

After G4, the implementation handoff should provide the native engineering workflow with:

1. Approved scope and exact design/specification revisions.
2. Visual references and screen/state/transition mapping.
3. Components, styles, tokens, and assets to reuse or introduce.
4. Relevant Electron/React/sidecar boundaries and behavior to preserve.
5. UX acceptance criteria and the evidence needed to assess them.
6. The first bounded implementation slice and its exclusions.
7. Conditions that require returning to design review.

Reference existing engineering planning, execution, review, testing, and delivery contracts. UX orchestration must not create a nested engineering scheduler or replace those procedures.

Apply gate requirements through the harness's actual supported enforcement points. State clearly what is mechanically enforced and what remains agent policy, including limitations involving terminal-mediated edits or external design tools. Do not claim complete write prevention from prompt instructions alone.

## 8. Acceptance scenarios

Use the repository's existing test and validation infrastructure. Verify meaningful behavior and integration rather than exact prompt wording. The scenarios below supplement existing repository-wide quality requirements.

| ID | Scenario | Required outcome |
| --- | --- | --- |
| UX-01 | Start a UX run for a synthetic Electron/React/sidecar project. | Context is inspected; the brief asks relevant unresolved questions and distinguishes facts from assumptions. No real product findings are invented. |
| UX-02 | Complete the normal discovery-to-handoff flow. | Each of G1–G4 records a decision on concrete material; the final handoff resolves to the approved scope and revisions. |
| UX-03 | Request structural and visual alternatives. | Structural choices address task/flow differences; visual choices use the selected structure and comparable content. Outputs are inspectable. |
| UX-04 | Reject a candidate, revise it, or combine two candidates. | The actual revised/combined material is presented for review. A previous candidate's approval does not silently transfer. |
| UX-05 | Attempt prototype or production work too early. | The UX entry point and engineering handoff reject a request without the required approval. Supported write controls enforce their boundaries, and uncovered paths are documented separately. G3 permits only bounded preview work; G4 is required for production scope. |
| UX-06 | Expand a preview into a production refactor. | The scope change is detected or explicitly surfaced and routed through the required approval boundary. |
| UX-07 | Present stale, unrelated, malformed, or unbound approval data. | Validation rejects it; an agent recommendation or directive cannot stand in for the human decision. |
| UX-08 | Change a brief, structure, visual rule, or service constraint after approval. | Affected downstream approvals/handoffs are invalidated; unaffected decisions remain usable. |
| UX-09 | Interrupt and resume a run. | Stage, decisions, remaining questions, target references, and blockers are recovered; missing or changed evidence is detected. |
| UX-10 | Remove required review material or leave a blocking review finding unresolved. | The relevant gate/handoff does not claim readiness. The next required action is clear. |
| UX-11 | Run without Penpot configured. | Ordinary harness behavior and independent UX stages work. Missing Penpot capabilities are explicit; no external-tool success is fabricated. |
| UX-12 | Disconnect a Penpot session, omit an export, or resume an interrupted write. | The adapter reports the specific problem and preserves scope; retry/resume avoids unintended duplicate or destructive changes. |
| UX-13 | Exercise mocks and previews for the motivating stack. | HTTP and IPC boundaries are handled appropriately; preview evidence is not misreported as validation of native Electron behavior. |
| UX-14 | Hand off the first approved implementation slice. | The existing engineering orchestrator receives usable scope, evidence, acceptance criteria, and return-to-design conditions; no second scheduler is required. |
| UX-15 | Start a subsequent workflow using an approved shared visual foundation. | Valid shared decisions can be reused explicitly while new workflow-specific decisions receive their required review. |
| UX-16 | Install/distribute the capability through supported harness paths, including Codex-only use. | Skills and runtime dependencies are complete; ordinary non-UX workflows remain unaffected. Existing generation/distribution checks pass. |

Simulated external responses and approvals may prove deterministic behavior, but must be labeled as fixtures. A live Penpot check, when available, should demonstrate a scoped read, a reversible design change on a designated test target, and observable review output. If unavailable, report that integration as unverified and identify the missing prerequisite; do not present fixture success as a live result.

Completion should include the working entry point and capabilities, useful templates/examples, verification evidence, the reviewable change or PR, and explicit remaining limitations. A collection of prompt files without functioning state transitions and engineering integration does not meet the intended scope.

## 9. Source pointers and context boundary

### Repository authority

Canonical repository: [drmoisan/drm-harness](https://github.com/drmoisan/drm-harness). The earlier `drm-copilot` name refers to this repository's previous identity.

Read-only inspection on December 30, 2026 observed main at `e263b616525934a2f9b958e7e3bde4051e751574`. The proposed five UX skills were absent from the shared skill directory at that revision. This is an audit reference, not a required execution baseline. Recheck the actual local checkout.

Existing entry points are [AGENTS.md](https://github.com/drmoisan/drm-harness/blob/e263b616525934a2f9b958e7e3bde4051e751574/AGENTS.md), [orchestrate](https://github.com/drmoisan/drm-harness/blob/e263b616525934a2f9b958e7e3bde4051e751574/.agents/skills/orchestrate/SKILL.md), [epic-plan](https://github.com/drmoisan/drm-harness/blob/e263b616525934a2f9b958e7e3bde4051e751574/.agents/skills/epic-plan/SKILL.md), [epic-run](https://github.com/drmoisan/drm-harness/blob/e263b616525934a2f9b958e7e3bde4051e751574/.agents/skills/epic-run/SKILL.md), and the [shared skill authoring guidance](https://github.com/drmoisan/drm-harness/blob/e263b616525934a2f9b958e7e3bde4051e751574/.agents/skills/README.md). Follow the current checkout's versions and their referenced contracts. This packet deliberately does not copy them.

### External implementation references

- [Penpot MCP documentation](https://help.penpot.dev/mcp/): official connection and capability reference; checked December 30, 2026. Verify the current local integration during implementation.
- [Penpot AI Kit](https://github.com/penpot/penpot-ai-kit): optional source of UX/design tool patterns, with its own license. Reviewed as a reference, not selected as a replacement orchestration framework.
- [Storybook documentation](https://storybook.js.org/docs): official reference for isolated component/page previews; checked December 30, 2026.
- [MSW documentation](https://mswjs.io/docs/): official reference for network/API mocking; checked December 30, 2026.

External-tool capability descriptions above are based on these official references. The gates, interview method, approval semantics, and acceptance scenarios are the proposed harness design from this discussion.

### Choices to settle during native planning

Determine how UX metadata extends current contracts, how skills/roles are registered and distributed, which existing enforcement points cover the phase boundaries, and what optional preview/design adapters are needed. These are ordinary implementation choices.

Actual product users, screen requirements, visual preferences, repository location, and Penpot account/target access remain application-run inputs. They should not block implementing the reusable harness capability with synthetic fixtures.
