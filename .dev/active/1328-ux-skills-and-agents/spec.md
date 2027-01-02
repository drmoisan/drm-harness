# ux-skills-and-agents (Issue #1328) — Spec

- **Issue:** #1328
- **Parent:** epic ux-gated-workflow (#1325), wave-2 child; integration branch `epic/ux-gated-workflow-integration`
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.3
- **Work Mode:** full-feature
- **Run mode:** epic fast mode, `child_ci: integration_only`
- **Primary technical source:** `.dev/active/1328-ux-skills-and-agents/research/research.2026-12-31T01-28.md`
- **Environment facts:** cited from `.claude/skills/execution-environment/SKILL.md` (`## Tool Routes by Agent`, `## Batch Budget`, `## Hook Execution Context`, `## Contract Tests That Pin Mirrored Files`, `## CI Shape and Required Checks`, `## CI-Only Failure Classes`, `## Test Execution Policy`); not restated here.

## Overview

The ux-gated-workflow epic (#1325) adds a gated UX workflow to drm-harness. Waves 0 and 1 provide the run state, approval manifest, approval receipt capture, write-boundary hook, and visual evidence tools. No skill or agent yet drives a run through the four gates (G1 brief, G2 structure, G3 visual direction, G4 interaction and readiness).

This child adds four skills (`ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`), three agents (`ux-brief-facilitator`, `ux-designer`, `ux-reviewer`), the Codex model-routing entries for the three agents, and one Claude PreToolUse hook (`enforce-ux-agent-write-scope.ps1`) that restricts the write scope of the three agents. All skill and agent files are produced through the harness sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1` for Claude and Codex, and reach Copilot through the consumer lists of `config/harness-parity-matrix.json` (D1, D3, D9).

The counts above (four skills, three agents) and the five Codex profile variants per agent are supported by `## Numeric Derivation Evidence` in `.dev/active/1328-ux-skills-and-agents/research/2026-12-31T01-35-ux-skills-and-agents-research.md`, claims N2a, N2b, and N1, each derived over an exhaustive repository search scope with two independent derivations and an explicit member-set comparison.

## Scope and Owned Scenarios

- UX-01: primary owner (coordinator flow and brief start behavior). End-to-end verification is performed in the wave-3 child.
- UX-03, UX-04, UX-10, UX-15: skill side only. The state, manifest, invalidation, and evidence mechanics are owned by the wave-0 and wave-1 children (epic `## Acceptance Scenario Ownership`).
- Out of scope: see `## Non-Goals`.

## Behavior

### Skill `ux-orchestrate` (main-session coordinator)

- Runs in the main session, as `orchestrate` does (D9). The Claude copy carries no `context` and no `agent` frontmatter key. The Codex source uses root-session wording and reads the operation and arguments from the invoking user request.
- Claude-only frontmatter and the `$ARGUMENTS` block enter through `scripts/harness-generation/sources/skills/ux-orchestrate.substitutions.json`: `argument-hint: "[start|resume|status|revise|select|approve|handoff] [workflow-slug] [args]"` and an `## Invocation Argument` section.
- Operations, each a `###` subsection under `## Operations`:
  - `### Start`: creates a run for a workflow slug and an application profile (`electron-react-sidecar` or `web-react`), optionally names an approved shared visual foundation (see `### Shared visual foundation reuse`), and delegates the application audit and interview to `ux-brief-facilitator`. The `repository` value of the run is the value of `Get-UxApprovalRepositoryKey`. The profile is read with `Get-UxApplicationProfile` from `.dev/ux/application-profile.json`; there is no default profile, and a refusal is reported with its next action.
  - `### Resume`: reads `artifacts/orchestration/ux-state.json` through `Get-UxResumptionReport`, with the scriptblock of `Get-UxApprovalReceiptLookup` passed as `-ReceiptLookup`, verifies that every referenced artifact exists and that every recorded approval manifest hash still equals the recomputed hash, reports each stale approval, and distinguishes a run waiting for an owner decision from a technical execution failure.
  - `### Status`: reports the current gate, the state of G1 to G4, the pending decision or blocker, the next required action, and the uncovered write-boundary paths recorded for the run (D14).
  - `### Revise`: applies a requested change to a decision through `Get-UxInvalidatedGates` (D15). A change to a tagged input reopens that gate and every downstream gate. Any other change is recorded as a correction in `corrections.md` of the workflow's durable records, and `ux-reviewer` is delegated to state its materiality.
  - `### Select`: records the owner's choice among presented alternatives at G2 or G3 as the candidate for approval. A selection is not an approval.
  - `### Approve`: records an approval only under `## Approval Recording`.
  - `### Handoff Request`: permitted only when G4 is approved, the G4 approval is not stale, and no blocking finding is unresolved. Until the wave-3 skill `ux-implementation-handoff` exists, the operation reports that skill as unavailable by name and performs no handoff.
- `## Gate Order`: a table with rows G1, G2, G3, G4 in that order. A gate is presented for approval only when every earlier gate is approved and not stale. An approval is recorded only for the current pending gate.
- `## Gate Presentation`: every gate presentation contains five labeled items, in this order:
  - `- Review material:` each artifact path with its SHA-256 from the approval manifest.
  - `- Recommendation:` the agent recommendation, labeled as a recommendation and not consent.
  - `- Tradeoffs:` the meaningful tradeoffs between the options.
  - `- Uncertainties:` the unresolved uncertainties, separating facts, assumptions, and missing evidence.
  - `- Next permitted scope:` the work permitted after approval (write boundaries per epic `## Shared Design`).
- Gate-specific review material (handoff section 4):
  - G1 brief: current-state findings, priority tasks, scope, constraints, success criteria, preserved behavior, and open questions.
  - G2 structure: information architecture, navigation, principal flows, and low-fidelity layouts for two or three alternatives with equivalent tasks and content, as rendered evidence.
  - G3 visual direction: representative screens on the selected structure (hierarchy, typography, spacing, density, color, components, profile window sizes), as rendered evidence.
  - G4 interaction and readiness: state and transition specification, a bounded preview where needed, and the `ux-reviewer` findings with every finding resolved or explicitly dispositioned.
- `## Readiness`: readiness is evaluated with `Test-UxGateReadiness` (`Ready`, `ReasonCodes`, `NextAction`). A gate presentation does not claim readiness when any required review material is missing, when a manifest file hash does not match, or when a blocking finding is unresolved. In each case it states the next required action (UX-10).
- `## Approval Recording`: the coordinator records an approval only after it consumes, through `Find-UxApprovalReceipt`, a receipt that satisfies every condition below. The section lists the conditions as labeled items:
  - `- Gate match:` the receipt gate equals the current pending gate.
  - `- Option match:` the receipt option equals the selected option.
  - `- Scope match:` the receipt repository and workflow scope equal the run scope.
  - `- Unexpired:` the receipt is within its validity window as defined by the wave-1 contract.
  - `- Manifest hash match:` the approval manifest recomputed at recording time equals the manifest hash of the material presented at the gate.
  - `- Not replayed:` the receipt was created at or after the instant at which the gate was last opened (`gate_opened_at`), and its hash is not already used by an approval record.
  - The section states the recording order:
    1. `Find-UxApprovalReceipt` must return the status `Found`. Any other status (`Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`) records nothing.
    2. The receipt reference is taken from the receipt that `Get-UxApprovalReceiptByHash` returns.
    3. The record path is `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json` with the next sequence, beside `<gate>-<sequence>.manifest.json`. An existing record is not overwritten.
    4. The record is checked with `Test-UxApprovalRecord -AtRecordTime -ReceiptLookup <scriptblock>`, where the scriptblock is that of `Get-UxApprovalReceiptLookup`. It is written only when the check returns valid.
  - The recorded approval record carries the delivered fields: `schema_version`, `gate`, `scope.repository`, `scope.workflow_slug`, `option`, `candidate_lineage`, `manifest_sha256`, `receipt.receipt_sha256`, `receipt.session`, `receipt.recorded_at`, `receipt.expires_at`, `approved_at`, `accepted_uncertainties`, `next_permitted_scope` (`none` for G1 and G2, `preview` for G3, `production` for G4), `depends_on`, `reuses`, `source` (`owner_receipt`), and `fixture` (optional; synthetic records only).
  - When any condition fails, no approval is recorded, and the coordinator reports the failing condition and instructs the owner to type `/ux-approve <gate> <option>`. The coordinator does not define that command (wave 1 owns it).
- `## Not Consent`: a labeled list stating that none of the following constitutes an approval: an agent recommendation, a planning directive, an owner-directive block, validator success, the existence of a hash, an approval of a different candidate, and any `ux-reviewer` output.
- `## Model Routing`: on Claude, the coordinator applies `## Model Selection` of the `orchestrate` skill to each delegation to the three agents (assess band, resolve model, record the routing receipt in the run state, pass `model` on the delegation). On Codex, the coordinator resolves the agent profile through `codex-model-routing` (`<agent>-c<n>`).
- `## Enforcement Boundaries`: states what is mechanical and what is policy: the wave-1 write-boundary hook (Claude and Codex), the Claude hook `enforce-ux-agent-write-scope.ps1` (Claude only), the receipt requirement (both runtimes; prevents agent fabrication, not cryptographic authentication, D11), and the Codex reviewer restriction (policy only). It states that a `Write(<path>)` entry in an agent `tools` list is not a mechanical boundary. It also states that:
  - staging or committing `.dev/ux/` records is not exempt from the preimplementation gate (epic coordinator decision CD-2), and the coordinator reports uncommitted records;
  - preview and production code remains an implementation write under that gate, in addition to the UX write boundary;
  - the uncovered path classes are those of the `## Uncovered Paths` section of the `ux-approve` skill, which this section carries.
- `## Upstream Contracts`: cites each consumed contract by its Planned Contract Name (see `## Upstream Contract Verification`).
- Library use: no command-line entry exists for the library. The skill gives one worked PowerShell 7 call form that imports the module and passes the byte reader (path to raw bytes, or null when unreadable), the clock, and, for the receipt functions, the directory lister. The Claude libraries are at `.claude/lib/ux-workflow/` and `.claude/lib/ux-approval/`. On Codex they are at `.codex/lib/ux-workflow/` and `.codex/lib/ux-approval/`, stored under `extensions/drm-harness/resources/lib/`; no physical `.codex/lib/` directory is created in this repository.

### Shared visual foundation reuse (UX-15, skill side)

- `ux-orchestrate` `### Start` accepts an explicit reference to an approved shared visual foundation from another workflow slug in the same repository. The coordinator records the reference with its `depends_on` tags, and the new approval record carries it as a `reuses` entry (`workflow_slug`, `gate`, `approval_record_path`, `manifest_sha256`). The coordinator verifies through `Test-UxApprovalManifestCurrent` that it is not stale, and never copies the approval record into the new run.
- `ux-design` `## Shared Visual Foundation Reuse` states that reused decisions are cited with their approval reference, and that every new workflow-specific decision goes through its gate.

### Skill `ux-brief`

Required sections:

- `## Application Audit`: inspect code, documentation, screens, components, and existing research before asking questions; for the `electron-react-sidecar` profile, record which behavior uses HTTP, IPC, events, or another interface, and record asynchronous operations and failure and recovery behavior.
- `## Interview Batches`: state what is known and the highest-impact uncertainties; ask a small batch of questions with concrete options; state the design consequence of each important tradeoff with a recommendation when justified; synthesize answers into decisions, constraints, and remaining uncertainties; return for clarification only where a contradiction materially affects the design. The coordinator relays each batch between the owner and `ux-brief-facilitator`.
- `## Fact and Assumption Labels`: observations, owner statements, preferences, assumptions, recommendations, and decisions are labeled distinctly; missing research and unverified assumptions are labeled; agent critique is labeled heuristic review, not user testing.
- `## Brief Content`: a table with the ten areas of handoff section 3 (Users and setting; Problem and outcomes; Priority tasks; Scope; Existing application; Information and content; Interaction constraints; Visual direction; Success and evidence; Delivery), each resolved or explicitly left open.
- `## No Invented Findings`: examples and tests use only the synthetic profile names; no product-specific finding is stated without a source in the audited application.
- `## Readiness for G1`: the brief is presented through `ux-orchestrate` `## Gate Presentation`.

### Skill `ux-design`

Required sections:

- `## Structural Alternatives`: two or three alternatives that differ in how users accomplish the priority tasks, with equivalent tasks and content; no alternative is added only to meet a count.
- `## Visual Alternatives`: alternatives built on the selected structure with comparable content.
- `## Revised and Combined Candidates`: a revised, rejected-then-revised, or combined candidate is rendered and its evidence captured before it is presented for approval; an approval of a previous candidate does not transfer (UX-04).
- `## State and Interaction Coverage`: default, loading, empty, success, error, cancellation, recovery, and unavailable-service states, keyboard navigation, focus, transitions, and asynchronous sidecar behavior; an inapplicable state is marked with a reason.
- `## Visual Evidence`: G2 and G3 evidence is rendered HTML/CSS captured to PNG through the wave-1 capture command and recorded as approval-manifest entries; prose is never visual evidence (D5); optional Penpot targets are recorded through the wave-1 adapter only. The coordinator performs an optional Penpot step, because `ux-designer` has no Penpot tool and no adapter entry. The section states that the evidence library has no Codex copy until #1330, so the capture command is not available on a Codex destination before then.
- `## Shared Visual Foundation Reuse`: as above.

### Skill `ux-review`

Required sections:

- `## Review Independence`: the review assesses alignment with the brief, task clarity, consistency, information density, accessibility, state coverage, and feasibility; the reviewer does not review its own design work.
- `## Findings`: each finding records artifact or state, severity, evidence, and required disposition; findings are written under `.dev/ux/<workflow-slug>/review/`.
- `## Blocking Findings and Readiness`: a finding designated blocking prevents readiness until resolved or explicitly dispositioned; accepted uncertainty is recorded without being presented as tested fact.
- `## Correction Materiality`: for a correction recorded under D15, the reviewer states whether it is material and which gate it affects.
- `## No Approval Authority`: the reviewer never records, recommends as recorded, or edits an approval; it has no Bash and cannot call the receipt lookup or any approval-recording function.

### Agents

| Agent | Claude `tools` | `skills` preload | Claude `model` default | Notes |
|---|---|---|---|---|
| `ux-brief-facilitator` | `Read`, `Grep`, `Glob`, `Write`, `Edit` | `ux-brief` | `sonnet` | No Bash. Writes brief drafts under `.dev/ux/<workflow-slug>/`. |
| `ux-designer` | `Read`, `Grep`, `Glob`, `Write`, `Edit`, one Bash entry for `Invoke-UxEvidenceCapture.ps1` | `ux-design` | `opus` | The Bash entry covers `pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` and its arguments only. No Penpot tool and no Penpot adapter entry. |
| `ux-reviewer` | `Read`, `Grep`, `Glob`, `Write(/.dev/ux/**/review/**)` | `ux-review` | `opus` | No `Bash`, `Edit`, `MultiEdit`, `NotebookEdit`, or MCP entry. |

- All three: `memory: project`; no agent-scoped hooks in frontmatter; no `context` key.
- Codex: each agent is a generated base alias `.codex/agents/<agent>.toml` (no `model` or `model_reasoning_effort` key in the source; the generator inserts the C3 pair) plus the variants `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` from `scripts/dev_tools/generate_codex_agent_variants.py`. Each Codex agent reads its phase skill from `.agents/skills/<skill>/SKILL.md`.
- The coordinator always passes `model`; the frontmatter default applies only to an unrouted call.

### Write-scope hook `enforce-ux-agent-write-scope.ps1` (DEC-2)

Modeled on `.claude/hooks/enforce-docs-role-write-scope.ps1` (dependency guard, envelope read through `Get-ClaudeHookEnvelopeValue`, deny JSON at exit 0, injectable seams). Rules:

| Rule | Condition | Decision |
|---|---|---|
| U0 | Payload has no `agent_type`, or `agent_type` is not `ux-brief-facilitator`, `ux-designer`, or `ux-reviewer` | No output (passthrough). |
| U1 | `agent_type` is `ux-reviewer` and the tool is `Bash` | Deny. |
| U2 | `agent_type` is `ux-reviewer`, the tool is `Write`, `Edit`, `MultiEdit`, or `NotebookEdit`, and the normalized target is not under `.dev/ux/<workflow-slug>/review/` | Deny. |
| U3 | Any of the three agents, a file-writing tool, and the target is a file under `.dev/ux/<workflow-slug>/approvals/`, is `artifacts/orchestration/ux-state.json`, or is under the receipt store root | Deny. |
| U4 | `ux-brief-facilitator` or `ux-designer`, the tool is `Bash`, and the command text contains a protected path of U3 as a literal; for the receipt store, the absolute store root or its last two path segments, which covers the `~/` spelling | Deny. |
| U5 | Any other call by the three agents | No output (other hooks decide). |
| U6 | The dependency guard fails to load or a dependency fails | Deny (fail closed), as the docs-role hook does. |

- Deny reasons start with `UX_AGENT_WRITE_SCOPE_BLOCKED: rule <id> - ` followed by the detail.
- Path normalization: a target is converted to a repository-relative, forward-slash path; an absolute path outside the repository root, a path containing a `..` segment, and a `<workflow-slug>` segment that is empty, `.`, or `..` are outside the findings path. Comparison is ordinal and case-sensitive.
- The receipt store root is the value that `Get-UxApprovalReceiptStoreRoot` returns through an injectable profile resolver. The store lies outside the repository, so an absolute target is compared with the store root before the repository-relative step.
- Registration: one hook entry in `.claude/hooks/pretooluse-dispatch.json` in the existing `Write|Edit|MultiEdit|NotebookEdit|Bash` group (appended as the last hook of the group, after `enforce-ux-write-boundary.ps1`, so that existing `source_pointer` values do not shift), with the bundle registry copy and a `claude:hook-registration:` matrix entry. Never registered beside the dispatcher (execution-environment `## Hook Execution Context`).
- Obfuscated Bash commands (variable-held or run-time-built paths) are out of scope for U4, consistent with D14 and decision D18 of the preimplementation gate.
- Codex: no Codex PreToolUse hook reads an agent identity. On Codex the reviewer restriction is policy-only, stated in `ux-review` `## No Approval Authority` and `ux-orchestrate` `## Enforcement Boundaries`; the D11 receipt requirement is the backstop.
- Isolated subagents run `main`'s hook scripts, so this hook is proven by its Pester suite, not by a live subagent run (execution-environment `## Hook Execution Context`).

### Copilot surface

- No `.github/skills`, `.github/agents`, or `.github/prompts` file is created: the generator has no Copilot target, and D3 forbids hand-authored generated surfaces.
- Copilot VS Code and Copilot CLI consume the four skills through the `consumers` of `claude:skill:<name>` and `codex:skill:<name>`. Copilot VS Code consumes the three agents through the `copilot-vscode` consumer of `claude:agent:<name>`.
- Disclosure: Copilot CLI and Copilot cloud do not see the three agents. The `ux-orchestrate` `## Enforcement Boundaries` section states this. Whether a native Copilot entry point is added is decided by the wave-3 child.

## Inputs / Outputs

- Inputs: the source files listed in `## Files`; the upstream contracts in `## Upstream Contract Verification`; synthetic payloads and synthetic receipts in tests.
- Outputs: generated Claude skill and agent files, generated Codex agent files and variants, bundle copies, parity-matrix entries, pack-manifest entries, the Claude hook and its registration, routing-family additions.
- Config keys: `codex_model_policy.generated_agent_families` in `config/orchestration-routing.json` gains `ux-brief-facilitator`, `ux-designer`, `ux-reviewer`. No change to `model_policy`, `preferred_overlay.agents`, `logical_agent_aliases`, or `forced_personas`.
- Backward compatibility: existing agents, skills, hooks, and routing results are unchanged. Adding a group member to the dispatch registry changes no existing `source_pointer`.

## API / CLI Surface

- Claude: `/ux-orchestrate <start|resume|status|revise|select|approve|handoff> <workflow-slug> [args]`.
- Codex: invocation of the `ux-orchestrate` skill in the root session with the operation in the user request.
- Owner approval form (defined by wave 1, cited only): `/ux-approve <gate> <option>`.
- Routing: `resolve_codex_deployment("<agent>", <band>)` and `Resolve-CodexDeployment` return `<agent>-c<n>` for each new family; `resolve_delegation_model` and `Resolve-DelegationModel` return the base table model for each new agent.
- Generation: `pwsh scripts/harness-generation/Invoke-HarnessGeneration.ps1` (write) and `-Check`; `generate_codex_agent_variants.py` in module form (write) and `--check`.

## Data & State

- Run state: `artifacts/orchestration/ux-state.json` (wave-0 schema). The coordinator records four top-level keys there: `complexity_assessments` and `model_routing_receipts` for UX delegations, in the shape of the orchestrator checkpoint; `gate_opened_at`, one instant per gate, the instant at which the gate was last opened; and `uncovered_write_boundary_events`, the uncovered write-boundary paths recorded for the run. The #1326 schema tolerates unknown top-level keys, so no schema or validator changes.
- Durable records: `.dev/ux/<workflow-slug>/` (brief, alternatives, evidence, approval records and manifests under `approvals/`, `corrections.md`, review findings under `review/`, handoff).
- Receipts: outside the workspace (wave 1). The run state and approval record hold only the receipt reference.
- No migration or backfill.

## Upstream Contract Verification

Status on 2027-01-02, from `.dev/active/1328-ux-skills-and-agents/evidence/other/contract-reconciliation.2027-01-02T01-37.md`:

- Merged into `epic/ux-gated-workflow-integration`, with final names: #1326 (ux-run-state-and-approval-manifest), #1329 (ux-visual-evidence-and-design-tools), and #1369 (Penpot adapter changes).
- Not merged: #1327 (ux-approval-capture-and-write-boundaries). Its names are read from its unmerged branch and are confirmed after it merges.

Resolved names:

| Contract | Resolved name | Source |
|---|---|---|
| Run-state artifact | `artifacts/orchestration/ux-state.json`; `validate_orchestration_artifacts.py ux-state <path>`; `scripts/dev_tools/validate_ux_state.py`; `extensions/drm-harness/src/lib/validate/ux-state-core.ts` | #1326, merged |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1`: `New-UxApprovalManifest`, `Get-UxApprovalManifestHash`, `Test-UxApprovalManifestCurrent`, `Get-UxInvalidatedGates`, `Get-UxGateState`, `Read-UxGateState`, `Test-UxGateReadiness`, `Get-UxResumptionReport`, `Test-UxApprovalRecord`, `Get-UxApplicationProfile` | #1326, merged |
| Application profile selection | `.dev/ux/application-profile.json` | #1326, merged |
| Approval record and manifest | `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json` and `<gate>-<sequence>.manifest.json`; fields as listed in `### Skill ux-orchestrate (main-session coordinator)` | #1326, merged |
| Evidence capture | `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | #1329, merged |
| Penpot adapter | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`; runbook `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | #1329 and #1369, merged |
| Preview templates | `.claude/lib/ux-evidence/templates/` | #1329, merged |
| Receipt library | `.claude/lib/ux-approval/UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1`: `Find-UxApprovalReceipt`, `Get-UxApprovalReceiptByHash` and `Get-UxApprovalReceiptLookup` (epic coordinator decision CD-1), `Get-UxApprovalRepositoryKey`, `Get-UxApprovalReceiptStoreRoot` | #1327, read from its unmerged branch |
| Receipt store | normally `<user profile>/.drm-harness/ux-approval`, outside the repository; receipt lifetime 60 minutes | #1327, read from its unmerged branch |
| Owner command | skill `ux-approve`, typed only by the owner; its `## Uncovered Paths` section | #1327, read from its unmerged branch |
| Write-boundary hook | `enforce-ux-write-boundary.ps1`, last hook of the `Write\|Edit\|MultiEdit\|NotebookEdit\|Bash` group; context prefix `UX_WRITE_BOUNDARY_UNCOVERED:` | #1327, read from its unmerged branch |
| Preimplementation gate exemption | `.dev/ux/application-profile.json` and the record and manifest files under `approvals/` only; `git add` and `git commit` are not exempt (CD-2) | #1327, read from its unmerged branch |

CD-1 and CD-2 are decisions of the epic coordinator, not owner approvals.

This child cites the Planned Contract Names of `.dev/epics/ux-gated-workflow/epic.md` as its consumed contracts:

| Contract | Planned name | Owner child | Consumed by |
|---|---|---|---|
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json`, `scripts/dev_tools/validate_ux_state.py`, TypeScript port, MCP type `ux-state` | ux-run-state-and-approval-manifest | `ux-orchestrate` |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1`: manifest build and recompute, staleness check, dependency-tag invalidation, gate-state query, application-profile read | ux-run-state-and-approval-manifest | `ux-orchestrate`, `ux-design` |
| Application profiles | `electron-react-sidecar`, `web-react` with `production_paths`, `preview_paths` | ux-run-state-and-approval-manifest | `ux-orchestrate`, `ux-brief` |
| Durable layout | `.dev/ux/<workflow-slug>/` | ux-run-state-and-approval-manifest | all four skills, the hook |
| Approval record | gate, scope, option, `manifest_sha256`, receipt reference (`receipt_sha256`, session, time), accepted uncertainties, next permitted scope, `depends_on` | ux-run-state-and-approval-manifest | `ux-orchestrate`, the hook (path) |
| Invalidation | dependency-tag invalidation function in `UxWorkflow.psm1` | ux-run-state-and-approval-manifest | `ux-orchestrate` `### Revise` |
| Receipt capture and lookup | `/ux-approve <gate> <option>`, Claude UserPromptSubmit hook, Codex extension of `authorize-root-epic-invocation.ps1`, receipt lookup function, receipt store outside the workspace | ux-approval-capture-and-write-boundaries | `ux-orchestrate` `## Approval Recording`, the hook (store root) |
| Write-boundary hook | one PreToolUse hook for Claude and Codex | ux-approval-capture-and-write-boundaries | `ux-orchestrate` `## Enforcement Boundaries` |
| Evidence capture | headless-Chrome PNG capture producing manifest entries | ux-visual-evidence-and-design-tools | `ux-design`, `ux-designer` Bash entry |
| Penpot adapter | fixture-tested adapter, manifest entries, runbook | ux-visual-evidence-and-design-tools | `ux-design` |
| Preview templates | Storybook story, MSW HTTP handler, IPC or sidecar mock adapter | ux-visual-evidence-and-design-tools | `ux-design` |

Phase 0 procedure (required of the plan):

1. Verify each contract above on `origin/epic/ux-gated-workflow-integration` (`git show` of the named path or symbol).
2. Read every upstream child `spec.md` `## Contract Changes` section on that branch and reconcile each cited name: function names, approval-record subpath, receipt store root, capture command form, and the `ux-state` keys for routing receipts.
3. Record the result in `.dev/active/1328-ux-skills-and-agents/evidence/other/` with each planned name, its resolved name, and its source spec.
4. Record `BLOCKED` for a contract that is absent on the integration branch; no skill text that depends on that contract is written until it is present.

## Contract Changes

None. This child changes no Planned Contract Name. It adds the hook `enforce-ux-agent-write-scope.ps1` and the deny prefix `UX_AGENT_WRITE_SCOPE_BLOCKED:`, which no other child consumes.

Additions, which change no upstream path, schema, or validator:

- The findings folder `.dev/ux/<workflow-slug>/review/` in the record layout of #1326.
- Four top-level keys of `ux-state.json` that the #1326 schema tolerates: `complexity_assessments`, `model_routing_receipts`, `gate_opened_at`, and `uncovered_write_boundary_events`.
- The order in the `Write|Edit|MultiEdit|NotebookEdit|Bash` dispatch group: `enforce-ux-write-boundary.ps1` (#1327) is followed by `enforce-ux-agent-write-scope.ps1`, so the boundary hook is no longer the last hook of its group on Claude. The order assertion of #1327 is updated (see `### Tests`).

## Scope Note for Wave 3

Under DEC-1 this child lists its own new bundled files in the existing pack manifests (Claude `core.json`, Codex `core.json` through the variant generator, Codex `shared.json`) so that the completeness tests pass under fast-mode local final QC. The wave-3 child (ux-engineering-handoff-and-distribution) retains distribution completeness, any separate UX pack, `ux-implementation-handoff`, the Codex-only install test, and any native Copilot entry point. Every new file this child creates:

Skill sources and contracts (authored):

- `.agents/skills/ux-orchestrate/SKILL.md`, `.agents/skills/ux-orchestrate/references/standard.md`
- `.agents/skills/ux-brief/SKILL.md`, `.agents/skills/ux-brief/references/standard.md`
- `.agents/skills/ux-design/SKILL.md`, `.agents/skills/ux-design/references/standard.md`
- `.agents/skills/ux-review/SKILL.md`, `.agents/skills/ux-review/references/standard.md`
- `scripts/harness-generation/sources/skills/ux-orchestrate.substitutions.json` (and a phase-skill substitution file only where a Claude-only key is needed)

Skill targets (generated) and bundle copies:

- `.claude/skills/ux-orchestrate/SKILL.md`, `.claude/skills/ux-brief/SKILL.md`, `.claude/skills/ux-design/SKILL.md`, `.claude/skills/ux-review/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/<skill>/SKILL.md` for the four skills
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<skill>/SKILL.md` and `references/standard.md` for the four skills (copied, byte-equal)

Agent sources (authored):

- `scripts/harness-generation/sources/agents/ux-brief-facilitator.json`, `.md`
- `scripts/harness-generation/sources/agents/ux-designer.json`, `.md`
- `scripts/harness-generation/sources/agents/ux-reviewer.json`, `.md`

Agent targets (generated) and bundle copies:

- `.claude/agents/ux-brief-facilitator.md`, `.claude/agents/ux-designer.md`, `.claude/agents/ux-reviewer.md` and their copies under `extensions/drm-harness/resources/claude-customizations/.claude/agents/`
- `.codex/agents/<agent>.toml` and `.codex/agents/<agent>-c1.toml`, `-c2.toml`, `-c3.toml`, `-c3-elevated.toml`, `-c4.toml` for each of the three agents, and their copies under `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/`

Hook:

- `.claude/hooks/enforce-ux-agent-write-scope.ps1` and `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-agent-write-scope.ps1`

Tests:

- `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1`
- `tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1`

Modified files (not new) that wave 3 should know about: `config/harness-parity-matrix.json`; the three pack manifests above; `.claude/hooks/pretooluse-dispatch.json` and its bundle copy; the routing files in `## Files` (Routing); `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` (owned by #1327).

## Files

Per-surface inventory from research section 1 and section 2.

### Codex and shared skill sources

| File | Origin |
|---|---|
| `.agents/skills/<skill>/SKILL.md` (x4) | authored; frontmatter `name` and `description` only |
| `.agents/skills/<skill>/references/standard.md` (x4) | authored; conforms to `Get-HarnessSkillContractViolation` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<skill>/` (x4) | copied byte-equal |

### Claude

| File | Origin |
|---|---|
| `scripts/harness-generation/sources/skills/ux-orchestrate.substitutions.json` | authored |
| `.claude/skills/<skill>/SKILL.md` (x4) and claude-customizations bundle copies | generated |
| `scripts/harness-generation/sources/agents/<agent>.json` and `.md` (x3) | authored |
| `.claude/agents/<agent>.md` (x3) and bundle copies | generated |
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` and bundle copy | authored |
| `.claude/hooks/pretooluse-dispatch.json` and bundle copy | modified |
| `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | modified (skills, agents, hook) |

### Codex

| File | Origin |
|---|---|
| `.codex/agents/<agent>.toml` (x3) and bundle copies | generated by `Invoke-HarnessGeneration.ps1` |
| `.codex/agents/<agent>-{c1,c2,c3,c3-elevated,c4}.toml` (x3) and bundle copies | generated by `generate_codex_agent_variants.py` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` | rewritten by the variant generator |
| `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/shared.json` | modified (shared skill files) |

### Copilot

| File | Origin |
|---|---|
| none | consumption through matrix `consumers` only |

### Routing

| File | Symbol |
|---|---|
| `config/orchestration-routing.json`, `extensions/drm-harness/resources/config/orchestration-routing.json`, `extensions/drm-harness/resources/claude-customizations/config/orchestration-routing.json` | `codex_model_policy.generated_agent_families` |
| `scripts/dev_tools/resolve_codex_deployment.py` | `GENERATED_AGENT_FAMILIES` |
| `.claude/lib/codex-routing/CodexDeployment.psm1`, `extensions/drm-harness/resources/lib/codex-routing/CodexDeployment.psm1`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/codex-routing/CodexDeployment.psm1` | `$script:GENERATED_AGENT_FAMILIES` |
| `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` | `GENERATED_AGENT_FAMILIES` |
| `scripts/dev_tools/generate_codex_agent_variants.py` | `CORE_FAMILIES` |

### Parity matrix

`config/harness-parity-matrix.json`, sorted ordinally by `id`: `claude:skill:<skill>` (generated, `owner_child` 3) and `codex:skill:<skill>` (shared) for the four skills; `claude:agent:<agent>`, `codex:agent:<agent>`, and `codex:agent:<agent>-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` for the three agents; one `claude:hook-registration:PreToolUse/Write%7CEdit%7CMultiEdit%7CNotebookEdit%7CBash/enforce-ux-agent-write-scope` entry (native, Claude-only, with a note that names the Codex policy-only gap). Entry shapes follow the precedents listed in research section 1.

### Tests

| File | Status |
|---|---|
| `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` | new |
| `tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1` | new |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` | modified (owned by #1327; the Claude order assertion is updated) |
| `tests/scripts/claude-lib/codex-routing/CodexDeployment.Parity.Tests.ps1` | extended (rows for the new families) |
| `tests/scripts/claude-lib/codex-routing/CodexDeployment.GeneratedFamilies.Parity.Tests.ps1` | unchanged; must pass |
| `tests/scripts/dev_tools/test_resolve_codex_deployment.py` | extended |
| `tests/scripts/dev_tools/test_resolve_delegation_model.py` | extended |
| `tests/scripts/dev_tools/test_codex_model_policy_config_parity.py` | unchanged; must pass |
| `tests/scripts/dev_tools/test_generate_codex_agent_variants.py` | unchanged or extended; must pass |
| `extensions/drm-harness/test/lib/validate/orchestrator-state-codex-model-routing.test.ts` | extended |
| Repository gates named in research section 6 (`HarnessParityMatrix.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, the push-down resource, completeness, and dependency-closure tests, `test_claude_rules_frontmatter.py`, `test_scratch_location_contracts.py`, `test_push_down_issue_824_follow_ups.py`, `mcp-tool-name-matchers.Tests.ps1`) | unchanged; must pass |

## Constraints & Risks

- Upstream status: #1326, #1329, and #1369 are merged into the integration branch. #1327 is not merged, and its names may change before it merges; Phase 0 confirms them on the integration branch and records `BLOCKED` when one is absent.
- Generated files are never hand-edited; a conflict in a generated file is resolved by regenerating (D3).
- Synthetic fixtures only; every simulated receipt and approval is labeled as a fixture. Tests verify structure, behavior, and integration, not exact prompt wording. No test creates a temporary file.
- Production-file batch budget: five PowerShell production files (the hook and its bundle copy; `CodexDeployment.psm1` and two bundle copies) exceed the direct-mode cap of three; the run requires the large, preparation, or epic route exemption (execution-environment `## Batch Budget`).
- `jest-extension` is in scope because of the TypeScript port edit; the cadence resolution `evidence/baseline/test-cadence-tier.2026-12-31T01-28.md` includes `pester`, `pytest`, and `jest-extension`.
- Linux hook-suite CI runs on a case-sensitive file system: fixtures use forward-slash relative paths and exact case (execution-environment `## CI-Only Failure Classes`).
- The skill `ux-approve` is delivered by #1327 and is typed only by the owner. This child does not create, edit, or call it; `ux-orchestrate` only instructs the owner to type it.
- The dispatch registry `source_pointer` of existing matrix entries must not shift; the hook is appended to an existing group.

## Open Question

D13 states that the durable records are committed in the consuming repository. This spec defines no commit step, and CD-2 leaves `git add` and `git commit` of those records to the preimplementation gate: they need a ready orchestrator checkpoint or a declared bookkeeping root. The skill states this limit and reports uncommitted records. Whether the coordinator gets a commit operation, or the epic ships a default, is a scope decision for the epic and is not decided here.

This question does not block execution of this child.

## Implementation Strategy

- Author the four skills once under `.agents/skills/` with conforming `references/standard.md`; add the Claude substitution file for `ux-orchestrate`; run the generator; copy the `.agents` files into the Codex bundle.
- Author the three agent sources (JSON plus sectioned Markdown); add the three families to every routing authority in one task; run `Invoke-HarnessGeneration.ps1`, then `generate_codex_agent_variants.py` in write mode, then both checks.
- Author the hook with one function per rule and injectable seams; register it; copy to the bundle.
- Add parity-matrix entries and pack-manifest entries.
- No new dependency. No telemetry. No feature flag.

## Acceptance Criteria

UX-01 (primary owner) and coordinator operations:

- [ ] `ux-orchestrate` source and every generated copy contain `## Operations` with the subsections `### Start`, `### Resume`, `### Status`, `### Revise`, `### Select`, `### Approve`, and `### Handoff Request`, verified by a heading-structure test over `.agents/skills/ux-orchestrate/SKILL.md`, `.claude/skills/ux-orchestrate/SKILL.md`, and both bundle copies.
- [ ] The Claude copy of `ux-orchestrate` has frontmatter `argument-hint` and an `## Invocation Argument` section containing `$ARGUMENTS`, and has no `context` key and no `agent` key; the `.agents` source frontmatter has exactly the keys `name` and `description`. Verified by a frontmatter parse test.
- [ ] `ux-orchestrate` `## Gate Order` contains a table whose gate rows are G1, G2, G3, G4 in that order, and the section states that a gate is presented only when every earlier gate is approved and not stale and that an approval is recorded only for the current pending gate. Verified by a table-order test.
- [ ] `ux-orchestrate` `## Gate Presentation` contains the labeled items `Review material:`, `Recommendation:`, `Tradeoffs:`, `Uncertainties:`, and `Next permitted scope:` in that order, and names the gate-specific review material of G1, G2, G3, and G4. Verified by a label-order test.
- [ ] `ux-orchestrate` `## Approval Recording` contains the labeled conditions `Gate match:`, `Option match:`, `Scope match:`, `Unexpired:`, and `Manifest hash match:`, names the wave-1 receipt lookup function by its reconciled name, and lists the approval-record fields of the wave-0 contract. Verified by a label test and a cross-reference test.
- [ ] `ux-orchestrate` `## Not Consent` lists agent recommendation, planning directive, owner-directive block, validator success, hash existence, approval of a different candidate, and reviewer output. Verified by a label test.
- [ ] `### Handoff Request` states the preconditions (G4 approved, not stale, no unresolved blocking finding) and that the operation reports `ux-implementation-handoff` as unavailable until that skill exists. Verified by a cross-reference test that accepts the name because it is listed in the epic Planned Contract Names.
- [ ] `ux-brief` contains `## Application Audit`, `## Interview Batches`, `## Fact and Assumption Labels`, `## Brief Content`, `## No Invented Findings`, and `## Readiness for G1`, and `## Brief Content` contains a table with the ten areas of handoff section 3. Verified by heading and table-row tests.
- [ ] Every cited skill, agent, and repository path in the four skills resolves to an existing file or to a name in the epic Planned Contract Names table (data-driven list in the test).

Skill side of UX-03, UX-04, UX-10, UX-15:

- [ ] UX-03: `ux-design` contains `## Structural Alternatives`, `## Visual Alternatives`, and `## Visual Evidence`; `## Visual Evidence` cites the wave-1 capture command and states that prose is not visual evidence. Verified by heading and cross-reference tests.
- [ ] UX-04: `ux-design` contains `## Revised and Combined Candidates`, which states that the candidate is rendered and captured before it is presented and that a previous approval does not transfer; `ux-orchestrate` `## Approval Recording` requires the manifest hash match. Verified by heading and label tests.
- [ ] UX-10: `ux-orchestrate` contains `## Readiness`, and `ux-review` contains `## Blocking Findings and Readiness`; both state the next required action when material is missing or a blocking finding is unresolved. Verified by heading tests.
- [ ] UX-15: `ux-orchestrate` `### Start` and `ux-design` `## Shared Visual Foundation Reuse` reference the shared foundation by approval reference and `depends_on` tags and require review of new workflow-specific decisions. Verified by heading and cross-reference tests.
- [ ] `ux-review` contains `## Review Independence`, `## Findings`, `## Blocking Findings and Readiness`, `## Correction Materiality`, and `## No Approval Authority`, and `## Findings` names the fields artifact, severity, evidence, and disposition and the path `.dev/ux/<workflow-slug>/review/`. Verified by heading and label tests.
- [ ] `ux-design` contains `## State and Interaction Coverage` naming the states default, loading, empty, success, error, cancellation, recovery, and unavailable-service. Verified by a label test.

Agents and model routing:

- [ ] `.claude/agents/ux-brief-facilitator.md`, `.claude/agents/ux-designer.md`, and `.claude/agents/ux-reviewer.md` exist, each preloads exactly its phase skill (`ux-brief`, `ux-design`, `ux-review`), and each declares `memory: project` and no `context` key. Verified by a frontmatter parse test and by `test_claude_rules_frontmatter.py` preload resolution.
- [ ] `ux-reviewer` `tools` contains no `Bash`, `Edit`, `MultiEdit`, `NotebookEdit`, or MCP entry, and exactly one `Write(...)` entry whose pattern lies under `.dev/ux/`; `ux-brief-facilitator` `tools` contains no `Bash`. Verified by a frontmatter parse test.
- [ ] `.codex/agents/<agent>.toml` exists for the three agents with the C3 model pair inserted by the generator, and the variants `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` exist for each; `generate_codex_agent_variants.py --check` exits 0.
- [ ] `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` are members of `codex_model_policy.generated_agent_families` in all three routing-config copies, `GENERATED_AGENT_FAMILIES` in Python and TypeScript, and `$script:GENERATED_AGENT_FAMILIES` in all three `CodexDeployment.psm1` copies; `test_codex_model_policy_config_parity.py` and `CodexDeployment.GeneratedFamilies.Parity.Tests.ps1` pass.
- [ ] `resolve_codex_deployment` and `Resolve-CodexDeployment` return `<agent>-c<n>` for each new family at each band, and the TypeScript validator accepts a routing receipt naming each new family. Verified by extended Python, Pester, and Jest tests.
- [ ] `resolve_delegation_model` returns the base table model for each new agent under each `fable_policy`, and no new agent is added to `preferred_overlay.agents` or to `Get-ModelRoutingGatedAgent`. Verified by an extended Python test and a configuration assertion.
- [ ] `ux-orchestrate` `## Model Routing` cites `## Model Selection` of the `orchestrate` skill for Claude and `codex-model-routing` for Codex. Verified by a cross-reference test.

Reviewer approval prohibition and write-scope hook (DEC-2):

- [ ] `enforce-ux-agent-write-scope.ps1` emits no output for a payload without `agent_type` and for a non-UX `agent_type` (U0). Verified by Pester with in-memory synthetic payloads.
- [ ] The hook denies `ux-reviewer` Bash (U1) and denies `ux-reviewer` Write, Edit, MultiEdit, and NotebookEdit to a target outside `.dev/ux/<workflow-slug>/review/`, including a `..` segment, an empty or dot slug, and an absolute path outside the repository (U2); it allows a `ux-reviewer` Write inside the findings path. Verified by Pester.
- [ ] The hook denies each of the three agents a file write to the approval-record path, `artifacts/orchestration/ux-state.json`, and the receipt store root (U3), and denies `ux-brief-facilitator` and `ux-designer` a Bash command whose text contains one of those paths (U4). Verified by Pester.
- [ ] Every deny reason starts with `UX_AGENT_WRITE_SCOPE_BLOCKED: rule <id> - `, and a dependency-load failure denies (U6). Verified by Pester.
- [ ] The hook reaches at least 85% line coverage, and `Invoke-PoshQCLeakScan` reports no leak from its tests.
- [ ] The hook is registered once in `.claude/hooks/pretooluse-dispatch.json` in the `Write|Edit|MultiEdit|NotebookEdit|Bash` group, the bundle registry copy is equal, no existing matrix `source_pointer` changes, and `mcp-tool-name-matchers.Tests.ps1` passes.
- [ ] `ux-review` `## No Approval Authority` and `ux-orchestrate` `## Enforcement Boundaries` state that the Codex reviewer restriction is policy-only with the D11 receipt as the backstop, that `Write(<path>)` is not a mechanical boundary, and that Copilot CLI and Copilot cloud do not see the three agents. Verified by heading and label tests.

Generation, parity, and distribution:

- [ ] `Invoke-HarnessGeneration.ps1 -Check` reports no drift, missing, or extra file, and `HarnessGeneration.RepoGate.Tests.ps1` passes.
- [ ] `config/harness-parity-matrix.json` contains the skill, agent, variant, and hook-registration entries listed in `## Files`, sorted ordinally, and `HarnessParityMatrix.RepoGate.Tests.ps1` passes, including the skill-contract check of the four `references/standard.md` files.
- [ ] The push-down resource tests, both pack-manifest completeness tests (Python and TypeScript), and the dependency-closure test pass with this child's files listed in Claude `core.json`, Codex `core.json`, and Codex `shared.json` (DEC-1).
- [ ] `test_scratch_location_contracts.py` and `test_push_down_issue_824_follow_ups.py` pass over the new skill and agent files.
- [ ] spec.md contains `## Scope Note for Wave 3` listing every new file of this child.

Phase 0 and CI:

- [ ] A Phase 0 evidence file under `evidence/other/` records each Planned Contract Name with its resolved name on `origin/epic/ux-gated-workflow-integration` and its source spec, or `BLOCKED`.
- [ ] Local final QC passes for `pester`, `pytest`, and `jest-extension` at the cadence recorded in `evidence/baseline/test-cadence-tier.2026-12-31T01-28.md`, with formatting, linting, and type checking clean.
- [ ] `poshqc / PowerShell hook suites (Linux)` passes for `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` on the integration branch (pending integration CI).
- [ ] `drm-harness-extension-tests` passes on `ubuntu-latest` and `windows-latest` with the TypeScript routing change (pending integration CI).
- [ ] `CI Required Gate` is green on the integration pull request into `main` that contains this child (pending integration CI).

## Non-Goals

- The skill `ux-implementation-handoff` and the handoff writer (wave 3).
- Distribution completeness beyond this child's own pack-manifest entries, any separate UX pack, the Codex-only install test (UX-16), and the end-to-end UX-01 to UX-16 suite (wave 3).
- Any native `.github/agents`, `.github/prompts`, or `.github/skills` file.
- The `ux-state` schema and validators, the approval manifest, invalidation, and application profiles (wave 0).
- Receipt capture, the `/ux-approve` command, the receipt store, and the write-boundary hook (wave 1).
- Evidence capture, the Penpot adapter, and preview templates (wave 1).
- A Codex PreToolUse hook keyed on agent identity, or a Codex permissions profile for `ux-reviewer`.
- Adding the three agents to `preferred_overlay.agents` or to the model-routing receipt gate.
- Agent-scoped SubagentStop hooks for the three agents.
- Product-specific UX discovery; cryptographic authentication of approvals.

## Definition of Done

- [ ] Acceptance criteria mapped to plan tasks and tests.
- [ ] Phase 0 upstream contract verification recorded.
- [ ] Generator and variant-generator checks clean.
- [ ] Toolchain loop clean for PowerShell, Python, and TypeScript in scope.
- [ ] CI-dependent criteria recorded as pending integration CI.

## Seeded Test Conditions (from potential)

- [ ] Contract tests over the generated skill and agent files on each surface.
- [ ] Routing configuration and model-routing resolution for the three agents.
- [ ] Reviewer tool restrictions (no approval-recording capability).
