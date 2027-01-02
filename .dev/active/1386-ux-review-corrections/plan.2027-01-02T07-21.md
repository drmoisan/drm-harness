# ux-review-corrections (Plan)

- **Issue:** #1386
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T07-21
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit

## Scope and Design

Requirements come only from `## Acceptance Criteria` of `issue.md` in the feature folder (AC-1 to AC-8). `<FEATURE>` is `.dev/active/1386-ux-review-corrections`. The design is in `<FEATURE>/research/2027-01-02T12-23-ux-review-corrections-research.md`; its `## Orchestrator Addendum` (D1 to D6) takes precedence over the text above it. No `spec.md` or `user-story.md` is created.

Terms:
- POLICY is `ux-write-boundary-policy.ps1`, with four byte-identical copies: `.claude/hooks`, `.codex/hooks`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks`.
- ENTRY is `enforce-ux-write-boundary.ps1`. The Claude file and the Codex file differ, and each has one bundle copy. RECORDER is `.codex/hooks/record-subagent-routing-attestation.ps1`, with one bundle copy.
- A **hidden target** is a write target that the command text does not let the reader derive (one unresolvable record). The **store** is the approval receipt store; its parent folder is named `.drm-harness`.
- **Four gates** means that G1, G2, G3, and G4 each have the recorded status `approved`. The hook compares recorded statuses and recomputes no hash (D5).

Design:
- AC-1: RECORDER reads `ux-state.json` as the first name of its checkpoint list. The last matching receipt wins, so the three existing files keep precedence.
- AC-4: a text with a hidden target names the store when it holds the parent folder name, read from `StoreRoot`, as a whole path segment (D1). ENTRY then adds one target at the store root, and the unchanged class test refuses it in every state (D2).
- AC-2 and AC-3: ENTRY passes the switch `EveryGateApproved` to POLICY. POLICY drops only the code for a hidden target, and only when that switch is set, the run is active, and the profile is readable.
- AC-4 is implemented before AC-2, so no commit opens the store.

Execution rules:
- Toolchain routes, launchers, command-text limits, and the batch budget are those of the `execution-environment` skill. `SCRATCH` is `<session scratchpad>/issue-1386/`.
- Each task is followed by the task check of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill. A task check between [P1-T1] and [P1-T5] may fail only in cases that a fail-before artifact names.
- Runtime tiers: `pester=CURRENT`, `pytest=CURRENT`, `jest-extension=CURRENT`, recorded in the `test-cadence-tier` file under `<FEATURE>/evidence/baseline/`. This item is a fast-mode epic child with `child_ci: integration_only`: the baseline and the final runs are local, and the plan opens no pull request and starts no CI run.
- The scope base is the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`, not of `origin/main`. PowerShell is the only changed language. Each commit holds an edited file together with all of its copies.
- Every recorded timestamp is read from the clock. Evidence and commits hold no absolute path, host name, or session path. Fixtures are synthetic and labeled as fixtures. No test creates a file, and no approval receipt is created or read.
- Scratch probe files are created with the Write tool, and no protected path stands in shell command text. When a hook refuses a call, only the form that the refusal documents is used; otherwise the executor stops and reports the exact text. Reports do not use the uppercase word that means "obstructed".
- Not edited: the reader files `ux-write-boundary-command*.ps1`, `enforce-ux-agent-write-scope.ps1`, `UxHandoffDocument.psm1`, `.codex/config.toml`, every preimplementation gate file, the `Penpot` item of `## Limits` in the user guide, and the specs of #1327 (the text of AC-36 included) and #1330. Generated skill copies are not edited by hand.

## Files Shared With Issue 1385

- `docs/ux-gated-workflow.md`: this plan edits the `Write-boundary hook` item and `## Uncovered Write Paths`, and adds one section. `enforce-ux-write-boundary.Tests.ps1` and `enforce-ux-write-boundary.Targets.Tests.ps1` of both runtimes: this plan changes only the fixture scope of the rows named in [P1-T5].
- Note for #1385: the reader files keep the sentence "On a modelled write command such an operand is denied while a run is active". It is incomplete after this change, because it does not name the four-gate exception. A change of the reader's records or words must also run both ApprovedGates test files.

## Implementation Plan

### Phase 0 — Baseline Capture

- [ ] [P0-T1] Record the PowerShell static baseline for the PowerShell files that `## Write Set` marks as modified in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`: a non-writing format comparison and an `Invoke-ScriptAnalyzer` run with the PoshQC settings file, both from a helper under `SCRATCH`. Type checking is not applicable. Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the count of files that differ and the finding count, and `git status --porcelain` lists no change to these files.
- [ ] [P0-T2] Record the `Phase 0 baseline` Pester run (one full `pester` launcher run, lanes excluded) in `<FEATURE>/evidence/baseline/pester.<timestamp>.md`. Acceptance: the artifact carries the four fields, `Duration seconds:`, pass, fail, and skip counts, repo-wide line coverage, and the line coverage of RECORDER, of POLICY and ENTRY in both hook trees, and of `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`.
- [ ] [P0-T3] Record the reference counts for pytest and Jest in `<FEATURE>/evidence/baseline/reference-runs-1330.<timestamp>.md` from `final-qc-pytest.2027-01-02T11-54.md` and `final-qc-jest-extension.2027-01-02T11-54.md` under `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/`. Check: a name-only comparison from the commit in the `Head:` field of both files to the scope base, with `.dev/` excluded, lists no path. If it lists a path, the citation is not valid: the paths are recorded, and each affected suite gets one local baseline run. Acceptance: the artifact carries the four fields, both counts (pytest 18129 passed, 0 failed, 7 skipped; Jest 7940 passed, 0 failed, 1 skipped), and the result of the check. No Python or TypeScript file changes, so no coverage baseline is needed for them.

### Phase 1 — Constrained Implementation

- [ ] [P1-T1] [expect-fail] Create `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` with the AC-1 cases, before any edit of RECORDER.
  - Context:
    - Edit: `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` | `Describe 'Codex routing attestation: ux-state.json'`
    - Match: `.codex/hooks/record-subagent-routing-attestation.ps1` | `Invoke-CodexSubagentAttestationCommand`
    - Test: `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` | `AC-1 <Case> in ux-state.json gives routing_valid <Expected>`
  - The tests run the command function with the real `Get-CodexSubagentAttestation` and the checked-in profile `ux-designer-c3`, and supply the checkpoints, the head, the clock, and the authority functions from memory. Receipts use the key `codex_model_routing_receipts`. First test: a valid receipt (true); no receipt, another agent, another profile (a reasoning effort that differs from the profile file), another model, and malformed text (false). Second test, `AC-1 keeps the receipt of <File> over the one in ux-state.json`: one row for each of the three existing files, where that file and `ux-state.json` hold different receipts for the same agent. The suite guard `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` judges every suite in this folder: load RECORDER as `subagent-attestation-command.Tests.ps1` does (`Join-Path $script:HookRoot`), because a path literal that holds `hooks/` makes the guard require a null mock of the function under test. The guard file runs in the task check of this task and of [P1-T2].
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.P1-T1.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and each failing case by name; the valid row fails, and every other row passes.
- [ ] [P1-T2] [expect-fail] Create `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` with the AC-2, AC-3, and AC-4 decision cases, before any edit of ENTRY or POLICY.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Claude): approved gates and the receipt store'`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Codex): approved gates and the receipt store'`
    - Match: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | `Invoke-FixtureBoundary`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `AC-4 refuses <Form> as a store write <StateCase>`
  - The tests run the real entry decision of each runtime with the in-memory seams of the Targets files. The fixture state takes one status per gate. `AC-2 does not refuse <Form> with four gates approved` (fail before): the four commands of AC-2. The assertion is that there is no deny, because the `npm test` row returns context text for its uncovered form. `AC-3 refuses <Form> when <StateCase>` with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` (pass before): the four commands with no gate approved, and one of them for each other state. States: each of G1 to G4 as `not_started`, `in_review`, `stale`, and `reopened` while the other three are approved; the unknown status `revoked`; an unreadable state file, a malformed state file, and an exception of the gate evaluation (state `internal-error`); an unreadable profile and a malformed profile pattern with four gates approved. `AC-3 gives no output with no run for <Form>` (pass before): the four commands. `AC-3 refuses a file tool without a path with four gates approved` (pass before): `UX_BOUNDARY_PATH_FIELD_MISSING`, in the Claude file only, because the Codex ENTRY has no such target.
  - `AC-4 refuses <Form> as a store write <StateCase>` with `UX_BOUNDARY_RECEIPT_STORE_WRITE` (fail before): the seven texts of the AC-4 table of the research file plus `rm -rf ~/.drm-harness/*` and `rm -rf ~/.drm-harness/ux-approva?/x`, each with no run, with no gate approved, and with four gates approved; and one text for each remaining state of the AC-3 test. `AC-4 does not refuse the near miss <Form> with four gates approved` (fail before): a hidden target beside `.drm-harness-other`, beside `drm-harness`, and beside `.claude/lib/ux-approval/`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.P1-T2.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and each failing case by name for each runtime; exactly the tests marked "fail before" fail.
- [ ] [P1-T3] Add `ux-state.json` as the first checkpoint name in `.codex/hooks/record-subagent-routing-attestation.ps1` and its bundle copy, and record the check of the other Codex hooks (AC-1).
  - Context:
    - Edit: `.codex/hooks/record-subagent-routing-attestation.ps1` | `Invoke-CodexSubagentAttestationCommand`
    - Test: `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` | `AC-1 <Case> in ux-state.json gives routing_valid <Expected>`
  - The help block of the file names the fourth state file and its place. The existing test `keeps valid checkpoints and ignores optional malformed checkpoint content` of `subagent-attestation-command.Tests.ps1` is unchanged: its seam returns no text for the new name, so its count stays 2. Record: `<FEATURE>/evidence/other/codex-routing-hooks.<timestamp>.md` has one row per file of `.codex/hooks` and `.codex/scripts` that reads a routing receipt or the attestation, or that reads an orchestration state file at an agent start, a tool call, or a stop. Each row gives the input, whether a UX agent reaches it, and the result. The search is repeated on the tree; the table `### Other Codex hooks (verified)` of the research file is the starting list. The record also holds the result of the ux-state validator on a scratch fixture with `codex_model_routing_receipts`, and the residual: a start of an agent that is not a UX agent now counts a receipt in an old `ux-state.json`, subject to the same model and profile comparison.
  - Acceptance: both test files pass, the two copies have equal hashes, the validator accepts the fixture, and no row of the record needs a code change. A row that needs one, or a rejected fixture, stops the task and is reported.
- [ ] [P1-T4] Add `Test-UxWriteBoundaryEntryStoreNamed` to `.claude/hooks/enforce-ux-write-boundary.ps1` and `.codex/hooks/enforce-ux-write-boundary.ps1` with their bundle copies, and add the store target when it is true (AC-4).
  - Context:
    - Edit: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryTarget`
    - Edit: `.codex/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryTarget`
    - Match: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Resolve-UxWriteBoundaryEntryStoreOperand`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | `decides <Form> as store named <Expected>`
  - Behavior: a pure function of the command text and `StoreRoot`. It removes line continuations and quotes and tests two forms, one with each backslash as `/` and one with each backslash removed. A match is the parent folder name of `StoreRoot` with no letter, digit, `.`, `_`, or `-` directly before or after it. An empty `StoreRoot` gives false. Effect: when the text has at least one unresolvable record, no other store target was found, and the function returns true, one target with the store root as `AbsolutePath` is added in the form and place of the existing store targets: after the exact targets and before the other hidden targets. Tests added to both ApprovedGates files: `decides <Form> as store named <Expected>` with a quoted name, a name split by quotes, a name split by a line continuation, a name with an escaped character, a path with backslashes, both near-miss folder names, and an empty `StoreRoot`. The comparison, `both entry files hold one function text of Test-UxWriteBoundaryEntryStoreNamed`, stands in the Claude file only.
  - Existing tests: unchanged are the `AC-38` rows, `denies rm of the fixture store after <Fragment> <StateCase>`, and `denies <Form> in an unresolvable text when the fixture profile path holds a blank` (already refused with the store code); `gives no output with no run for rm on a production path after <Fragment>`, `AC-36 gives no output for <RunCase>`, and `AC-29 gives no output for <Tool> with no fixture state` (these texts do not name the store); `gives no output during a run for <Form>` and `does not deny a sibling of the fixture store with a shared name prefix` (no hidden target); and both `PreToolUseDispatch.ParityCorpus.*.ps1` files, whose store row is a literal `touch`. No existing test that was read asserts silence for a text that names the store and holds a hidden target. If a task check finds one, its assertion changes to the store code, and the evidence of [P1-T8] names it.
  - Acceptance: every `AC-4 refuses` row passes in both runtimes, no case fails outside `fail-before.P1-T2`, and each ENTRY file equals its bundle copy.
- [ ] [P1-T5] Add the switch `EveryGateApproved` to `.claude/hooks/ux-write-boundary-policy.ps1` and its three copies, pass it from both ENTRY files and their bundle copies, and state the new rule in the help blocks (AC-2, AC-3, AC-5).
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-policy.ps1` | `Get-UxWriteBoundaryTargetCode`
    - Edit: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryWorktreeState`
    - Edit: `.codex/hooks/enforce-ux-write-boundary.ps1` | `Get-UxWriteBoundaryEntryWorktreeState`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` | `drops only the hidden-target code when every gate is approved: <Case>`
  - Behavior: ENTRY sets the value from the one `Get-UxGateState` result, true only for exactly the gates G1 to G4, each `approved`; the initial value is false, and an empty gate table gives false. In POLICY, `Get-UxWriteBoundaryDecision` takes the switch and passes it on; it is false by default, and the receipt-store test and the no-run test stay first. Policy rows: a hidden target is dropped; a missing path field and an internal error are kept; a hidden target is kept when the profile is unreadable, when the state is not `active`, and when the target is in the store.
  - Help: POLICY states the rule in the DD-8 table text, the "Uncovered classes" sentence, `.PARAMETER Target`, and the new parameter; both ENTRY files state it in the "Covered tools" paragraph and the same sentence. The text says that #1386 introduced the exception to AC-36 of #1327, that the store stays refused in every state, and that a hidden target in a sibling worktree is judged by the state of the session worktree. Both ENTRY files also state the limits of D4: a path held wholly in a variable set elsewhere, a glob in the folder name, a script file, and the literal parent folder. The new file `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` gets the test `AC-5 states <Item> in the help block of <Path>`; later tasks add their own rows to this file.
  - Existing tests that change, in both runtimes, because their fixture has production scope: in `enforce-ux-write-boundary.Targets.Tests.ps1`, `AC-36 denies <Kind>` and `denies rm on a production path after <Fragment> during a run`; in `enforce-ux-write-boundary.Tests.ps1`, the rows of `denies <Form> <StateCase> with <Code>` that expect the hidden-target code. Each uses the scope `preview`; the expected codes do not change. Existing tests that stay: `denies with exactly <Code>` (scope `none`), `denies a target with a forced code only while a run is active` (the switch is not set), `passes the State of Read-UxStateDocument to Get-UxGateState and does not call Read-UxGateState` (empty gate table), `AC-32 denies <Tool> with <FieldCase>`, and the acceptance tests UX-05 and UX-06 (no hidden target).
  - Acceptance: both ApprovedGates files, the policy test file, and the four changed test files pass, recorded in `<FEATURE>/evidence/regression-testing/pass-after.<timestamp>.md`; the four copies of POLICY have equal hashes and at most 499 lines; each ENTRY file equals its bundle copy.
- [ ] [P1-T6] Name one input-file form in `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (help text only), the Penpot runbook, and the `ux-design` skill, with their copies, and prove it with a joint test (AC-6).
  - Context:
    - Edit: `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | `.PARAMETER ObservationPath`
    - Edit: `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` | `Describe 'Penpot input file form'`
    - Match: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1` | `Invoke-OrchestrationPreimplementationGateDecision`
    - Match: `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1` | `Invoke-FixtureAdapter`
    - Test: `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` | `AC-6 the <Runtime> gate and the adapter accept one <Parameter> file`
  - Form: a `.txt` file that holds one JSON object, in a folder under the temporary folder of the operating system, for example `observation.txt`. Places: `.PARAMETER ObservationPath`, `.PARAMETER PayloadPath`, and `.EXAMPLE` of the adapter; `## 3. Write observations` and the payload step of `## 5. One reversible change` of the runbook; and the item `Penpot input files` of `.agents/skills/ux-design/SKILL.md`, whose reason becomes that the gate can treat a `.json` file as an implementation write, in the temporary folder too.
  - Test: one variable holds the file path for the gate call and the adapter call. The seams are those of the two matched files: an in-memory worktree listing with one worktree under the temporary root, no ready checkpoint, and file bytes from a table. The epic, item, and run checkpoint readers of the gate modules also return nothing, because a checkpoint of the live worktree makes the gate accept the `.json` file. A second test, `AC-6 the <Runtime> gate refuses the same content as a .json file`, shows why the form matters. Each runtime's gate is loaded in its own `Describe`, because both define the same function names. Copies: the adapter and the runbook go to the Claude bundle and to `extensions/drm-harness/resources/lib/ux-evidence/`; the skill goes to the Claude copies through `Invoke-HarnessGeneration.ps1` and to the Codex bundle as a byte copy. The text contract file gets `AC-6 names the input-file form in <Path>` for every copy.
  - Acceptance: both new tests and `UxPenpotRunbook.Tests.ps1` pass, the generator exits 0 with `-Check`, the copies of the adapter and of the runbook have equal hashes, the Codex bundle copy of the skill equals its source, the adapter diff changes comment text only, and no gate file changes.
- [ ] [P1-T7] State the Codex profile rule and the boundary change in `.agents/skills/ux-orchestrate/SKILL.md` with its copies and in `docs/ux-gated-workflow.md`, with their rows in `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` (AC-5, AC-7, AC-8).
  - Context:
    - Edit: `.agents/skills/ux-orchestrate/SKILL.md` | `Codex profile`
    - Edit: `docs/ux-gated-workflow.md` | `## Setup in a Destination`
    - Match: `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` | `uncovered write paths match ux-orchestrate`
    - Test: `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` | `AC-7 states the Codex profile rule in <Path>`
  - Skill: the item `Codex profile` of `## Model Routing` states that only the generated profiles of the UX agents may be started on Codex, because the matchers and the routing checks do not cover the base names. The item `Bash form` of `## Library Use` says that the refusal holds until all four gates are approved. The labels, their order, and the pinned tokens `<agent>-c<n>`, `-Command`, `single-quoted`, and `no output redirection` stay.
  - Guide, AC-5: the `Write-boundary hook` item states that a hidden target is refused while a run is active until all four gates are approved, that this changes the scope of AC-36 of #1327 through #1386, and that the store is refused in every state. Its last sentence then excepts the store. The D4 limits stand in `## Uncovered Write Paths` as prose, not as list items, because that list must equal the one in `ux-orchestrate`. Guide, AC-8: the new section `## Setup in a Destination` holds the rule `.dev/ux/** -text` for `.gitattributes`, its reason (an approval is bound to file bytes, and line-ending conversion changes them), and "The effect was not tested." The guide tests are `AC-5 states <Item> in the user guide` and `AC-8 states <Item> in the user guide`.
  - Acceptance: the text contract file, `ux-skills-and-agents-contract.Tests.ps1`, and `UxAcceptance.Traceability.Tests.ps1` pass; the generator exits 0 with `-Check`, which also covers the text substitutions of the Claude copies; the Codex bundle copy equals the source, and the Claude bundle copy equals the Claude copy; and `.codex/config.toml` is unchanged.
- [ ] [P1-T8] [phase-gate] Run stages 1 to 6 with the unit stage over this union and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Pester, `tests/scripts/codex-hooks/`: both new files, `subagent-attestation-command`, `subagent-attestation-persistence`, `model-profile-attestation`, `epic-provenance`, `epic-child-launch-attestation`, `codex-epic-child-launch-attestation.Coverage`, `discovery-start`, `discovery-capability`, `codex-epic-runtime-contracts`, `enforce-codex-model-routing.Coverage`, `validate-codex-subagent-routing.Coverage`, `cross-tree-helper-identity`, `hook-dependency-failure.Codex`, `enforce-ux-write-boundary`, and `enforce-ux-write-boundary.Targets` (each `.Tests.ps1`).
  - Pester, `tests/scripts/claude-hooks/`: every `*ux-write-boundary*.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, and `PreToolUseDispatch.Parity.Tests.ps1`. `PreToolUseDispatch.Parity.Integration.Tests.ps1` is an integration-lane file and runs in CI only. Other folders: `tests/scripts/ux-workflow/acceptance/*.Tests.ps1`; `tests/scripts/claude-lib/ux-evidence/*.Tests.ps1`; `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1`; `tests/scripts/claude-runtime/` with `ux-*.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`; `tests/scripts/harness/` with `*.RepoGate.Tests.ps1` and `HarnessSkillContract.Tests.ps1`; and `tests/scripts/harness-generation/` with `HarnessGeneration.RepoGate.Tests.ps1` and `HarnessSkillMirror.Tests.ps1`.
  - pytest, `tests/scripts/dev_tools/`: `test_push_down_codex_ux_evidence_virtual_directory.py`, `test_ux_epic_pack_manifest_placement.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, and `test_push_down_pack_manifest_dependency_closure.py`. Jest, `extensions/drm-harness/test/lib/push-down/`: `codex-agents-ux-evidence-directory.test.ts` and `codex-only-ux-install.test.ts`.
  - Acceptance: the artifact records the union, the selection rule, every existing test whose assertion changed, and one clean pass with zero failures.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T1] to [P2-T4] restarts the loop at [P2-T1]. Each test artifact carries the four fields, `Head:`, `Pass type:`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, and the pass, fail, and skip counts.

- [ ] [P2-T1] Run PoshQC format, analyze, and `Invoke-PoshQCLeakScan` for the changed PowerShell files and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with each step's command, exit code, and finding count. Acceptance: the SHA-256 of each changed PowerShell file and `git status --porcelain` are identical before and after the format step, the analyzer reports zero findings, the leak scan exits 0, and type checking is recorded as not applicable. The Python and TypeScript static steps are recorded as not applicable, because no file of these languages changes.
- [ ] [P2-T2] Run one full `pester` launcher run and record `<FEATURE>/evidence/qa-gates/final-qc-pester.<timestamp>.md`. Acceptance: zero failures, with repo-wide line coverage and the line coverage of each file that [P0-T2] lists.
- [ ] [P2-T3] Run one full `pytest` launcher run in coverage mode, with the arguments of the #1330 reference run, and record `<FEATURE>/evidence/qa-gates/final-qc-pytest.<timestamp>.md`. Acceptance: zero failures, with repo-wide line and branch coverage from the terminal table and JSON report, and each count difference to the reference of [P0-T3] explained.
- [ ] [P2-T4] Run one full `jest-extension` launcher run in coverage mode and record `<FEATURE>/evidence/qa-gates/final-qc-jest-extension.<timestamp>.md`. Acceptance: zero failures, every coverage threshold of the Jest configuration holds, and each count difference to the reference of [P0-T3] is explained.
- [ ] [P2-T5] Write `<FEATURE>/evidence/qa-gates/coverage-and-ac.<timestamp>.md` and check off AC-1 to AC-8 in `<FEATURE>/issue.md`. Changed paths come from `git merge-base origin/epic/ux-gated-workflow-integration HEAD`, then `git diff --name-status <merge base>` together with `git status --porcelain`. Acceptance, coverage: the file states baseline, post-change, and changed-line figures; each changed PowerShell production file in `.claude/` and `.codex/` has at least 85% line coverage with no drop, every executable line added by [P1-T3] to [P1-T5] is covered, repo-wide coverage does not drop, and there is no new failing test. PowerShell has no branch gate. Acceptance, scope: every changed path is covered by `## Write Set`, no file of the "Not edited" rule is listed, and each checked criterion names its test or evidence file.
- [ ] [P2-T6] Resolve the audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item, including the `Superseded statements` and `Multi-runtime edge values` rows and the selector names without returned paths. The `Superseded statements` row lists AC-36 of #1327 and the sentence of the reader files as out of scope, with the note to #1385. Acceptance: no FAIL row; a FAIL row is fixed, the QA loop is re-run from [P2-T1], and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-1: a valid receipt in ux-state.json gives a valid attestation; missing, wrong agent, wrong profile, wrong model, and malformed stay invalid | P1-T1, P1-T3 | TEST: AC-1 <Case> in ux-state.json gives routing_valid <Expected>
- R-002 | AC-1: the three existing state files keep precedence | P1-T1, P1-T3 | TEST: AC-1 keeps the receipt of <File> over the one in ux-state.json
- R-003 | AC-1: every other Codex hook that reads receipts for the same event is checked and recorded | P1-T3 | NO-TEST: a one-time review record; evidence is codex-routing-hooks.<timestamp>.md
- R-004 | AC-1: the recorder and its bundle copy are equal | P1-T3, P1-T8 | TEST: test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts
- R-005 | AC-2: the four commands are not refused with four gates approved, on both runtimes | P1-T2, P1-T5 | TEST: AC-2 does not refuse <Form> with four gates approved
- R-006 | AC-3: the refusal is unchanged for each gate and each state, on both runtimes | P1-T2, P1-T5 | TEST: AC-3 refuses <Form> when <StateCase>
- R-007 | AC-3: a file tool without a path stays refused with four gates approved | P1-T2, P1-T5 | TEST: AC-3 refuses a file tool without a path with four gates approved
- R-008 | AC-3: with no run the commands give no output, as before | P1-T2, P1-T4 | TEST: AC-3 gives no output with no run for <Form>
- R-009 | AC-3: only the hidden-target code is dropped in the policy | P1-T5 | TEST: drops only the hidden-target code when every gate is approved: <Case>
- R-010 | AC-4: a text that names the store and holds a hidden target is refused in every state, on both runtimes | P1-T2, P1-T4, P1-T5 | TEST: AC-4 refuses <Form> as a store write <StateCase>
- R-011 | AC-4: near misses are not refused with four gates approved | P1-T2, P1-T5 | TEST: AC-4 does not refuse the near miss <Form> with four gates approved
- R-012 | AC-4: the naming rule reads quotes, continuations, backslashes, and an empty store root | P1-T4 | TEST: decides <Form> as store named <Expected>
- R-013 | AC-4: both runtimes hold the same naming rule | P1-T4 | TEST: both entry files hold one function text of Test-UxWriteBoundaryEntryStoreNamed
- R-014 | AC-5: the help blocks state the scope change and its source | P1-T5 | TEST: AC-5 states <Item> in the help block of <Path>
- R-015 | AC-5: the user guide states the scope change and the limits | P1-T7 | TEST: AC-5 states <Item> in the user guide
- R-016 | AC-5: the issue states the scope change, and AC-36 is not edited | P2-T5 | NO-TEST: the issue already holds the statement, and the changed-path list shows that the spec of #1327 is not edited; evidence is coverage-and-ac.<timestamp>.md
- R-017 | AC-6: the unchanged gate of each runtime and the adapter accept the same file | P1-T6 | TEST: AC-6 the <Runtime> gate and the adapter accept one <Parameter> file
- PF-001 | AC-6: the gate of each runtime refuses the same content as a .json file under the stated worktree listing | P1-T6 | TEST: AC-6 the <Runtime> gate refuses the same content as a .json file
- R-018 | AC-6: the skill, the runbook, and the adapter help name this form in every copy | P1-T6 | TEST: AC-6 names the input-file form in <Path>
- R-019 | AC-7: the skill states the Codex profile rule and its reason in every copy | P1-T7 | TEST: AC-7 states the Codex profile rule in <Path>
- R-020 | AC-8: the user guide states the rule, its reason, and that the effect was not tested | P1-T7 | TEST: AC-8 states <Item> in the user guide

## Write Set

- `.codex/hooks/record-subagent-routing-attestation.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/record-subagent-routing-attestation.ps1` (modify)
- `.claude/hooks/ux-write-boundary-policy.ps1` (modify)
- `.codex/hooks/ux-write-boundary-policy.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-policy.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-policy.ps1` (modify)
- `.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (modify)
- `extensions/drm-harness/resources/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` (modify)
- `.claude/lib/ux-evidence/penpot-live-check-runbook.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/penpot-live-check-runbook.md` (modify)
- `extensions/drm-harness/resources/lib/ux-evidence/penpot-live-check-runbook.md` (modify)
- `.agents/skills/ux-design/SKILL.md` (modify)
- `.claude/skills/ux-design/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-design/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-design/SKILL.md` (modify)
- `.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `docs/ux-gated-workflow.md` (modify)
- `tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (create)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` (create)
- `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` (create)
- `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (modify)
- `.dev/active/1386-ux-review-corrections/**` (modify)
- `.dev/potential/promoted/2027-01-02-ux-review-corrections.md` (create)

## Pre-Mortem

- Review checklists: a reviewer may read AC-4 as covering the D4 limits, or "current" in AC-2 as a hash comparison; the help blocks, the user guide, and the terms above state both meanings, and [P2-T6] walks the three templates.
- Coverage: the new branches exist once per runtime, and one could stay unexecuted; each runtime has its own ApprovedGates file, and [P2-T5] checks every added line against the 85 percent line threshold. PowerShell has no branch gate.
- Mirror parity: a missed copy fails the parity or resource contract tests, so each task copies its files before its check and [P1-T6] and [P1-T7] run the generator with `-Check`. No production file is added, so no pack manifest or parity-matrix entry changes. The brief item `UX write boundary (#1327)` states that the hook is inert without a run and that a store write is denied at all times; both stay true, so no brief copy changes.
- File size: `keeps <Twin> below 500 lines` allows at most 499 lines for POLICY, which has 468; the naming function is therefore in ENTRY (366 and 386 lines). The Codex Targets test file has 519 lines and gets no added line. Each new test file stays below 500 lines.
- Test isolation: loading both gates in one scope replaces functions, and a test could read the real state file, temporary root, or user profile; each runtime is loaded in its own scope, and every such value comes from an in-memory seam. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal workers, each re-run only after a fix.
- CI-only behavior: temporary roots and worktree locations differ between hosts, so the AC-6 test supplies both, and all fixtures use forward-slash paths and line feeds written in the strings. `PreToolUseDispatch.Parity.Integration.Tests.ps1` runs only in CI on the integration pull request into `main`; its corpus files are unchanged.
- Evidence: a record could claim a tested `.gitattributes` effect, a live Codex start, or a live Penpot check; none is run, and the texts say so. [P1-T1] and [P1-T2] record the failing runs before the first hook edit, and every artifact is under `<FEATURE>/evidence/<kind>/`.
