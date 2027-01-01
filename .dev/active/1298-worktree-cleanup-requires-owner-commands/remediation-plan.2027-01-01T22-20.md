# Remediation Plan: Worktree Cleanup Requires Owner Commands (Issue #1298, Cycle 1)

- Issue: 1298
- Work Mode: full-bug
- Remediation-Mode: proportionate
- Requirements source: `.dev/active/1298-worktree-cleanup-requires-owner-commands/remediation-inputs.2027-01-01T22-20.md` (F1, F2)
- Runtime tiers: pester=CURRENT pytest=CURRENT bats=CURRENT

## Conventions

- `<FEATURE>` is `.dev/active/1298-worktree-cleanup-requires-owner-commands`. `SCRATCH` is `<session scratchpad>/issue-1298/`. Evidence records the token, never a host path.
- Evidence files are `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- Hook files below `.claude/hooks/`: `SPURE-PS` is `hook-standalone-worktree-removal.ps1`, `SADAPT-PS` is `enforce-worktree-removal-gate-standalone.ps1`, `PADAPT-PS` is `enforce-worktree-removal-gate-planner.ps1`. Each has one copy below `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, changed in the same task.
- Suites below `tests/scripts/claude-hooks/`:
  - `SPURE` is `hook-standalone-worktree-removal.Tests.ps1`; `SADAPT` is `enforce-worktree-removal-gate-standalone.Tests.ps1`; `ADAPT` is `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`; `EPIC` is `enforce-worktree-removal-gate-planner.Tests.ps1`.
  - `SSTATE` is `enforce-worktree-removal-gate-standalone.State.Tests.ps1` and `PSTATE` is `enforce-worktree-removal-gate-planner.State.Tests.ps1`. Both are new, so that the existing suites stay small.
  - `GATE-ST` is both `*-worktree-removal-gate.Standalone.Tests.ps1` suites; `GATE-PW` is both `*-worktree-removal-gate.PlannerWorktree.Tests.ps1` suites.
  - `ISOLATION` is all `enforce-gate-suites.EpicStateIsolation*.Tests.ps1` suites.
- Tool routes follow the `execution-environment` skill. Suites run through the launcher with `-TestPath`. Each Phase 1 task before the gate ends with a task check over its selection, recorded in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`.
- The `## Do Not Do` list of the requirements source is binding.
- Batch budget: three hook files and three copies exceed the direct-mode cap, so execution needs the remediation route recorded in the checkpoint (`## Batch Budget` of the `execution-environment` skill). If a hook refuses a write, stop and report the exact text; do not write the file by another route.

## Design Decisions

### D1. Absent, unreadable, and undetermined state

`Get-WorktreeRunCheckpointText` returns `$null` both for an absent and for an unreadable file, and it may not change. `SADAPT-PS`, which `PADAPT-PS` already loads, gains these functions:

- `Get-RemovalGateStatePresence -Path`: `Absent`, `Present`, or `Unknown`. It reads the file attributes only. Only `FileNotFoundException` and `DirectoryNotFoundException` give `Absent`; every other exception gives `Unknown`.
- `Get-RemovalGateStateRead -Path` (the mockable seam): an object with `Presence` and `Text`. The text comes from `Get-WorktreeRunCheckpointText` and is read only for `Present`.
- `Get-RemovalGateLiveRoot -SessionRoot` (the mockable seam): the result of `Get-WorktreeItemLiveRoot`, assigned before it is enumerated.
- `Get-RemovalGateStateDefect -Listing -SessionRoot -RelativePath -AdditionalPath`: `$null`, or the first refusal detail. Only `Absent`, and `Present` with text that is a JSON object, pass. `Unknown`, `Present` with `$null` or empty text, and text that is not a JSON object refuse, so mode 000, a directory at the path, a broken link, and a file removed between the two reads all refuse.

`SPURE-PS` gains two pure functions: `Test-RemovalGateJsonObject -Text` (tests for an array first) and `Get-RemovalGateNestedRoot -Listing -WorktreePath`.

The presence read names none of the read primitives that `Get-EpicStateFileSeamCensus` counts, and the new functions are not in `PADAPT-PS`, because `EPIC` pins the calls of the two module functions in that file.

### D2. Roots examined

- The live roots, plus every root of the porcelain listing already collected. No git call is added.
- An empty result, a result with only blank entries, or an exception from the live-root seam refuses with `the live worktree roots could not be listed`.
- The resolver silently drops a root whose `.git` entry it cannot read. A listed root outside the live set therefore refuses unless its checkpoint is `Absent`, even when the file is valid, because no record query examined it. A prunable root without a directory gives `Absent`.
- Details: `the checkpoint '<path>' cannot be read as a JSON object`, and `the checkpoint '<path>' lies below a worktree root that the record queries did not examine`.

### D3. State that each branch examines

| State read | Standalone | Parallel planning record |
|---|---|---|
| `epic-orchestrator-state.json`, `parallel-orchestrator-state.json` at every root | New `RUN_RECORDED` | New `IN_USE` |
| `epic-planner-state.json`, `parallel-planner-state.json` at every root | Not used by this branch | New `IN_USE`: a second record for the target cannot be excluded |
| The target's own `orchestrator-state.json` | Unreadable gives `NoRecord`, which is not an allow; unparseable gives `CHECKPOINT_INVALID`. Unchanged. | New `IN_USE`, read by its direct path, because U4 sees the target only when it is a live root |
| `orchestrator-state.json` of other roots | Not used | Not used for the decision |
| Worktree listing | `GIT_FAILED` on failure. Unchanged. | `GIT_FAILED` on failure. Unchanged. |
| Main checkout root | `$null` in the resolver only when no live root has a `.git` directory. Unchanged: a relative recorded path is still compared with the root that holds the checkpoint, the pull request query does not use the root, and an unreadable main `.git` makes the listing fail. | Taken from the listing. Unchanged. |

A readable JSON object with another `route_id` is not unreadable and contributes no record, as AC-4 states.

### D4. Nested roots (F1)

`Get-RemovalGateNestedRoot` takes every `worktree ` line of the raw listing, because `ConvertFrom-PlannerWorktreePorcelain` drops bare entries. It returns each root that the target encloses (`Test-PlannerWorktreePathEnclosure`, which compares whole path segments) and does not equal (`Test-PlannerWorktreePathEqual`). Clean state, a lock, and presence on disk are not considered. Detail: `the worktree contains the registered worktree '<path>'`, with the first root found.

### D5. Order, and what stays unchanged

- Standalone: the nested check follows the existing step 7 and precedes `LOCKED`. In step 9 the four queries run first and keep their text; the state check runs only when all four report `NoTarget`, and its detail is carried in the new fact `RunRecordDetail`.
- Parallel planning record: when exactly one parallel record matches and the pure decision after U1 to U6 is `Pending`, the nested check runs, then the state check, before any git call on the target. Every earlier refusal keeps its code and text.
- Epic planner records never reach the new checks (I4). `hook-planner-worktree-removal.ps1` and `hook-planner-worktree-removal-parallel.ps1` are not edited.
- A target without a record and without a per-feature checkpoint never reaches the new seams, so its deny text stays byte-identical even when a run checkpoint is unreadable (I3).

## Pre-Mortem

- Review checklists: the self-review covers the checklists, `Superseded statements` (the U4 and U6 descriptions, both adapter headers, the help of `Test-StandaloneWorktreeRunRecorded`), and `Multi-runtime edge values` (null, empty, blank, array, and scalar text; trailing slash; letter case of a path).
- Coverage: [P1-T6] reads the line coverage of the three hook files from one run. At least 85% per file is required, without a decrease, and no changed line may be uncovered.
- Mirror parity: each copy changes with its source and is compared with `cmp`. The shared planner file is not edited and stays identical in its four locations.
- File size: each changed file stays below 500 lines. New state rows go to two new suites.
- Test isolation: rows use synthetic paths and in-memory mocks, without a temporary file. `Register-EpicStateBaselineMock` mocks both new seams, so no suite reads the state of the host.
- CI-only behavior: Windows results come from CI. The presence function depends only on .NET exception types, and no row asserts a host path.
- Evidence: fail-before, pass-after, probe, and gate records are written only below `<FEATURE>/evidence/`.

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PowerShell static baseline (formatter check and analyzer, run directly on each PowerShell file of `## Write Set` that exists before this cycle) in `<FEATURE>/evidence/baseline/remediation-powershell-static.<timestamp>.md`.
  - Acceptance: both results have exit code 0. The file cites the existing `Phase 0 baseline` artifacts `<FEATURE>/evidence/baseline/ci-baseline.pester.2027-01-01T19-57.md`, `ci-baseline.pytest.2027-01-01T19-57.md`, and `bats-baseline.2027-01-01T19-46.md`, and `<FEATURE>/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md` for the coverage before this cycle. No suite runs in this phase.

### Phase 1 — Corrections

- [x] [P1-T1] [expect-fail] Add the denied rows R-001 to R-005, R-012 to R-014, R-016, R-022 to R-024, R-026, and R-029 to R-031 to `SSTATE`, `PSTATE`, `GATE-ST`, and `GATE-PW`, add both seam mocks to `Register-EpicStateBaselineMock` in `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1`, and change row R-115 in `ADAPT`.
  - Mocks: the baseline state read is `Absent`, and the baseline live root is `/synthetic-worktrees/main`. A mock of a new function is registered only when the function exists, so that each row fails on its decision and not on a missing command. `SADAPT`, `ADAPT`, and `EPIC` register both mocks as well.
  - R-012 runs the real resolver: `Get-WorktreeRunCheckpointText`, `Get-WorktreeItemLiveRoot`, and `Get-WorktreeRunMainCheckoutRoot` are mocked in the scope of `WorktreeRunResolution`, and `Resolve-StandaloneWorktreeRunRecord` is not mocked.
  - R-115: the case `an unparseable checkpoint` leaves `U6 does not refuse for <Case>` and becomes `refuses an unparseable parallel-orchestrator checkpoint of a parallel record`. A comment states the reason: F2 requires a refusal by the adapter, while the pure U6 fact stays false. The other two cases do not change.
  - Selection: `SSTATE`, `PSTATE`, `SADAPT`, `ADAPT`, `EPIC`, `GATE-ST`, `GATE-PW`, and `ISOLATION`.
  - Acceptance: every listed row and the changed R-115 row fail because the outcome is Allow; all other rows pass. `<FEATURE>/evidence/regression-testing/remediation-fail-before.<timestamp>.md` names the result of each row.
- [x] [P1-T2] Correct the standalone branch in `.claude/hooks/hook-standalone-worktree-removal.ps1` and `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` and their two bundle copies, per D1 to D5, and add the rows R-006 to R-011, R-015, R-017 to R-021, R-035 to R-037, R-039, and R-040.
  - The pure decision reads the new facts `NestedRoot` and `RunRecordDetail`. `Add-StandaloneWorktreeFact` keeps the raw listing for the state check.
  - `$script:ExpectedFunction` in `SPURE` gains the two pure functions. The header of `SADAPT-PS` names the two new seams, and the help of `Test-StandaloneWorktreeRunRecorded` states that the state check covers unreadable text.
  - Selection: `SPURE`, `SADAPT`, `SSTATE`, `GATE-ST`, and `ISOLATION`.
  - Acceptance: every standalone row of [P1-T1] and of this task passes; no existing assertion changes, except the function list; both copies are identical to their sources.
- [x] [P1-T3] Correct the parallel-record branch in `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` and its bundle copy, per D1 to D5, and add the rows R-025, R-027, R-028, R-032 to R-034, R-038, PF-001, and PF-002.
  - The checks are placed in `Get-PlannerWorktreeRemovalTargetDecision` directly before `Invoke-PlannerWorktreeTargetGitCheck`, under the condition that one parallel record matches. The refusal uses `Get-PlannerWorktreeOutcome` with `IN_USE`. The header states both refusals and that they apply to parallel records only.
  - Selection: `PSTATE`, `ADAPT`, `EPIC`, `GATE-PW`, `hook-planner-worktree-removal.Tests.ps1`, `hook-planner-worktree-removal-parallel.Tests.ps1`, and `ISOLATION`.
  - Acceptance: every row of [P1-T1] and of this task passes, recorded per row in `<FEATURE>/evidence/regression-testing/remediation-pass-after.<timestamp>.md`; `EPIC` passes without a changed assertion; the copy is identical; the four copies of `hook-planner-worktree-removal.ps1` have no diff against the reviewed head.
- [x] [P1-T4] Update the technical text of `.dev/active/1298-worktree-cleanup-requires-owner-commands/spec.md` to D2 to D5.
  - Change: condition 7 of `### Named parallel planning worktree (removal)`; condition 4 of `### Detached parallel planning worktree (removal)`; conditions 8 and 10 of `### Standalone worktree (removal)`; steps 7 and 9 of the table `**C, standalone decision order (first applicable outcome wins):**`; and the U6 text of the adapter and of `Get-PlannerWorktreeParallelItemFact`, which keeps `false` for unparseable text and adds that the adapter refuses for a parallel record.
  - Selection: `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1`.
  - Acceptance: the text states each new refusal, its code, and its order, and that epic records are unaffected; the diff of `spec.md` contains no acceptance-criterion line.
- [x] [P1-T5] Repeat probes 1 to 12 of `## Appendix B: Toolchain Commands Reference` of `policy-audit.2027-01-01T22-20.md` with both real gate scripts and a throwaway repository below `SCRATCH`, and record the table in `<FEATURE>/evidence/qa-gates/remediation-probes.<timestamp>.md`.
  - Additional probes: 13, sibling worktrees only, one with a shared name prefix; 14, a registered inner worktree whose directory is missing; 15, a second planner checkpoint that is truncated; 16, an epic planner record with a truncated parallel checkpoint; 17, an unrecorded target with a truncated run checkpoint.
  - Acceptance: probes 1, 9, 13, and 16 allow. Probes 5 and 6 deny with `STANDALONE_WORKTREE_RUN_RECORDED`, 7, 8, and 14 with `STANDALONE_WORKTREE_IN_USE`, and 11, 12, and 15 with `PLANNER_WORKTREE_IN_USE`, each naming the path. Probes 2, 3, 4, and 10 deny as before. Probe 17 denies with the text of the reviewed head. Only the gate payload is evaluated: no worktree is removed, and no worktree of this repository is touched.
- [x] [P1-T6] [phase-gate] Run the one remediation gate and record it in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Stages 1 to 6 run repository wide, including `Invoke-Formatter` and `Invoke-ScriptAnalyzer` directly on each changed PowerShell file, `scripts/harness-generation/Invoke-HarnessGeneration.ps1` in check mode, and `cmp` of the three changed hook files with their copies.
  - Unit stage in coverage mode: Pester over the union of the selections of [P1-T1] to [P1-T4], all `tests/scripts/claude-hooks/enforce-*-worktree-removal-gate*.Tests.ps1` suites, and, below `tests/scripts/codex-hooks/`, `enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1`, `enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, and `cross-tree-helper-identity.Tests.ps1`; pytest over `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`.
  - Acceptance: every stage passes in one pass with zero failures. Line coverage is at least 85% for each of the three hook files, is not below the value in `<FEATURE>/evidence/qa-gates/coverage-comparison.2027-01-01T21-53.md`, and leaves no changed line uncovered. A failure or a rewritten file restarts the gate from stage 1 after the fix.

### Phase 2 — Self-Review

- [x] [P2-T1] Perform the self-review of the whole branch diff against the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Method: load the checklists with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`. Include the rows named in the Pre-Mortem bullet `Review checklists`, one row that compares each line of the D3 table with the corrected code, and one row that compares the files changed in this cycle with `## Write Set`.
  - Acceptance: every row is PASS or N/A with a reason. A FAIL row is fixed, [P1-T5] and [P1-T6] are run again, and the row is reviewed again.

## Requirement Test Inventory

- R-001 | F1.1: both gates deny a standalone target that contains a registered worktree | P1-T1, P1-T2 | TEST: GATE-ST `denies a standalone worktree that contains a registered worktree`
- R-002 | F1.1: both gates deny a parallel planning worktree that contains a registered worktree | P1-T1, P1-T3 | TEST: GATE-PW `denies a parallel planning worktree that contains a registered worktree`
- R-003 | F1.1: standalone refuses IN_USE and names the inner path | P1-T1, P1-T2 | TEST: SSTATE `refuses IN_USE and names the inner worktree`
- R-004 | F1.1: a named and a detached parallel record refuse IN_USE and name the inner path | P1-T1, P1-T3 | TEST: PSTATE `refuses IN_USE and names the inner worktree for a <Kind> record`
- R-005 | F1.2: a clean, locked, prunable, or bare inner entry refuses in both branches | P1-T1, P1-T2, P1-T3 | TEST: SSTATE and PSTATE `refuses for a <State> inner worktree`
- R-006 | F1.3: standalone with sibling worktrees only is allowed | P1-T2 | TEST: SSTATE `allows a target with sibling worktrees only`
- R-007 | F1.3: standalone with a root that shares a name prefix is allowed | P1-T2 | TEST: SSTATE `allows a target whose sibling shares its name prefix`
- R-008 | D4: the pure function excludes the target itself, also with a trailing slash | P1-T2 | TEST: SPURE `nested root excludes the target for <Form>`
- R-009 | D4: the pure function returns no root for an empty listing | P1-T2 | TEST: SPURE `nested root is empty for an empty listing`
- R-010 | D5: the nested refusal precedes LOCKED and follows the main-checkout refusal | P1-T2 | TEST: SPURE `evaluates the nested root between IN_USE and LOCKED`
- R-011 | F1: the nested refusal makes only the listing call | P1-T2 | TEST: SSTATE `starts no git on a target with an inner worktree`
- R-012 | F2.1: a truncated checkpoint of each kind refuses RUN_RECORDED with the real resolver | P1-T1, P1-T2 | TEST: SSTATE `refuses RUN_RECORDED through the real resolver for a truncated <Kind> checkpoint`
- R-013 | F2.1: both gates deny a standalone target with a truncated checkpoint of each kind | P1-T1, P1-T2 | TEST: GATE-ST `denies a standalone worktree with a truncated <Kind> checkpoint`
- R-014 | F2.1: a present checkpoint with null, empty, array, scalar, or JSON null text refuses and names the file | P1-T1, P1-T2 | TEST: SSTATE `refuses RUN_RECORDED and names the file for <Text> text`
- R-015 | D1: an undetermined presence refuses in the standalone branch | P1-T2 | TEST: SSTATE `refuses RUN_RECORDED when the presence is Unknown`
- R-016 | F2.1: a defect below a second live root refuses in the standalone branch | P1-T1, P1-T2 | TEST: SSTATE `refuses for a truncated checkpoint below the second live root`
- R-017 | F2.3: absent checkpoints permit the standalone removal | P1-T2 | TEST: SSTATE `allows when every run checkpoint is absent`
- R-018 | D3: a readable object without a record of the target permits the standalone removal | P1-T2 | TEST: SSTATE `allows with readable run checkpoints that do not record the target`
- R-019 | D2: an empty, blank, or thrown live-root result refuses in the standalone branch | P1-T2 | TEST: SSTATE `refuses when the live-root listing is <Case>`
- R-020 | D2: a listed root outside the live set refuses when its checkpoint is present and permits when it is absent | P1-T2 | TEST: SSTATE `decides <Outcome> for a listed root outside the live set with a <Presence> checkpoint`
- R-021 | D5: an intact record keeps the existing RUN_RECORDED text and reads no state | P1-T2 | TEST: SSTATE `keeps the recorded text and skips the state check when a query resolves`
- R-022 | F2.1: an unparseable parallel-orchestrator checkpoint refuses for a parallel record | P1-T1, P1-T3 | TEST: ADAPT `refuses an unparseable parallel-orchestrator checkpoint of a parallel record`
- R-023 | F2.1, D3: each of the four run and planner checkpoints refuses IN_USE and names the file when it is truncated | P1-T1, P1-T3 | TEST: PSTATE `refuses IN_USE for a truncated <File>`
- R-024 | F2.2: a target checkpoint that exists and cannot be read refuses for a parallel record | P1-T1, P1-T3 | TEST: PSTATE `refuses IN_USE for an unreadable target checkpoint`
- R-025 | F2.2: a present target checkpoint refuses when the target is not a live root | P1-T3 | TEST: PSTATE `refuses for a target checkpoint outside the live set`
- R-026 | F2.1: an unreadable file of each of the four kinds refuses for a parallel record | P1-T1, P1-T3 | TEST: PSTATE `refuses IN_USE for an unreadable <File>`
- R-027 | F2.3: absent checkpoints permit the removal of a parallel planning worktree | P1-T3 | TEST: PSTATE `allows when every other checkpoint is absent`
- R-028 | D1, D2: an undetermined presence, and an empty, blank, or thrown live-root result, refuse for a parallel record | P1-T3 | TEST: PSTATE `refuses IN_USE for <Case>`
- R-029 | F2.1: both gates deny a parallel record with a truncated parallel checkpoint | P1-T1, P1-T3 | TEST: GATE-PW `denies a parallel planning worktree with a truncated parallel checkpoint`
- R-030 | F2.2: both gates deny a parallel record with an unreadable target checkpoint | P1-T1, P1-T3 | TEST: GATE-PW `denies a parallel planning worktree with an unreadable target checkpoint`
- R-031 | F2.1: a defect below a second live root refuses for a parallel record | P1-T1, P1-T3 | TEST: PSTATE `refuses for a truncated checkpoint below the second live root`
- R-032 | F1.3: a parallel record with siblings only, or with a shared name prefix, is allowed | P1-T3 | TEST: PSTATE `allows a target with <Case>`
- R-033 | D5: earlier refusals keep their text, and a new refusal starts no git on the target | P1-T3 | TEST: PSTATE `keeps the <Code> refusal before the new checks` and `starts no git on the target for a new refusal`
- R-034 | F2.5, I4: an epic record is allowed with an inner worktree and with each truncated checkpoint, without a call of the new seams | P1-T3 | TEST: PSTATE `leaves an epic record unchanged for <Case>`
- R-035 | I3: an unrecorded target keeps its deny text when a run checkpoint is truncated, without a call of the new seams | P1-T2 | TEST: GATE-ST `keeps the deny text for an unrecorded target with a truncated run checkpoint`
- R-036 | D1: presence is Present for a tracked file, Absent for a missing file and for a missing directory, and Unknown for an invalid path | P1-T2 | TEST: SSTATE `presence is <Expected> for <Case>`
- R-037 | D1: the state read takes text only for a present file | P1-T2 | TEST: SSTATE `reads text only when the presence is Present`
- R-038 | F2.4: the pure U6 fact stays false for unparseable text | P1-T3 | TEST: the unparseable-text row of `hook-planner-worktree-removal-parallel.Tests.ps1`, unchanged
- R-039 | D1: the JSON-object test accepts an object and rejects null, empty, blank, truncated, array, scalar, and JSON null text | P1-T2 | TEST: SPURE `JSON object test is <Expected> for <Case>`
- R-040 | D1: the live-root seam returns each root of the module result as a separate entry | P1-T2 | TEST: SSTATE `live-root seam unwraps the module result`
- R-041 | The spec states the new refusals without a change of acceptance-criterion text | P1-T4 | NO-TEST: documentation; the scope and superseded-statement rows of P2-T1 are the evidence
- R-042 | Bundle copies are identical, and the shared planner file is identical in four locations | P1-T2, P1-T3, P1-T6 | TEST: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `legacy-codex-hook-contracts.Tests.ps1`
- R-043 | The real gates give the expected result for probes 1 to 17 | P1-T5 | NO-TEST: needs real git repositories, which unit tests may not create; the probe table is the evidence
- PF-001 | D2: a listed root outside the live set with a present checkpoint refuses for a parallel record | P1-T3 | TEST: PSTATE `refuses IN_USE for a listed root outside the live set`
- PF-002 | D3: readable run and planner checkpoints without a record of the target permit the removal for a parallel record | P1-T3 | TEST: PSTATE `allows with readable checkpoints that do not record the target`

## Write Set

- `.claude/hooks/hook-standalone-worktree-removal.ps1` (modify)
- `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (modify)
- `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-standalone-worktree-removal.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.State.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1` (modify, mock registration only)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.State.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` (modify)
- `.dev/active/1298-worktree-cleanup-requires-owner-commands/spec.md` (modify)
