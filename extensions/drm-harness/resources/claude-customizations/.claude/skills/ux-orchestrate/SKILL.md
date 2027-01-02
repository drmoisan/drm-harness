---
name: ux-orchestrate
description: Coordinate a gated UX workflow from the root session - start, resume, status, revise, select, approve, and handoff operations over the gates G1 brief, G2 structure, G3 visual direction, and G4 interaction and readiness, with owner-typed approvals bound to hashed review material.
argument-hint: "[start|resume|status|revise|select|approve|handoff] [workflow-slug] [args]"
---

# UX Orchestrate

This skill coordinates one UX run through four gates. The coordinator delegates the brief, the design, and the review to three agents, presents each gate to the owner, and records an approval only from a receipt that the owner created by typing a command.

The run has two stores:

- Run state: `artifacts/orchestration/ux-state.json`. It is disposable, and only the coordinator writes it.
- Durable records: `.dev/ux/<workflow-slug>/`, which holds the brief, the alternatives, the evidence, `approvals/`, `corrections.md`, and `review/`.

## Invocation Argument

A user invocation has the form `/ux-orchestrate <operation> <workflow-slug> [args]`. The arguments of this invocation are:

$ARGUMENTS

The operation `handoff` is `### Handoff Request`. The argument `approve` asks for `### Approve`; it is not an approval.

## Operations

- Root session: run this skill in the main session and delegate from there, because a subagent cannot relay questions to the owner. Read the operation, the workflow slug, and the remaining arguments from `## Invocation Argument`, or from the user request when the skill was not called with arguments. When neither names an operation, perform `### Status` if a run exists, and otherwise ask which workflow to start.

### Start

Start creates a run for one workflow slug (lowercase letters and digits in words that single hyphens separate). When `artifacts/orchestration/ux-state.json` already describes an unfinished run, report that run and do not replace it without an instruction from the owner.

- Application profile: read the selection with `Get-UxApplicationProfile` from `.dev/ux/application-profile.json`. The shipped profiles are `electron-react-sidecar` and `web-react`. There is no default profile. On a refusal such as `PROFILE_NOT_SELECTED`, report the returned `NextAction`, ask the owner to choose, and write the chosen profile as `{ "schema_version": 1, "profile_id": "<profile>" }`. Do this before you create the run state, because the write boundary denies writes in the worktree while a run is active and its profile is unreadable.
- Repository value: set `repository` in the run state to the value that `Get-UxApprovalRepositoryKey` returns for the worktree root. The value depends on the absolute path of that root, so a run stays in the checkout in which it started. Any other value makes every receipt lookup fail.
- Run state: write the file below with the values of the run, and keep the further keys that this skill names beside them. The functions of `UxWorkflow.psm1` read this file. `New-UxApprovalManifest` and the other functions return values and write no file.
- Audit and interview: delegate the application audit and the interview to `ux-brief-facilitator`, which works under the `ux-brief` skill, and relay each question batch between that agent and the owner.
- Shared foundation reference: when the owner names an approved shared visual foundation of another workflow in the same repository, record it as a `reuses` entry with `workflow_slug`, `gate`, `approval_record_path`, and `manifest_sha256`, and record which gates use it with their `depends_on` tags. Keep it in the run state, and put the `reuses` entry and the tags into each approval record that relies on it.
- Staleness check: call `Test-UxApprovalManifestCurrent` with the manifest beside the referenced record and the recorded `manifest_sha256`. When `Current` is false, report the reason codes and do not reuse the foundation. Repeat the check before each approval that relies on it.
- Not copied: never copy the approval record or its manifest into the new run. A decision that the foundation does not cover goes through its own gate.

```json
{
  "schema_version": 1,
  "artifact_type": "ux-state",
  "workflow_slug": "<workflow-slug>",
  "repository": "<repository key>",
  "profile_id": "<profile>",
  "record_root": ".dev/ux/<workflow-slug>/",
  "stage": "audit_discovery",
  "gates": {
    "G1": { "status": "not_started", "approval_record_path": null, "manifest_sha256": null, "depends_on": [] },
    "G2": { "status": "not_started", "approval_record_path": null, "manifest_sha256": null, "depends_on": ["gate:G1"] },
    "G3": { "status": "not_started", "approval_record_path": null, "manifest_sha256": null, "depends_on": ["gate:G2"] },
    "G4": { "status": "not_started", "approval_record_path": null, "manifest_sha256": null, "depends_on": ["gate:G3"] }
  },
  "pending_decision": null,
  "blocked_reason": "none",
  "blocker_detail": null,
  "remaining_questions": [],
  "target_refs": [],
  "blocking_findings": [],
  "next_action": "Delegate the application audit to ux-brief-facilitator.",
  "last_updated": "<UTC instant, YYYY-MM-DDThh:mm:ssZ>"
}
```

### Resume

Resume rereads `artifacts/orchestration/ux-state.json` and the evidence it names. It never continues from memory of an earlier session.

- Resumption report: call `Get-UxResumptionReport` with the scriptblock of `Get-UxApprovalReceiptLookup` as `-ReceiptLookup`. A thrown `STATE_MISSING` means that no run exists, and a thrown `STATE_MALFORMED` means that the file must be corrected first.
- Artifacts exist: report every path in `MissingPaths`.
- Manifest hash recomputed: for each approved gate, the report recomputes the manifest hash, as `Get-UxApprovalManifestHash` does, and compares it with the recorded `manifest_sha256`. Report every path in `ChangedPaths`.
- Stale approvals reported: report each gate in `StaleGates`, which the report finds with `Test-UxApprovalManifestCurrent`, and each entry of `Decisions` whose `Valid` is false, with its `ReasonCode`. Set the status of each of these gates to `stale`, and reopen the gates that depend on them as `### Revise` states, before any other work.
- Owner decision wait: the blocker classification `waiting_for_human` means that the run waits for the owner. Present the pending decision again. It is not an error.
- Execution failure: the classification `technical_failure` means that a step failed. Report the blocker detail and repair the step. The classification `external_dependency` means that a tool or service is unavailable. Do not ask the owner for a design decision in either case.

### Status

Report these items, in this order, and change nothing:

- Current gate: the first gate that is not approved, with the stage of the run.
- Gate states: the status of `G1`, `G2`, `G3`, and `G4`, read with `Read-UxGateState`.
- Pending decision or blocker: the pending decision with its options, or the blocked reason with its classification and detail.
- Next required action: the `next_action` of the run state.
- Uncovered write-boundary paths: each entry of `uncovered_write_boundary_events`. The write boundary (D14) cannot judge every write, and it then adds a context text that starts with `UX_WRITE_BOUNDARY_UNCOVERED:` to the tool call. Record each such text when it appears, in this session or in the return of an agent, as one entry with the time, the gate, the tool, and the text.

### Revise

Revise applies a requested change to a decision. Write the change into the durable record first, and then call `Get-UxInvalidatedGates` with every approval record of the workflow, the changed input tags without the `input:` prefix, and the changed repository-relative paths. The function applies the dependency-tag rule (D15) and modifies no file.

- Tagged input change: for each gate in `StaleApprovals`, set the status to `stale`; for each other gate in `ReopenedGates`, set it to `reopened`. A reopened gate also reopens the downstream gates that depend on it. Clear the pending decision, move the stage back to that of the earliest reopened gate, and present the reopened gates again in gate order. An earlier approval record stays in place and is never edited.
- Other change: each entry of `Corrections` reopens nothing. Record it in `.dev/ux/<workflow-slug>/corrections.md` with its time and its source, and delegate `ux-reviewer` to state its materiality under `## Correction Materiality` of the `ux-review` skill. When the reviewer states that it is material, tell the owner which gate it affects, and reopen that gate and the later gates when the owner confirms the change.

### Select

Select applies to G2 and G3 only. G1 and G4 each present one candidate.

- Candidate for approval: record the option that the owner chose among the presented alternatives as the candidate of the gate. When the owner asks for a revision or a combination, delegate `ux-designer` to render and capture that candidate, give it a new option identifier, and present the gate again with the new material.
- Selection is not approval: a selection records no approval and permits no further work. Ask the owner to type the approval command of `## Approval Recording` for the selected option.

### Approve

Approve records an approval only under `## Approval Recording`. The request to approve, in any wording, is not itself an approval.

### Handoff Request

A handoff is permitted only when every condition holds:

- G4 approved: the status of G4 and of every earlier gate is `approved`.
- Not stale: a new resumption report lists no stale gate and no decision whose `Valid` is false.
- No unresolved blocking finding: no entry of `blocking_findings` has the disposition `open`.

Report the first condition that fails, with the next required action. When every condition holds:

- Handoff skill: continue with the skill `ux-implementation-handoff`. It runs the handoff writer, which checks the conditions again and writes the handoff, and it names the steps that follow.
- No engineering run: this skill starts no engineering run. G4 stays approved.

## Gate Order

| Gate | Decision | Stage | Phase skill and agent | Next permitted scope |
| --- | --- | --- | --- | --- |
| G1 | Brief | `audit_discovery` | `ux-brief`, `ux-brief-facilitator` | `none` |
| G2 | Structure | `structure` | `ux-design`, `ux-designer` | `none` |
| G3 | Visual direction | `visual` | `ux-design`, `ux-designer` | `preview` |
| G4 | Interaction and readiness | `interaction` | `ux-design`, `ux-designer`; then `ux-review`, `ux-reviewer` | `production` |

- Presentation rule: present a gate for approval only when every earlier gate is approved and not stale.
- Recording rule: record an approval only for the current pending gate.
- Gate opened: each time you present a gate, for the first time, after a reopening, or with changed material, set `gate_opened_at` for that gate in the run state to the current UTC instant, before you ask for the decision. A receipt that is older than this instant was typed for other material and does not count. Set the gate status to `in_review`, and set `pending_decision` to the gate, the question, and the option identifiers, with `blocked_reason` `human_decision_required`.

## Gate Presentation

Present the following items in this order:

- Review material: build the manifest with `New-UxApprovalManifest` from every evidence file of the gate. Write its `Text` unchanged to `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.manifest.json`, where the sequence is one more than the highest sequence of any record or manifest of that gate. Confirm that `Get-UxApprovalManifestHash` of the file equals the returned `Sha256`, and store that value as the `manifest_sha256` of the gate. List each artifact path with its SHA-256 from the manifest.
- Recommendation: state the agent recommendation and label it as a recommendation. It is not consent (see `## Not Consent`).
- Tradeoffs: state the meaningful tradeoffs between the options.
- Uncertainties: state what is unresolved, and keep these kinds apart:
  - Fact: an observation with its source.
  - Assumption: a statement that the design relies on and that nothing has verified.
  - Missing evidence: research, a test, or an artifact that does not exist.
- Next permitted scope: state the work that the approval permits, from the last column of `## Gate Order`. The write boundaries follow `## Shared Design` of the ux-gated-workflow epic (#1325): no preview or production path before G3, preview paths only after G3, and production paths after G4.

The review material depends on the gate:

- G1 material: the brief under `## Brief Content` of the `ux-brief` skill, with current-state findings, priority tasks, scope, constraints, success criteria, preserved behavior, and open questions.
- G2 material: the information architecture, the navigation, the principal flows, and the low-fidelity layouts of two or three alternatives under `## Structural Alternatives` of the `ux-design` skill, as rendered evidence under its `## Visual Evidence`.
- G3 material: representative screens on the selected structure under `## Visual Alternatives` of the `ux-design` skill, at the window sizes of the application profile, as rendered evidence under its `## Visual Evidence`.
- G4 material: the state and transition specification under `## State and Interaction Coverage` of the `ux-design` skill, a bounded preview where one is needed, and the findings of `ux-reviewer`.
  - Resolved or dispositioned: every finding of `ux-reviewer` is resolved or has an explicit disposition.

## Readiness

- Readiness check: before you present a gate, call `Test-UxGateReadiness` with the run state, the gate, and the manifest path. For G3 and G4 also pass the `Profile` value of `Get-UxApplicationProfile` as `-Profile`. Claim readiness only when `Ready` is true. Otherwise report every entry of `ReasonCodes` with the returned `NextAction`.
- Missing material: required review material is absent, so the gate is not ready.
- Hash mismatch: a file differs from its manifest hash, so the gate is not ready. Build a new manifest from the current material and present the gate again.
- Unresolved blocking finding: an entry of `blocking_findings` for the gate has the disposition `open`, so the gate is not ready. Record each blocking finding of `ux-reviewer` there with its `id`, `gate`, and `disposition` (`open`, `resolved`, or `accepted`). Only the owner accepts a finding.
- Next required action: in each of these cases, state what must happen next and who must do it, and store it as the `next_action` of the run state. Do not ask for an approval.

The function checks the files that the manifest lists. It cannot know that a required artifact was left out of the manifest, so compare the manifest with the material list of the gate under `## Gate Presentation` first.

## Approval Recording

Record an approval only after you consume a receipt that meets every condition:

- Gate match: the gate of the receipt is the current pending gate.
- Option match: the option of the receipt is the selected option.
- Scope match: the repository and the workflow of the receipt are those of the run.
- Unexpired: the receipt is at most 60 minutes old.
- Manifest hash match: the manifest hash, computed again now, equals the `manifest_sha256` that was presented at the gate, and `Test-UxApprovalManifestCurrent` reports `Current` as true for it.
- Not replayed: the receipt was created at or after the `gate_opened_at` instant of the gate, passed as `-NotBefore`, and its hash is in no existing approval record. Pass the hashes of all approval records of the workflow as `-UsedReceiptSha256`.

Then record in this order, and stop at the first step that fails:

- Found only: call `Find-UxApprovalReceipt`. Only the status `Found` continues. The statuses `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, and `Replayed` record nothing.
- Receipt reference only: pass the `receipt_sha256` and the `session_id` of the found receipt to `Get-UxApprovalReceiptByHash`, and take the receipt reference from its result. The run state and the record hold this reference and no other receipt content.
- Record path: the record is `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json`, beside `<gate>-<sequence>.manifest.json`, with the sequence of the manifest that was presented. A later approval of the same gate takes the next sequence. Never overwrite or edit an existing record.
- Record check: before you write the record, call `Test-UxApprovalRecord` with `-AtRecordTime` and with the scriptblock of `Get-UxApprovalReceiptLookup` as `-ReceiptLookup`. Write the record only when `Valid` is true.
- Record fields: write a JSON object with these fields:
  - `schema_version`: the number 1.
  - `gate` and `option`: the approved gate and option.
  - `scope.repository` and `scope.workflow_slug`: the `repository` and `workflow_slug` values of the run state.
  - `candidate_lineage`: optional; the identifiers of the earlier candidates that this option revises or combines.
  - `manifest_sha256`: the hash of the presented manifest.
  - `receipt.receipt_sha256`, `receipt.session`, `receipt.recorded_at`, and `receipt.expires_at`: the values that the previous steps returned, unchanged.
  - `approved_at`: the `recorded_at` instant of the receipt.
  - `accepted_uncertainties`: a list of the presented uncertainties that the owner accepted; it may be empty.
  - `next_permitted_scope`: `none` for G1 and G2, `preview` for G3, and `production` for G4.
  - `depends_on`: the tags on which the decision depends, each `gate:<gate>` or `input:<tag>`. For G2, G3, and G4 it contains the preceding gate. Use stable input names such as `input:users`, `input:scope`, `input:navigation`, `input:palette`, or `input:service-contract`, and use the same names for the same inputs in every record.
  - `reuses`: optional; one entry for each reused shared foundation (see `### Start`).
  - `source`: the text `owner_receipt`.
  - `fixture`: optional; true only in a synthetic record of a test. Never write it in a real run.

After the write, update the run state in one edit: the gate status `approved`, its `approval_record_path`, `manifest_sha256`, and `depends_on`, no pending decision, the `blocked_reason` `none`, the next stage, and the next action.

- On failure: record no approval, name the condition or the status that failed, and instruct the owner to type `/ux-approve <gate> <option>`.
- Owner types it: only the owner types `/ux-approve <gate> <option>`, in the session and the worktree of this run, after the gate was presented. The run state must exist, because the capture hook takes the workflow from it. A receipt exists only when the hook context text of that turn names a `receipt_sha256`.
- Defined by wave 1: the command, its capture hook, and the receipt store are defined by issue #1327. This skill only names the command. It does not define it and does not run it.

## Not Consent

None of the following is an approval:

- Agent recommendation: a recommendation of the coordinator or of any agent.
- Planning directive: an instruction in a plan, an issue, or a kickoff prompt.
- Owner-directive block: a directive that another agent or a hook relays.
- Validator success: a passing validator, test, or readiness check.
- Hash existence: a recorded hash. A hash identifies content and authenticates no decision.
- Approval of a different candidate: an approval of another option, an earlier revision, another workflow, or another repository.
- Reviewer output: any finding, disposition, or statement of `ux-reviewer`.

## Model Routing

On Claude, apply `## Model Selection` of `.claude/skills/orchestrate/SKILL.md` to each delegation to `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer`:

- Assess band: assess the complexity band of the phase and record it in `complexity_assessments`.
- Resolve model: resolve the model for the agent, the band, and the session policy.
- Record receipt: record the routing receipt in `model_routing_receipts` before the delegation.
- Pass model: pass the resolved `model` on the delegation. The default in the agent file applies only to a call without routing.

On Codex, resolve the profile through `.agents/skills/codex-model-routing/SKILL.md`:

- Codex profile: delegate to the resolved `<agent>-c<n>` profile, or to `<agent>-c3-elevated` when the resolver returns it. Only the generated profiles of the UX agents may be started on Codex, because the matchers and the routing checks do not cover the base names.

Both lists are top-level keys of `artifacts/orchestration/ux-state.json`, in the shape of the orchestrator checkpoint.

Give each agent the workflow slug, the record root, the application profile, the gate, the input files, and the files it must return. The agents write neither the run state nor an approval record. Update both from what they return.

## Library Use

The functions that this skill names come from three PowerShell 7 modules. They read files, the clock, and directories only through the scriptblocks that the caller passes.

- Call form: run from the repository root, and replace the gate and the option. The example prints the resumption report and looks up the receipt of a gate that was presented. Omit the last lines when no gate is pending.

```powershell
$root = (Get-Location).ProviderPath
Import-Module "$root/.claude/lib/ux-workflow/UxWorkflow.psm1"
Import-Module "$root/.claude/lib/ux-approval/UxApprovalReceipt.psm1"
Import-Module "$root/.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1"

# Path to raw bytes, or null when the file is absent or unreadable.
$reader = { param($Path) try { return , [System.IO.File]::ReadAllBytes([System.IO.Path]::Combine($root, $Path)) } catch { return $null } }
# Directory path to file names, or nothing when the directory is absent.
$lister = { param($Path) if ([System.IO.Directory]::Exists($Path)) { [System.IO.Directory]::GetFiles($Path) | ForEach-Object { [System.IO.Path]::GetFileName($_) } } }
$clock = { [datetime]::UtcNow }
$readJson = { param($Path) [System.Text.Encoding]::UTF8.GetString((& $reader $Path)) | ConvertFrom-Json -AsHashtable -DateKind String }

$statePath = "artifacts/orchestration/ux-state.json"
$state = & $readJson $statePath
$slug = $state["workflow_slug"]
$lookup = Get-UxApprovalReceiptLookup -RepositoryRoot $root -Repository $state["repository"] -WorkflowSlug $slug -ByteReader $reader
Get-UxResumptionReport -StatePath $statePath -ByteReader $reader -Clock $clock -ReceiptLookup $lookup | ConvertTo-Json -Depth 6

$gate = "G2"
$option = "option-b"
$records = @(& $lister "$root/.dev/ux/$slug/approvals" | Where-Object { $_ -cmatch "^G[1-4]-[0-9]+[.]json$" } | ForEach-Object { & $readJson ".dev/ux/$slug/approvals/$_" })
$used = [string[]] @($records | ForEach-Object { $_["receipt"]["receipt_sha256"] })
$opened = [datetimeoffset]::Parse($state["gate_opened_at"][$gate]).UtcDateTime
Find-UxApprovalReceipt -Gate $gate -Option $option -RepositoryRoot $root -Workflow $slug -Now (& $clock) -NotBefore $opened -UsedReceiptSha256 $used -ByteReader $reader -DirectoryLister $lister | ConvertTo-Json -Depth 4
```

- Bash form: pass the whole text as one single-quoted argument of `pwsh -NoProfile -Command`, with no output redirection. The text therefore holds no single quote. Take results from the standard output and write files with a file tool, because the write boundary denies a command text that it cannot resolve when that text also holds an output operator. This refusal holds until all four gates are approved.
- Claude libraries: `.claude/lib/ux-workflow/` and `.claude/lib/ux-approval/`.
- Codex libraries: `.codex/lib/ux-workflow/` and `.codex/lib/ux-approval/`. On Codex, use these folders in the call form.
- No command-line entry: no script runs these functions directly. Import the modules, as the call form shows.
- Uncovered write-boundary paths: while a run is active, each library call, capture call, and adapter call through a shell returns the context text `UX_WRITE_BOUNDARY_UNCOVERED:`. This is expected and is not a denial. Record it (see `### Status`).

## Enforcement Boundaries

Mechanical controls:

- Write boundary: `enforce-ux-write-boundary.ps1` (Claude and Codex, D14) denies a write to a declared preview path before G3 is approved and to a declared production path before G4 is approved. It reads the gate states from `artifacts/orchestration/ux-state.json`, so a wrong gate state opens or closes it wrongly.
- Agent write scope: `enforce-ux-agent-write-scope.ps1` (Claude only) denies the three agents writes to approval records, to the run state, and to the receipt store, and limits `ux-reviewer` to its findings folder.
- Receipt requirement: an approval needs a receipt that a prompt hook wrote from the typed message of the owner (D11). This prevents an agent from fabricating an approval by assertion. It is not cryptographic authentication, and a process that writes the receipt store directly is not prevented.

Policy and limits:

- Codex reviewer restriction: on Codex, no hook reads the identity of an agent, so the restriction of `ux-reviewer` is policy only.
- D11 backstop: the receipt requirement holds on both runtimes, so a reviewer that exceeds its role on Codex still cannot produce a receipt by asserting an approval.
- Write(<path>) is not mechanical: a `Write(<path>)` entry in the `tools` list of an agent states an intent. It does not limit the tool to that path. On Claude, the hook is the control.
- Copilot CLI and cloud: neither sees the three agents. On those surfaces, report that the delegation is unavailable and do not perform the work of the independent reviewer in the same context. No Copilot surface runs the hooks.
- Staging limit: this skill has no commit operation. The files under `.dev/ux/` are durable records that belong in version control, but the preimplementation gate treats `git add` and `git commit` of them as implementation commands, which need a ready orchestrator checkpoint or a declared bookkeeping root. Report the uncommitted records at the end of each operation that wrote one.
- Preview and production code: the preimplementation gate also applies to preview and production code, in addition to the write boundary. It treats a script, YAML, or `.json` file under `.dev/ux/` as an implementation write too, except `.dev/ux/application-profile.json`, the records and manifests under `approvals/`, and `handoff/handoff-input.json` of a workflow. Keep scripts and styles inside the HTML file of an alternative.
- Uncovered paths: the write boundary does not judge the following, which the section `## Uncovered Paths` of the `ux-approve` skill also lists:
  - Shell targets not visible in command text: variables, substitutions, and shell-expanded globs outside modelled commands.
  - Script files, interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply`, package scripts, and formatters with a write option.
  - Tools outside the hook surface: MCP tools that write files, subprocesses of allowed commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.

## Upstream Contracts

- Run state: artifact type `ux-state`, `artifacts/orchestration/ux-state.json`.
- Workflow library: `UxWorkflow.psm1` with `New-UxApprovalManifest`, `Get-UxApprovalManifestHash`, `Test-UxApprovalManifestCurrent`, `Test-UxApprovalRecord`, `Get-UxInvalidatedGates`, `Get-UxGateState`, `Read-UxGateState`, `Test-UxGateReadiness`, `Get-UxResumptionReport`, and `Get-UxApplicationProfile`.
- Application profiles: `electron-react-sidecar` and `web-react`, each with `production_paths` and `preview_paths`, selected in `.dev/ux/application-profile.json`.
- Durable layout: `.dev/ux/<workflow-slug>/`, with `approvals/<gate>-<sequence>.json` and `approvals/<gate>-<sequence>.manifest.json`.
- Receipt library: `UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1` with `Find-UxApprovalReceipt`, `Get-UxApprovalReceiptByHash`, `Get-UxApprovalReceiptLookup`, `Get-UxApprovalRepositoryKey`, and `Get-UxApprovalReceiptStoreRoot`.
- Owner command: `/ux-approve <gate> <option>`.
- Write boundary: `enforce-ux-write-boundary.ps1`, with the context prefix `UX_WRITE_BOUNDARY_UNCOVERED:`.
- Evidence tools, used through the `ux-design` skill: `Invoke-UxEvidenceCapture.ps1`, `Invoke-UxPenpotAdapter.ps1`, and the preview templates beside them.
