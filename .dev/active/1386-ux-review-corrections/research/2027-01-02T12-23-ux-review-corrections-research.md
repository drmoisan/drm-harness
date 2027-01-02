# Research: UX Review Corrections (Issue #1386)

- Issue: #1386
- Branch: bug/ux-review-corrections-1386
- Work Mode: minor-audit (AC-1 to AC-8 of `issue.md` are the only requirements)
- Method: file reads and text searches. No code was run. `ORCHESTRATOR TO CONFIRM` marks each claim that needs a run. "Verified" means read in code; "Inference" means derived from that reading.

## Recommended Approach

1. Add `ux-state.json` as the first name in the checkpoint list of the Codex attestation recorder.
2. Pass an explicit "every gate approved" value from both write-boundary entry files to the policy. The policy drops only `TargetNotDerivable`, and only with that value, an active state, and a readable profile.
3. In the same change, refuse an unresolvable command text that names the receipt store, in every state. Without this, item 2 opens the store (see AC-4).
4. Name one input-file form, a `.txt` file that holds JSON in the temporary folder, in the `ux-design` skill, the runbook, and the adapter help.
5. Change the Codex profile text and the user guide.

### Rejected alternatives

- Use `PermittedScope = production` as the four-gate test: it does not prove four gates (see AC-2).
- Change `Get-UxGateState` so that production scope needs four gates: it changes a shared library and its callers.
- Narrow the naming check to the four-gate state only: smaller, but it leaves the store open to glob and variable forms with no run, which AC-4 ("in every state") does not allow.
- Keep `.json` and rely on the scratch rule: it fails in the cases listed under AC-6.
- Extend the operand reader for globs and variables: the reader files belong to issue #1385.

## Question 1: AC-1, Codex Routing Attestation

### Receipt selection (verified)

- `Invoke-CodexSubagentAttestationCommand` in `.codex/hooks/record-subagent-routing-attestation.ps1` loops over `epic-planner-state.json`, `epic-orchestrator-state.json`, and `orchestrator-state.json` under `artifacts/orchestration`. Each is tested with `Test-Path`, read through `-ReadCheckpoint`, and parsed by `ConvertFrom-SubagentAttestationJson -Optional`.
- `Find-CodexModelRoutingReceipt` in `codex-agent-profile-attestation.ps1` searches the top-level arrays `codex_model_routing_receipts` and `model_routing_receipts`, and `features[].model_routing_receipt`. The only match key is `deployment_agent`, compared with case to the agent type.
- Zero matches gives no receipt and `routing_valid` false. With several matches, the last one in checkpoint order wins.
- `model` and `model_reasoning_effort` of the receipt must exist, and `Test-CodexAgentProfileBinding` compares them with the profile file and the payload model.
- `root_authorized` and epic provenance use the root receipt and the two epic agent types only. The new file does not affect them.

### Receipt shape of ux-orchestrate

- Verified: `## Model Routing` names `complexity_assessments` and `model_routing_receipts` in `ux-state.json` and refers Codex to the `codex-model-routing` skill, whose persisted key is `codex_model_routing_receipts`. Both keys are searched.
- A receipt that holds `deployment_agent`, `model`, and `model_reasoning_effort` matches unchanged. A Claude-shaped receipt without `deployment_agent` does not match. The fixture must use the Codex resolver shape.
- The search of the ux-state validator in `ux-state-core.ts` and of the workflow modules found no rule that rejects an additional top-level key. ORCHESTRATOR TO CONFIRM with a validator run on a fixture that holds `codex_model_routing_receipts`.

### Position and side effects

- Put `ux-state.json` first. A receipt in the three existing files then still wins, so an old UX file cannot override a current receipt.
- A malformed file is skipped, as for the other files: with no other receipt the result is invalid; another run with its own receipt is not affected.
- Residual: if only an old `ux-state.json` holds a receipt for a non-UX agent, it now counts, subject to the same model and profile comparison. Reading the file only for `ux-*` agent types removes this, at the cost of one more branch. Recommendation: omit the branch and record the residual.

### Other Codex hooks (verified)

| Hook | Reads | UX agents reach it | Change |
|---|---|---|---|
| `enforce-codex-model-routing.ps1` (PreToolUse) | attestation file, profile file | yes | none; valid once the attestation is valid |
| `validate-codex-subagent-routing.ps1` (SubagentStop) | attestation file | yes | none; same reason |
| `enforce-epic-root-invocation.ps1` (PreToolUse) | attestation file; acts only on `epic-planner` and `epic-orchestrator` | passes through | none |
| `discovery-start-attestation.ps1`, discovery gates | discovery attestation | no | none |
| `.codex/scripts/epic-child-launch-contract.ps1` | receipts of epic checkpoints | no | none |
| `enforce-orchestration-preimplementation-gate*.ps1` | readiness state; `ux-state.json` is in its path exemption | yes | none; it reads no routing receipt |
| `enforce-ux-write-boundary.ps1`, `record-ux-approval.ps1` | `ux-state.json` gate states | yes | none for AC-1 |
| `enforce-checkpoint-monotonic`, `enforce-completion-consistency`, `enforce-epic-*`, batch budgets, `hook-records-only-context` | orchestration state for readiness or routes, not agent receipts | by tool | none |

### Existing tests

- `tests/scripts/codex-hooks/subagent-attestation-command.Tests.ps1` mocks `Test-Path`, `Get-CodexAuthorityReceiptPath`, `Get-CodexSubagentAttestationFromAuthority`, and `Write-CodexSubagentAttestation`, and supplies `ReadCheckpoint` from an in-memory table.
- Its test `keeps valid checkpoints and ignores optional malformed checkpoint content` mocks `Test-Path` true for every file. The new name then returns `$null` text and is skipped, so the expected count of 2 should hold. ORCHESTRATOR TO CONFIRM.
- Also related: `model-profile-attestation.Tests.ps1`, `epic-provenance.Tests.ps1`, `epic-child-launch-attestation.Tests.ps1`, `subagent-attestation-persistence.Tests.ps1`, `discovery-start.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`.

## Question 2: AC-2 to AC-4, Write Boundary

### Gate states (verified in `Get-UxGateState` and `Get-UxWriteBoundaryEntryWorktreeState`)

| State | StateStatus | PermittedScope | Not-derivable target must be |
|---|---|---|---|
| No `ux-state.json` | `none` | `none` | silent (unchanged) |
| G1 to G4 approved | `active` | `production` | not refused (new) |
| G4 approved, G1, G2, or G3 not approved | `active` | **`production`** | refused |
| G3 approved, G4 not | `active` | `preview` | refused |
| G3 and G4 not approved | `active` | `none` | refused |
| Any gate `stale` or `reopened` | `active` | as above; only `approved` counts | refused |
| Gate status `revoked` or another unknown value | `invalid` | `none` | refused |
| State file unreadable / malformed or bad slug / exception | `unreadable` / `invalid` / `internal-error` | `none` | refused |
| Profile unreadable or a malformed pattern | unchanged, `ProfileUnreadable` true | unchanged | refused |

- `production` does not imply four approved gates.
- `revoked` is not a gate status. The equivalent is `reopened`. Test both: `reopened` as a gate case and `revoked` as an invalid state.
- The hook does not recompute manifest hashes. "Current" in AC-2 therefore means that no recorded status is `stale` or `reopened`.

### Sources of ForcedCode (verified)

- `PathFieldMissing`: Claude entry file, file tool without a path.
- `TargetNotDerivable`: both entry files, one per unresolvable record and one per store word of a text that cannot be read.
- `InternalError`: both entry files, catch path.

Only the second is relaxed.

### Minimum edit

- Both entry files: in `Get-UxWriteBoundaryEntryWorktreeState`, set `EveryGateApproved` from the `Gates` of the one `Get-UxGateState` result: true only for exactly the gates G1 to G4, all approved. Its initial value is false. An empty table must give false, because an existing test mocks `Gates = @{}`. Pass the value in `$policyArgument`.
- `ux-write-boundary-policy.ps1`: add the switch `-EveryGateApproved` (default false) to `Get-UxWriteBoundaryDecision` and pass it to `Get-UxWriteBoundaryTargetCode`. After the receipt-store test and the `none` test, return null for a forced code only if it equals `TargetNotDerivable`, `StateStatus` is `active`, the profile is readable, and the switch is set.
- A forced target has no worktree, so the session-root state judges it, as today. A hidden target in a sibling worktree with a separate run is then judged by the session state. This is an existing limit that now has an effect at four gates; state it in the help block.

### AC-4: the store is not fully protected today (important)

- Verified: `Get-UxWriteBoundaryTargetCode` tests the receipt-store class first, before the state. `Resolve-UxWriteBoundaryEntryStoreOperand` supplies the absolute path for a literal operand and for each word of a text that cannot be read.
- That helper returns an empty path for an operand that holds a variable, a glob, or a substitution, and for a relative operand after a directory change. The class is then not `receipt-store`. Only `TargetNotDerivable` protects these texts now:

| Text that names the store | Today, run active | Today, no run | After AC-2 alone, four gates |
|---|---|---|---|
| `rm -rf ~/.drm-harness/ux-approval/*` | refused, not derivable | no refusal | **permitted** |
| `rm "$HOME/.drm-harness/ux-approval/x.json"` | same | same | **permitted** |
| `rm ~/.drm-harness/ux-approval/$F` | same | same | **permitted** |
| `S=~/.drm-harness/ux-approval; rm -rf "$S"` | same | same | **permitted** |
| `cd ~/.drm-harness/ux-approval && rm x.json` | same | same | **permitted** |
| `cd ~/.drm-harness && rm -rf ux-approval/*` | same | same | **permitted** |
| `rm $(echo x) ~/.drm-harness/ux-approval/*.json` | same | same | **permitted** |

  ORCHESTRATOR TO CONFIRM each row with a failing test before the edit.
- Required fix: a pure function, for example `Test-UxWriteBoundaryStoreNamed -CommandText -StoreRoot`. When a command has at least one unresolvable record, the entry file calls it. On a match, the entry file adds one target whose `AbsolutePath` is the store root. The unchanged receipt-store class then refuses with `UX_BOUNDARY_RECEIPT_STORE_WRITE` in every state, with no run included.
- Matching rule: remove quotes and backslashes, change no case, and take the two last segments from `StoreRoot`. Match the joined form `.drm-harness/ux-approval` as whole segments. For the split `cd` form, match when both `.drm-harness` and `ux-approval` occur as whole segments.
  - Do not match `ux-approval` alone: `.claude/lib/ux-approval/` is repository code.
  - `ux-approval-fixture-sibling` must not match; existing tests pin that the sibling is not the store.
  - A text with both `.drm-harness` and `.claude/lib/ux-approval` matches in error. Exclude a `ux-approval` segment that follows `lib/`.
- Cost: a text that reads the store and writes to a hidden target is also refused, with no run too. Rule S already treats every word of a text that cannot be read in this way.
- Not detected: a literal parent (`rm -rf ~/.drm-harness`), a path held wholly in a variable set elsewhere, and a script file. These stay policy-level limits. AC-4 covers a text that "names the store", so they are outside it.

### The four AC-2 commands (inference from the reader; ORCHESTRATOR TO CONFIRM)

| Command | Targets | Expected output at four gates |
|---|---|---|
| `mkdir -p "$OUT/x"` | one unresolvable record (variable) | none |
| `npm test > "$LOG" 2>&1` | one unresolvable record (redirection, variable); uncovered form `package-script` | the `UX_WRITE_BOUNDARY_UNCOVERED:` context and no deny |
| `rm -rf build/*.tmp` | one unresolvable record (glob) | none |
| heredoc to `"$TMPDIR/a.txt"` with a quoted delimiter | one unresolvable record (redirection, variable); the body is not read | none |

Tests must assert the absence of a deny, not empty output, because of the second row.

### Help text and size

- Policy file: the DD-8 table and the text after it, the "Uncovered classes" sentence "On a modelled write command such an operand is denied while a run is active", `.PARAMETER Target`, and the new parameter. Name #1386 as the exception to AC-36 of #1327.
- Both entry files: the "Covered tools" paragraph and the same "Uncovered classes" sentence.
- The three reader files hold that sentence too. They belong to #1385; do not edit them. Report the incomplete sentence to #1385.
- The policy file has 468 lines, and `ux-write-boundary.Parity.Tests.ps1` test `keeps <Twin> below 500 lines` is a gate for it. If the helper does not fit, put it in the two entry files (366 and 386 lines). A new helper file would need manifest entries and is not recommended.

### Existing tests that assert refusal of a not-derivable target

Search for the code string found five files: the two below for each runtime, and the policy test.

| Test | Fixture scope | Disposition |
|---|---|---|
| `enforce-ux-write-boundary.Targets.Tests.ps1`, `AC-36 denies <Kind>` (Claude and Codex) | production | change to `preview` |
| same file, `denies rm on a production path after <Fragment> during a run` | production | change to `preview`; the not-derivable code must stay the first code: ORCHESTRATOR TO CONFIRM |
| same file, `denies with exactly <Code>` | none | unchanged |
| `enforce-ux-write-boundary.Tests.ps1`, `denies <Form> <StateCase> with <Code>` (Claude and Codex) | production for every "with a run" row | use `preview` for the `$notDerivable` rows, keep production for store rows |
| `ux-write-boundary-policy.Tests.ps1`, `denies a target with a forced code only while a run is active` | default | unchanged, because the switch defaults to false |

`UxAcceptance.WriteBoundaries.Tests.ps1` has no match for the code string.

## Question 3: AC-6, Adapter Input File

### Gate decisions (verified in both gates and the shared cleanup file)

| Write in the temporary folder | Ready checkpoint | No ready checkpoint |
|---|---|---|
| `.txt`, Claude `Write`; Codex `Write` or `apply_patch` | allowed | allowed; not an implementation path, so no checkpoint is read |
| `.json`, Claude `Write`; Codex `Write` | allowed | **allowed by the scratch rule**, when its conditions hold |
| `.json`, Codex `apply_patch` | allowed | **refused**; the patch leg admits only the cleanup manifest |

- The scratch rule is `Test-OrchestrationCleanupScratchWrite` with `Test-CleanupScratchPath` (issue #1026). It refuses when the worktree listing fails or is empty, when any registered worktree lies under a temporary root, and when the path is not absolute. An epic-scope deny or an unresolved target comes before it.
- Finding 3 is therefore partly wrong: in the usual Claude case the `.json` write is allowed. It holds in the cases above and for Codex `apply_patch`.
- A ready checkpoint does not override an epic-scope deny for `.json`. `.txt` does not reach that decision.

### Accepted form

- Use a `.txt` file that holds one JSON object, in a folder under the temporary folder of the operating system. Example name: `observation.txt`.
- Verified: `Read-UxAdapterJson` in `Invoke-UxPenpotAdapter.ps1` resolves the path, reads bytes with `Read-UxEvidenceBytes`, and parses the content. It checks no extension, name, or location. The adapter needs no code change.
- `-ExportPath` is the third file parameter. It takes a repository-relative SVG file, and `.svg` is not an implementation extension. No change.
- The write boundary does not refuse the file: a literal path outside the worktree gives no state code.

### Test seams

- Adapter: mock `Read-UxEvidenceBytes` from an in-memory table keyed by file name, as `Invoke-UxPenpotAdapter.Tests.ps1` does.
- Gate: dot-source the gate and use the mocks of `enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1` (listing, temporary root, and checkpoint seams). One variable holds the name for both calls.
- Use no ready checkpoint and a listing with a worktree under the temporary root. `.json` is then refused and `.txt` allowed, so the test shows why the form matters. Load the Codex gate in a separate `Describe` or file, because both gates define the same function names.

### Places that name the form

- `.agents/skills/ux-design/SKILL.md`, `## Visual Evidence`, item `Penpot input files` (source) and three copies. Its reason is imprecise too: it speaks only of `.dev/ux/`.
- `.claude/lib/ux-evidence/penpot-live-check-runbook.md`, `## 3. Write observations` and the payload step of `## 5. One reversible change`, and two copies.
- Help of `Invoke-UxPenpotAdapter.ps1`: `.PARAMETER ObservationPath`, `.PARAMETER PayloadPath`, `.EXAMPLE` (`observation.json`), and two copies.
- `docs/ux-gated-workflow.md` does not name the form. No change.

## Question 4: AC-7, Codex Agent Names

- Verified: the SubagentStart matcher and the SubagentStop matcher of the routing validator in `.codex/config.toml` hold the alternative `-c`. It covers `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` with the suffixes `-c1`, `-c2`, `-c3`, `-c4`, and `-c3-elevated`. The three base names match no alternative.
- `Test-CodexRoutedAgentType` also recognizes only the suffix for these agents. A base-name start is not attested, and its tool calls and stop are not checked.
- Edit the item `Codex profile` in `## Model Routing` of `.agents/skills/ux-orchestrate/SKILL.md`. State that only these generated profiles may be started on Codex, and that the base names are not covered by the matchers or the routing checks. Base names elsewhere in the skill then mean the role.
- `ux-design` starts no agent. No change for AC-7.
- Pins in `ux-skills-and-agents-contract.Tests.ps1`: `lists the four Claude routing steps in order in Model Routing` (labels in order, token `<agent>-c<n>`) and `names the ux-state routing keys in Model Routing`. Keep the label and the token, and add no new label between them.

## Question 5: AC-5 and AC-8, User Guide and Other Statements

- AC-5: `docs/ux-gated-workflow.md`, the `Write-boundary hook` item of `## Mechanically Enforced`, and `## Uncovered Write Paths`. State that a target that cannot be derived is refused while a run is active until all four gates are approved, and that the store stays refused.
- AC-8: a new short section, for example `## Setup in a Destination`, with the line `.dev/ux/** -text`, the reason (an approval is bound to file bytes, and line-ending conversion at checkout changes them), and "The effect was not tested."
- Both edits are outside the UX-12 (`Penpot`) item of `## Limits`.
- `issue.md` already states the AC-36 exception in `## Suspected Cause / Notes`. That part of AC-5 is met.
- Another authored statement: the `Bash form` item in `## Library Use` of `ux-orchestrate` says that the boundary denies an unresolved text with an output operator. Add "until all four gates are approved". Keep the tokens `-Command`, `single-quoted`, and `no output redirection`.
- `ux-approve` `## Uncovered Paths` and `ux-implementation-handoff` list uncovered classes and do not state the refusal. No change.

## Question 6: Generation and Mirrors

| File to edit | Copies | How |
|---|---|---|
| `.codex/hooks/record-subagent-routing-attestation.ps1` | codex bundle | hand copy, byte-identical |
| `.claude/hooks/ux-write-boundary-policy.ps1` | `.codex/hooks` and both bundles | hand copy; one hash in four locations (`AC-41 has one hash for <Twin> in every location`) |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | claude bundle | hand copy |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | codex bundle | hand copy; differs from the Claude file |
| `.agents/skills/ux-design/SKILL.md`, `ux-orchestrate/SKILL.md` | `.claude/skills` and claude bundle (generated); codex bundle (hand copy) | `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, then `-Check` |
| adapter script and runbook in `.claude/lib/ux-evidence/` | claude bundle and `extensions/drm-harness/resources/lib/ux-evidence/` | hand copy |
| `docs/ux-gated-workflow.md` | none found in the bundles | direct edit |

- `ux-orchestrate.substitutions.json` uses exact text. None of its three `find` texts is in the items to edit.
- "Hand copy" for the hooks and libraries is an inference: the generator modules hold no surface for them. The codex bundle skill copy is also not in the map of `HarnessSkillMirror.psm1`. ORCHESTRATOR TO CONFIRM with the parity tests after the copy.
- No new production file is proposed, so no pack-manifest or parity-matrix entry is needed.

## Question 7: Test Selection

### Existing tests to run

- Codex attestation: the files named under Question 1, and `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`.
- Write boundary: all `tests/scripts/{claude,codex}-hooks/*ux-write-boundary*.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, both `hook-dependency-failure.*.Tests.ps1`, the `PreToolUseDispatch` parity tests, and `tests/scripts/ux-workflow/acceptance/*.Tests.ps1`.
- Skills and adapter: `tests/scripts/claude-runtime/ux-*.Tests.ps1`, `tests/scripts/claude-lib/ux-evidence/*.Tests.ps1`, and the harness repository-gate tests under `tests/scripts/harness*`.
- pytest: `test_push_down_codex_ux_evidence_virtual_directory.py`, `test_ux_epic_pack_manifest_placement.py`, and the `test_push_down_*_resource_contracts.py` files.
- Jest: `codex-agents-ux-evidence-directory.test.ts` and `codex-only-ux-install.test.ts`.

### New test files (not shared with #1385)

| File under `tests/scripts/` | Covers |
|---|---|
| `codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1` | AC-1: valid, missing, wrong agent, wrong profile, wrong model, malformed; precedence of the existing files |
| `claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | AC-2 to AC-4, Claude |
| `codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1` | AC-2 to AC-4, Codex |
| `claude-hooks/ux-write-boundary-policy.ApprovedGates.Tests.ps1` | the switch and the naming function: near misses and every state |
| `claude-lib/ux-evidence/Invoke-UxPenpotAdapter.InputFileForm.Tests.ps1` | AC-6 |
| `claude-runtime/ux-review-corrections-text-contract.Tests.ps1` | AC-5 to AC-8 text in every copy |

- The AC-1 test must use the real `Get-CodexSubagentAttestation`, not the mock of the existing command test. Otherwise it proves only that the file was read.
- The fixture functions of the boundary tests accept only scope presets. The new files need a status per gate: each of the four gates as `not_started`, `in_review`, `stale`, and `reopened`.
- All fixtures are synthetic and labeled as fixtures. No test creates a file or a real approval receipt.

## Requirements Mapping

| AC | Change | Evidence |
|---|---|---|
| AC-1 | one name in the recorder list; bundle copy | new attestation tests; hook table above |
| AC-2, AC-3 | gate value in both entry files; switch in the policy | new boundary tests; scope change in existing rows |
| AC-4 | store-naming function and target | store rows in every state, both runtimes |
| AC-5 | help blocks, user guide | text contract test |
| AC-6 | skill, runbook, adapter help | joint gate and adapter test |
| AC-7, AC-8 | `ux-orchestrate` item; user guide section | text contract test |

Order: failing tests, AC-1, then AC-4 before AC-2 so that no commit opens the store, then texts, copies, and generation.

## Files Shared With Issue 1385

- `docs/ux-gated-workflow.md`: different items.
- `enforce-ux-write-boundary.Tests.ps1`, Claude and Codex: only the scope of the not-derivable rows changes here; this is a required change of an existing assertion.
- `enforce-ux-write-boundary.Targets.Tests.ps1`, Claude and Codex: possibly shared; two scope changes here.
- Not edited here, but dependent: the reader files. A change of their record kinds or words by #1385 can change the AC-2 and AC-4 results, so #1385 must run the new ApprovedGates tests.

## Automation Feasibility

Every step can be done by agents with repository tools. No human step, credential, live Penpot session, or Codex session is needed. The MS-12 exception is already on the owner's list and needs no action in this run. An end-to-end start of a UX agent on Codex is not tested; the hook tests replace it.

## Pre-Mortem

- Review checklists: a reviewer could find AC-4 unmet because a glob, variable, or `cd` form opens the store at four gates. The plan must add the store-naming check and every row of the AC-4 table on both runtimes.
- Coverage: the new branches exist in the Claude and Codex copies, and one could stay below the changed-line requirement. Each runtime needs its own ApprovedGates test file.
- Mirror parity: a missed hook, library, or codex bundle skill copy fails the hash or push-down tests. Copy after the last edit, run the generator with `-Check`, and run the parity tests.
- File size: the policy file has 468 lines and its parity test requires fewer than 500. Keep the edit within that limit, or put the helper in the entry files.
- Test isolation: loading both gates in one scope replaces functions, and the real state file, temporary root, or user profile could be read. Load each runtime separately and use in-memory seams for all of these.
- CI-only behavior: temporary roots and worktree locations differ on CI and Windows, and a worktree under a temporary root changes the scratch rule. Mock the listing and the temporary root; do not assert on the host values.
- Evidence: a record could claim "current" approval or a tested `.gitattributes` effect without support. State the recorded-status meaning, keep "not tested" in the guide, and store the failing-first output under `evidence/regression-testing/` of this feature folder.

## Orchestrator Addendum

This section takes precedence over the text above it. A scratch probe ran `Invoke-UxWriteBoundaryDecision` of both runtimes with the fixture seams of the Targets test files, for the states no run, scope `none`, and four gates approved. The two runtimes gave equal results.

- Confirmed: every row of the AC-4 table is refused with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active and is not refused with no run. The four AC-2 commands are refused with the same code in both run states.
- Two more texts lose their only protection through AC-2: `rm -rf ~/.drm-harness/*` and `rm -rf ~/.drm-harness/ux-approva?/x`.
- Decision D1, store-naming rule. It replaces the matching rule above. A command text with at least one unresolvable record names the store when it holds the name of the parent folder of the store root (`.drm-harness`) as a whole path segment. The function reads that name from `StoreRoot`. It tests the text in two forms, after removal of line continuations and quotes: once with each backslash as `/`, once with each backslash removed. This one rule covers the joined, split (`cd`), variable, and glob rows, so no exclusion for `lib/` is needed. `.drm-harness-other` and `drm-harness` do not match. When `StoreRoot` is empty, the result is false.
- Decision D2, effect. On a match, and when no other store target was found for the text, the entry file adds one target whose absolute path is the store root. The unchanged class test then refuses with `UX_BOUNDARY_RECEIPT_STORE_WRITE` in every state, no run included. Accepted cost: a text that reads the store and also holds a target that cannot be derived is refused.
- Decision D3, place. The function `Test-UxWriteBoundaryEntryStoreNamed` stands beside `Resolve-UxWriteBoundaryEntryStoreOperand` in both entry files, because the policy file is near its limit of 499 lines. A test compares the function text of the two entry files.
- Decision D4, residual limits, to state in the help block and the user guide: a path held wholly in a variable set elsewhere, a glob in the folder name itself (`~/.drm-harn*`), a script file, and the literal parent folder `rm -rf ~/.drm-harness`, which is not refused today. These texts do not name the store, so AC-4 does not cover them.
- Decision D5: the parameter is the switch `EveryGateApproved`, as proposed above, for exactly G1 to G4, each with the recorded status `approved`. "Current" means that no recorded status is `stale` or `reopened`. `reopened` is the status that the issue calls revoked; the text `revoked` is an unknown status and gives the state `invalid`. Both are tested.
- Decision D6, baseline. `## Phase 0 Requirements` of the `atomic-plan-contract` skill keeps the local baseline run for a child with `child_ci: integration_only`, and the contract admits a citation in place of the run only for a remediation plan. The recorded final runs of #1330 also hold no per-file figure for the files that this item changes. Pester therefore gets one local baseline run. No Python or TypeScript production file changes, so those two languages need no coverage baseline; the plan cites the final runs of #1330 as the reference for their counts.
- The issue text is corrected in its notes: finding 3 holds only when the scratch rule of the gate does not apply.
- Decision D7, AC-6. It replaces `### Accepted form`, item 4 of `## Recommended Approach`, and the rejection of `.json` above. The documented form stays a `.json` file that holds one JSON object, in a folder under the temporary folder of the operating system, outside every registered worktree. The unchanged Claude gate admits it through its scratch rule (#1026). No other extension is offered: the files are JSON, and another name would serve only to avoid the check. The texts name the refused cases (an epic scope, a registered worktree under the temporary folder, and Codex) and say that the step then needs a ready checkpoint. The joint test covers the admitted form and each refused case that can be tested in memory. The gate is not changed.
- Decision D8, AC-3. The entry passes an explicit value for the four gates to the policy. The tests cover the recorded statuses and an invalid state.
- Decision D9, work mode. The item is `full-bug`. `spec.md` holds AC-1 to AC-8 and is their only source.

## Numeric Derivation Evidence

This record supports the words "all four gates" in AC-2. Both searches ran with `git grep` over the tracked files of the worktree at the prepared head.

- Complete Family: G1, G2, G3, G4
- Exhaustive Search Scope: the whole repository worktree, every tracked PowerShell, TypeScript, and Python file outside tests and bundle copies
- Inclusion Rules: an identifier that the run state accepts as a key of the `gates` object
- Exclusion Rules: test files, feature records under `.dev`, bundle copies, and loops over a subset of the keys, which define no key
- Primary Search Strategy or Query Expression: read every quoted list that defines gate keys; `GATE_KEYS` in `_ux_state_gates.py` and in `ux-state-core.ts` and `$script:GateName` in `UxCommon.psm1` each hold G1, G2, G3, G4
- Primary Member Set: G1, G2, G3, G4
- Primary Count: 4
- Cross-check Search Strategy or Query Expression: count each distinct whole word of the letter G and one digit in every tracked file with `ux` in its path, test files and `.dev` records excluded; the distinct words are G1, G2, G3, G4 and no other digit occurs
- Cross-check Member Set: G1, G2, G3, G4
- Cross-check Count: 4
- Member-set Comparison: the two member sets are equal
