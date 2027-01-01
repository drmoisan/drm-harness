# 2026-12-31-fast-merge-gate-denies-epic-planner-fan-in (Plan)

- **Issue:** #1331
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 0.2
- **Work mode:** full-bug; requirements source `spec.md` in this folder (AC-1 to AC-27)
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

**Fail-closed evidence rule:** If any required baseline artifact, QA artifact, or coverage-comparison artifact is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS. Do not mark evidence-backed work complete without the artifact.

**Terms**

- `<FEATURE>` is `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`. `SCRATCH` resolves to `<session scratchpad>/issue-1331/`.
- The *helper* is `enforce-epic-merge-gate-direct-planner.ps1`; the *leg* is `enforce-epic-merge-gate-direct.ps1`; the *gates* are the Claude and Codex `enforce-epic-merge-gate.ps1`.
- The *four hook folders* are `.claude/hooks/`, `.codex/hooks/`, and their copies below `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`.
- The *helper suites* are `enforce-epic-merge-gate-direct-planner.Tests.ps1` under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`. Each fixture entry is one `It` whose name starts with the entry id, so a quoted row id below names one test in each suite.
- The *gate suites* are `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`.
- Denial texts, stage orders, git arguments, and the brief sentence are those of `## Proposed Fix` in `spec.md`; "0017" is `.dev/engineering/process-reductions/0017-epic-fast-mode.md`.
- Tool routes, launchers, and command restrictions are those of the `execution-environment` skill. Task checks and phase gates follow `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill.

**Commit rule:** A change inside a region that a 0017 `Current` fence records updates that fence in the same task and the same commit, and the commit subject carries `reduction: 0017`. Each task is committed on its own after its check-off, so this rule applies to every task commit, not only to the phase-gate commit. `Prior` fences are never changed. The blocks of 0015, 0016, and 0018 quote none of the regions edited here; the ledger chain suite confirms this after each task that edits a recorded region.

## Pre-Mortem

- Review checklists: a reviewer could find a spec rule without a test. `## Requirement Test Inventory` maps each rule to a named test, and [P4-T7] walks the three review templates and the superseded-statement row before review.
- Coverage: each runtime copy is a separate coverage file, so a suite for one runtime only would leave the other copy uncovered. The helper suites drive both copies from one fixture, and [P4-T2] reads per-file coverage for both copies of the helper, leg, and gate.
- Mirror parity: the helper, leg, gates, manifests, and two skills have bundle copies, and the generator does not write the Codex bundle skill copies. [P2-T1], [P2-T2], [P3-T1], and [P3-T3] copy them in the editing task. [P3-T3] updates the execution-environment brief in all four byte-identical copies, including its contract-test list.
- File size: the leg starts at about 640 lines and is bounded at 700 by its parity suite, so all planner logic goes into the helper. Each new file targets fewer than 500 lines, and shared row logic lives in one cases helper.
- Test isolation: suites that load a gate must declare the epic-state baseline mocks. Tests inject every reader, mock `Invoke-DocsOnlyGitExe`, start no process, and create no temporary file. The parallel gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: the hook suites also run on Linux without coverage (`poshqc / PowerShell hook suites (Linux)`) and on Windows with coverage (the `poshqc / PowerShell QC` shards). Fixture roots are synthetic forward-slash paths, so results do not depend on the host. Integration and golden lanes run in CI only.
- Evidence: every artifact is written below `<FEATURE>/evidence/<kind>/` with an execution-time stamp, and each command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Size Justification

The plan holds 23 tasks and more than 250 lines. The fix spans two runtimes with bundle copies, two skills in two dialects, and a ledger entry that must change with its regions, so each phase needs its own copy, test, and gate tasks. The one-row-per-requirement inventory and the complete write set take more than half of the lines. Splitting the item would ship a gate without the skill procedure it requires, or the reverse.

### Phase 0 — Baseline Capture

- [ ] [P0-T1] Record the static baseline of the unchanged tree in `<FEATURE>/evidence/baseline/static-baseline.<timestamp>.md`: PoshQC format and analyze, Black, Ruff, and Pyright in check form, `Invoke-HarnessGeneration.ps1 -Check`, and the Codex agent variant generator check.
  - Acceptance: the artifact records each command, exit code, and finding count, and `git status --porcelain` is the same before and after the formatter run.
- [ ] [P0-T2] Record the Pester `Phase 0 baseline` with `Invoke-TestCadence.ps1 baseline`, which reads the CI run on the merge base of `origin/main` and `HEAD`.
  - Acceptance: a `ci-baseline.` artifact for `pester` under `<FEATURE>/evidence/baseline/` records pass and fail counts, repository coverage, per-file coverage of the existing leg and gate copies, and elapsed seconds. On `local-fallback`, one local `Invoke-PoshQCParallelTest` run supplies the same values with the reason code.
- [ ] [P0-T3] Record the pytest `Phase 0 baseline` under `<FEATURE>/evidence/baseline/` with `Invoke-TestCadence.ps1 baseline`.
  - Acceptance: a `ci-baseline.` artifact for `pytest` under `<FEATURE>/evidence/baseline/` records pass and fail counts, repository line and branch coverage, and elapsed seconds. On `local-fallback`, one local `pytest -n auto` coverage run supplies the same values with the reason code.

### Phase 1 — Fail-Before Regression

- [ ] [P1-T1] [expect-fail] Create both gate suites, `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`, with the incident row `INCIDENT-ADMIT`, and record that it fails on the unchanged hooks (AC-1).
  - Row: the planner checkpoint lies in the main checkout, the integration branch is checked out in a sibling worktree, and the canonical fan-in merge of a prepared child runs through `Invoke-EpicMergeGateDecision` or `Invoke-CodexEpicMergeDecision`. Expected result: allow.
  - The suites register the baseline mocks of `EpicStateIsolation.Baseline.Helpers.ps1` and the interception probe. The Codex suite passes `-ReadPlannerCheckpointText` only when the function exposes it, so the pre-fix failure is the stage T denial and not a parameter-binding error.
  - Acceptance: `<FEATURE>/evidence/regression-testing/incident-fail-before.<timestamp>.md` shows `INCIDENT-ADMIT` failing in both suites with the stage T text as the actual reason; every other test of both suites, and the `enforce-gate-suites.EpicStateIsolation.*` suites, pass.
- [ ] [P1-T2] [phase-gate] Run the phase gate inline and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`; commit the phase.
  - Acceptance: stages 1 to 6 pass, and the only unit failures are the two expected `INCIDENT-ADMIT` tests of [P1-T1], listed by name.

### Phase 2 — Planner Route, Wiring, and Hook Tests

- [ ] [P2-T1] Create the helper in the four hook folders and list it in both `pack-manifests/core.json` files directly after the leg.
  - Behavior: `Get-EpicMergeGateDirectPlannerDetail` evaluates orders 1 to 14 of the spec table and returns the unchanged stage T text, one `stage K<n>` text, or `$null` to admit. It sets `$ErrorActionPreference = 'Stop'` in function scope before it calls a reader, parses with `ConvertFrom-Json -NoEnumerate`, compares ordinally, and sends every git call through `Invoke-DocsOnlyGitExe`. A separate pure function parses the `diff-tree` records. The header states the seven residual risks of `## Risks & Mitigations`.
  - The helper reads no file and contains no `artifacts/` literal and no quoted script name. Update both `core.json` `Current` fences of 0017.
  - Acceptance: the four copies are byte-identical; `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, both resource-contract modules, and the ledger and chain suites pass.
- [ ] [P2-T2] Wire the helper into the leg (`.claude/hooks/enforce-epic-merge-gate-direct.ps1`) and both gates (`.claude/hooks/enforce-epic-merge-gate.ps1`, `.codex/hooks/enforce-epic-merge-gate.ps1`), and copy each to its other hook folders.
  - Leg: optional `[AllowNull()][scriptblock] $ReadPlannerCheckpointText` on `Get-EpicMergeGateDirectMergeDecision` and `Get-EpicMergeGateDirectStageDetail`; one helper call inside the null-`$epic` block for a merge or pull on a branch that matches the integration pattern; header text. Gates: one guarded dot-source line directly after the leg line, and the planner reader (`Get-EpicOrchestratorCheckpointContent -Path` on Claude, `$readPlanner` on Codex). `Invoke-CodexEpicMergeDecision` gains the optional parameter, which is not part of the condition that enables the leg.
  - Line bound: `.claude/hooks/enforce-epic-merge-gate.ps1` holds exactly 500 lines, and `session-root-reads-850.Constraints.Tests.ps1` (`keeps every changed file within the line cap`) allows at most 500. The dot-source line is therefore offset by joining one line of the gate's comment-based help, with its statements kept, and no test bound changes. `legacy-codex-hook-contracts.Tests.ps1` applies the same bound to the Codex gate, which has room.
  - Update the dot-source, parameter, leg-call, and reader `Current` fences of 0017. Existing asserting tests stay unchanged: both `enforce-epic-merge-gate-direct.Tests.ps1` suites and their decision table (the leg rows pass no planner reader, and the three gate rows that reach a decision resolve an epic checkpoint, so the helper is not called), `enforce-epic-merge-gate-direct.Parity.Tests.ps1` (the helper name does not contain the leg name), `hook-dependency-guard-completeness.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, `session-root-reads-850.Constraints.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, and the other gate suites.
  - Acceptance: `INCIDENT-ADMIT` passes in both gate suites; the named existing suites, `test_push_down_pack_manifest_dependency_closure.py`, `test_codex_core_manifest_closure.py`, and the ledger and chain suites pass without modification.
- [ ] [P2-T3] Create the fixture `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`, the cases helper `EpicMergeGateDirectPlanner.Cases.Helpers.ps1`, and both helper suites, with every row that the inventory assigns to [P2-T3].
  - Each row drives `Get-EpicMergeGateDirectMergeDecision` and asserts the exact reason, the ordered git arguments with their root, zero `gh` calls, and the planner-reader call count.
  - Acceptance: every inventory row id assigned to this task exists in the fixture and passes in both suites, a data-integrity test fails on a duplicate id or an unused entry, and the isolation suites pass.
- [ ] [P2-T4] Create `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1` to prove that `diff-tree -z` output survives the real seam.
  - The test calls the real `Invoke-DocsOnlyGitExe` with a `-GitInvoker` that calls `Invoke-DocsOnlyBoundedNative` with a fake `-ProcessStarter`, for both runtime copies, and passes the output to the helper's record parser. `hook-docs-only-diff.ps1` is not changed.
  - Acceptance: the tests `keeps NUL separators and a non-ASCII path` and `keeps a path that contains a line feed as one record` pass for both copies.
- [ ] [P2-T5] Extend `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` with the wiring rows that the inventory assigns to [P2-T5].
  - Acceptance: each suite passes with at least `INCIDENT-ADMIT`, one K-stage denial, and the absent-reader or absent-file row, and asserts the exact denial text.
- [ ] [P2-T6] Create the sibling parity suite `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1`, and add the helper, fixture, cases helper, and Phase 1 and Phase 2 suites to `## Files Changed` and the revert steps of 0017.
  - The suite checks byte identity of the helper and the leg, both manifest listings, one guarded dot-source per gate placed after the leg line, the 700-line bounds, the seam rules, and the seven header risks. A new suite leaves the leg suites unmodified (AC-19).
  - Acceptance: the suite and the five ledger suites under `tests/scripts/dev-tools/` pass.
- [ ] [P2-T7] [phase-gate] Commit any remaining change of the phase under the commit rule, run the phase gate, and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.
  - Acceptance: every stage passes with no expected failure, `<FEATURE>/evidence/regression-testing/incident-pass-after.<timestamp>.md` records `INCIDENT-ADMIT` passing in both suites, and each commit of the phase that changes a recorded hook or manifest region holds its 0017 change and carries `reduction: 0017`.

### Phase 3 — Fan-In Procedure and Brief

- [ ] [P3-T1] Change the fan-in procedure in `.agents/skills/epic-plan/SKILL.md` and `epic-plan.substitutions.json`, run `Invoke-HarnessGeneration.ps1`, and copy the source byte-for-byte to the Codex bundle.
  - The sections `## Fan-In` (Codex) and `## Fan-In to the Integration Branch` (Claude) state the four ordered steps, the re-clearance rule, the gate-denial rule, and the no-forged-checkpoint rule of the spec. `## Preparation Worktree Records` states that the entry is recorded before the merge. The substitution `find` text that quotes the Codex section is updated with the source.
  - Existing asserting tests stay unchanged because their headings and tokens are kept: `agent-memory-skill-contract.Tests.ps1`, `planner-worktree-removal-contract.Tests.ps1`, `fast-mode-skill-contract.Tests.ps1`, `child-ci-opt-out-skill-contract.Tests.ps1`, `cross-epic-skill-contract.Tests.ps1`, `checkpoint-hygiene-skill-contract.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`, `test_parallel_planner_surface_contracts.py`, and both resource-contract modules.
  - Acceptance: outside `<FEATURE>` and the promoted intake record of `## Write Set`, `git status --porcelain` before the task commit lists only the source, substitutions, two generated files, and the Codex bundle copy; `Invoke-HarnessGeneration.ps1 -Check` reports no drift; the named suites pass.
- [ ] [P3-T2] Create `tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1` with the `epic-plan` wording rows that the inventory assigns to [P3-T2].
  - The suite extracts each section by heading, collapses whitespace, and checks position order, for both dialects and both bundle copies.
  - Acceptance: every row passes, and an in-memory negative row fails a text that records `head_sha` after the merge step.
- [ ] [P3-T3] Update the `Fast mode (#1246)` hook bullet and the contract-test list of `.agents/skills/execution-environment/SKILL.md`, run `Invoke-HarnessGeneration.ps1`, copy the source to the Codex bundle, and add the brief rows to the suite of [P3-T2].
  - The planner exception sentence of the spec follows the unchanged "only when the epic checkpoint records" sentence. The fast-mode entry of `## Contract Tests That Pin Mirrored Files` also names the planner parity suite and the fan-in wording suite.
  - Update the first and fourth execution-environment `Current` fences of 0017, and add the wording suite to its `## Files Changed` and revert steps.
  - Acceptance: the four brief copies are byte-identical; `-Check` reports no drift; the brief rows, `test_execution_environment_brief_contracts.py`, `HarnessGeneration.RepoGate.Tests.ps1`, the brief-reading Pester suites, and the ledger and chain suites pass.
- [ ] [P3-T4] [phase-gate] Run the phase gate inline, record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`, and commit any remaining change of the phase under the commit rule.
  - Acceptance: every stage passes, including the Jest selection that reads the brief and both `core.json` files, and the commit of [P3-T3] holds the brief and 0017 changes together and carries `reduction: 0017`.

### Phase 4 — Final QA

- [ ] [P4-T1] Run the final static stages in order and record `<FEATURE>/evidence/qa-gates/final-static.<timestamp>.md`: PoshQC format and analyze, Black, Ruff, and Pyright, `Invoke-HarnessGeneration.ps1 -Check`, and the Codex agent variant generator check. Restart from this task after any failure or rewrite in this phase.
  - Acceptance: the artifact records zero findings and no drift, and `git status --porcelain` is the same before and after the formatter run.
- [ ] [P4-T2] Run the full Pester gate once with coverage, compare it with the [P0-T2] baseline, and record `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md`.
  - Acceptance: the artifact records zero failures, the fields of `### Runtime Tiers`, line coverage of at least 85% for the `.claude` and `.codex` copies of the helper, leg, and gate, and a baseline, post-change, and changed-line table without a drop. With a CI baseline, the drop comparison is the CI-to-CI comparison at S9 and the table says so.
- [ ] [P4-T3] Run the full pytest gate once with coverage, compare it with the [P0-T3] baseline, and record `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md`.
  - Acceptance: the artifact records zero failures, repository line coverage of at least 85% and branch coverage of at least 75%, and the comparison on the same terms as [P4-T2]. No Python file changes.
- [ ] [P4-T4] Run the full extension Jest suite once, because its push-down tests read both `core.json` files and the brief, and record `<FEATURE>/evidence/qa-gates/final-jest.<timestamp>.md`.
  - Acceptance: the artifact records zero failures. No TypeScript file changes, so no Jest coverage comparison applies.
- [ ] [P4-T5] Check the scope of the branch diff from the merge base with `git diff --name-only origin/main...HEAD` and `git status --porcelain` (AC-25).
  - Acceptance: `<FEATURE>/evidence/qa-gates/scope-diff.<timestamp>.md` lists every changed path, each path is covered by `## Write Set`, and the list contains none of: `.claude/settings.json`, a checkpoint validator, an epic-planner agent file, an orchestrator-state rule or its source, `config/harness-parity-matrix.json`, `hook-docs-only-diff.ps1`, or a pre-existing direct-leg test or fixture.
- [ ] [P4-T6] Check off AC-1 to AC-27 in `spec.md` from the evidence, and record the follow-up text in `<FEATURE>/evidence/other/follow-up.<timestamp>.md`.
  - The follow-up covers `git merge --abort`, `git merge --continue`, and main sync during planning, and whether the preimplementation gate lets a planner commit a resolved fan-in merge. The orchestrator files the issue.
  - Acceptance: each criterion is checked only with its artifact or test named in the follow-up file's acceptance table, and no criterion stays open, except that AC-27 stays unchecked and is listed as pending CI when the [P0-T2] baseline is a CI baseline, because its no-regression part is then decided at S9 (`### CI-Dependent Criteria` of the `acceptance-criteria-tracking` skill).
- [ ] [P4-T7] Write the self-review `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`: resolve the `template`, `code-review-template`, and `feature-audit-template` selectors through `resolve_policy_audit_template_asset`, and walk them against the branch diff from the merge base.
  - Acceptance: the artifact records the selector names, one PASS, FAIL, or N/A row per checklist item, and the superseded-statements and multi-runtime edge-value rows. A FAIL row is fixed and this phase is re-run; the plan does not complete with a FAIL row.

## Requirement Test Inventory

- R-001 | Order 1: no planner reader supplied keeps the stage T text and call count | P2-T2, P2-T3 | TEST: helper suites row `O1-NO-READER`
- R-002 | Order 2: `merge --abort` keeps stage T with a valid planner checkpoint (AC-16) | P2-T3 | TEST: helper suites row `O2-ABORT`
- R-003 | Order 2: `merge --continue` keeps stage T (AC-16) | P2-T3 | TEST: helper suites row `O2-CONTINUE`
- R-004 | Order 2: a main-sync merge or pull keeps stage T (AC-16) | P2-T3 | TEST: helper suites rows `O2-MAIN-MERGE` and `O2-MAIN-PULL`
- R-005 | Order 3: epic text that is malformed, blank, or an array root in any live worktree keeps stage T (AC-15) | P2-T3 | TEST: helper suites rows `O3-EPIC-MALFORMED`, `O3-EPIC-BLANK`, and `O3-EPIC-ARRAY`
- R-006 | Order 3: an epic object that names the branch without `route_id` `epic` keeps stage T | P2-T3 | TEST: helper suites row `O3-EPIC-OTHER-ROUTE`
- R-007 | Order 3: two epic checkpoints that name the branch keep today's decision (AC-15) | P2-T3 | TEST: helper suites row `O3-EPIC-TWO`
- R-008 | A resolving epic checkpoint always decides and the planner reader is not called (AC-15) | P2-T3 | TEST: helper suites row `O3-EPIC-RESOLVES`
- R-009 | Order 3: an epic checkpoint for another branch does not block the route | P2-T3 | TEST: helper suites row `ADMIT-OTHER-EPIC`
- R-010 | Order 4: planner text blank, whitespace-only, malformed, `null`, or a scalar denies at K1 (AC-4) | P2-T3 | TEST: helper suites rows `K1-BLANK`, `K1-SPACE`, `K1-MALFORMED`, `K1-NULL`, and `K1-SCALAR`
- R-011 | JSON rule: an array root, including a single-element array with a valid object, denies at K1 (AC-4) | P2-T3 | TEST: helper suites rows `K1-ARRAY` and `K1-ARRAY-ONE`
- R-012 | Order 4: a damaged planner text in an unrelated live worktree denies at K1 | P2-T3 | TEST: helper suites row `K1-UNRELATED`
- R-013 | Order 5: no planner checkpoint, or none that names the branch, keeps stage T (AC-3) | P2-T3 | TEST: helper suites rows `O5-NONE` and `O5-OTHER-BRANCH`
- R-014 | Order 5: `integration_branch` missing, not a string, or a case variant does not match | P2-T3 | TEST: helper suites rows `O5-MISSING`, `O5-NUMBER`, and `O5-CASE`
- R-015 | Order 5: a `-C` path at another integration worktree that no planner checkpoint names keeps stage T (AC-3) | P2-T3 | TEST: helper suites row `O5-C-OTHER-WORKTREE`
- R-016 | Order 6: two checkpoints that name the branch deny at K1, also when identical (AC-5) | P2-T3 | TEST: helper suites rows `K1-TWO` and `K1-TWO-IDENTICAL`
- R-017 | Order 7: `EPIC_EXECUTION_READY` and `NON_EPIC_RECOMMENDED` deny at K2 with the value (AC-6) | P2-T3 | TEST: helper suites rows `K2-READY` and `K2-NON-EPIC`
- R-018 | Order 7: a missing, null, or non-string `next_step` denies with `(missing or not a string)` (AC-6) | P2-T3 | TEST: helper suites rows `K2-MISSING`, `K2-NULL`, and `K2-NUMBER`
- R-019 | Order 7: a blank or whitespace-only `next_step` denies at K2 | P2-T3 | TEST: helper suites rows `K2-BLANK` and `K2-SPACE`
- R-020 | Order 7: the two refused values are compared ordinally, so a case variant is not refused | P2-T3 | TEST: helper suites row `ADMIT-NEXT-STEP-CASE`
- R-021 | Order 8: a multi-head merge that names one unlisted ref denies at K3 (AC-7) | P2-T3 | TEST: helper suites row `K3-MULTI-HEAD`
- R-022 | Order 8: a `pull` of a child branch denies at K3 (AC-7) | P2-T3 | TEST: helper suites row `K3-PULL`
- R-023 | Operand: a branch name, a short id, an uppercase id, and a 39-character id deny at K3 (AC-7) | P2-T3 | TEST: helper suites rows `K3-BRANCH`, `K3-SHORT`, `K3-UPPER`, and `K3-39`
- R-024 | Operand: a 64-character lowercase object id is accepted | P2-T3 | TEST: helper suites row `ADMIT-SHA256`
- R-025 | Order 8: a chained command, two merges, and an environment prefix deny at K3 (AC-7) | P2-T3 | TEST: helper suites rows `K3-CHAIN`, `K3-TWO-MERGES`, and `K3-ENV`
- R-026 | Order 8: a missing `--no-ff` and an option outside the canonical form deny at K3 (AC-7) | P2-T3 | TEST: helper suites rows `K3-NO-NOFF`, `K3-SQUASH`, and `K3-STRATEGY`
- R-027 | Order 8: `-m`, `-F`, and an omitted `-C` in the target worktree are accepted canonical forms | P2-T3 | TEST: helper suites rows `ADMIT-MESSAGE`, `ADMIT-FILE`, and `ADMIT-NO-C`
- R-028 | Order 8: a relative `-C` path resolves against the session root | P2-T3 | TEST: helper suites row `ADMIT-C-RELATIVE`
- R-029 | A `-C` value that is not literal or not a listed worktree keeps today's decision and never reaches the helper | P2-T3 | TEST: helper suites rows `T-C-VARIABLE` and `T-C-UNLISTED`
- R-030 | Order 9: exit 0 (merge in progress) denies at K4 (AC-8) | P2-T3 | TEST: helper suites row `K4-IN-PROGRESS`
- R-031 | Order 9: seam failure -1, timeout 124, and exit 128 deny at K4; only exit 1 passes (AC-8) | P2-T3 | TEST: helper suites rows `K4-SEAM`, `K4-TIMEOUT`, and `K4-FATAL`
- R-032 | Order 10: an unlisted child branch and an operand that is not a pushed head deny at K5 (AC-9) | P2-T3 | TEST: helper suites rows `K5-UNLISTED` and `K5-NOT-PUSHED`
- R-033 | Order 10: another or case-variant `purpose` or `preparation_status` denies at K5 (AC-9) | P2-T3 | TEST: helper suites rows `K5-PURPOSE`, `K5-PURPOSE-CASE`, `K5-STATUS`, and `K5-FANNED-IN`
- R-034 | Order 10: two matching entries deny at K5 (AC-9) | P2-T3 | TEST: helper suites row `K5-TWO`
- R-035 | Order 10: a failed `for-each-ref` call denies at K5 (AC-9) | P2-T3 | TEST: helper suites row `K5-GIT-FAIL`
- R-036 | Order 10: a second remote ref at the same commit that no entry records does not change the match | P2-T3 | TEST: helper suites row `ADMIT-EXTRA-REF`
- R-037 | Comparison: `planner_worktrees` that is an object, null, or missing holds no entry; a null element or non-string `branch` is no match | P2-T3 | TEST: helper suites rows `K5-OBJECT`, `K5-NULL`, `K5-MISSING`, `K5-NULL-ELEMENT`, and `K5-BRANCH-NUMBER`
- R-038 | Comparison: a case-variant property name or recorded branch does not match | P2-T3 | TEST: helper suites rows `K5-KEY-CASE` and `K5-BRANCH-CASE`
- R-039 | Comparison: a recorded branch name never becomes a git argument | P2-T3 | TEST: helper suites row `K5-BRANCH-OPTION-LIKE`
- R-040 | Order 11: no matching `features[]` entry, or more than one, denies at K6 (AC-10) | P2-T3 | TEST: helper suites rows `K6-NO-FEATURE` and `K6-TWO-FEATURES`
- R-041 | Order 11: a `features` value that is not an array holds no entry | P2-T3 | TEST: helper suites row `K6-FEATURES-OBJECT`
- R-042 | Order 11: a child that is not `prepared` denies at K6 (AC-10) | P2-T3 | TEST: helper suites row `K6-NOT-PREPARED`
- R-043 | Order 11: a `preflight_status` that is another value, a case variant, or missing denies at K6 (AC-10) | P2-T3 | TEST: helper suites rows `K6-PREFLIGHT-OTHER`, `K6-PREFLIGHT-CASE`, and `K6-PREFLIGHT-MISSING`
- R-044 | Feature folder: bare, nested, trailing-slash, backslash, and dot-segment values deny at K6 (AC-10) | P2-T3 | TEST: helper suites rows `K6-BARE`, `K6-NESTED`, `K6-TRAILING`, `K6-BACKSLASH`, and `K6-DOT`
- R-045 | Feature folder: blank, null, absolute, case-variant prefix, non-ASCII segment, leading-dot segment, and trailing line feed deny at K6 | P2-T3 | TEST: helper suites rows `K6-BLANK`, `K6-NULL`, `K6-ABSOLUTE`, `K6-PREFIX-CASE`, `K6-NON-ASCII`, `K6-LEADING-DOT`, and `K6-LF`
- R-046 | Feature folder: both active documentation roots are accepted (AC-2) | P2-T3 | TEST: helper suites rows `ADMIT-DEV-ROOT` and `ADMIT-DOCS-ROOT`
- R-047 | Order 12: a `head_sha` that is missing, null, or not a string denies with the `head_sha` text (AC-11) | P2-T3 | TEST: helper suites rows `K6-SHA-MISSING`, `K6-SHA-NULL`, and `K6-SHA-NUMBER`
- R-048 | Order 12: a different or uppercase `head_sha` denies with the `head_sha` text (AC-11) | P2-T3 | TEST: helper suites rows `K6-SHA-OTHER` and `K6-SHA-UPPER`
- R-049 | Order 13: no base, two bases, a value that is not an object id, and a failed call deny at K7 (AC-12) | P2-T3 | TEST: helper suites rows `K7-NONE`, `K7-TWO`, `K7-NOT-ID`, and `K7-GIT-FAIL`
- R-050 | Permitted paths: the own feature folder is admitted (AC-2) | P2-T3 | TEST: helper suites row `ADMIT-FEATURE-FOLDER`
- R-051 | Permitted paths: both potential prefixes are admitted (AC-2) | P2-T3 | TEST: helper suites rows `ADMIT-POTENTIAL-DEV` and `ADMIT-POTENTIAL-DOCS`
- R-052 | Permitted paths: `.claude/agent-memory/` is admitted (AC-2) | P2-T3 | TEST: helper suites row `ADMIT-AGENT-MEMORY`
- R-053 | Permitted paths: a non-ASCII path below a permitted prefix is admitted | P2-T3 | TEST: helper suites row `ADMIT-NON-ASCII-PATH`
- R-054 | Permitted paths: a path outside the prefixes, another child's folder, and a sibling folder sharing the name prefix deny at K8 with the path (AC-13) | P2-T3 | TEST: helper suites rows `K8-OUTSIDE`, `K8-OTHER-CHILD`, and `K8-NAME-PREFIX`
- R-055 | Permitted paths: a case-variant prefix, a prefix itself, and a non-ASCII outside path deny at K8 | P2-T3 | TEST: helper suites rows `K8-CASE`, `K8-PREFIX-ITSELF`, and `K8-NON-ASCII`
- R-056 | Permitted paths: an empty, `.`, or `..` segment denies at K8 | P2-T3 | TEST: helper suites rows `K8-EMPTY-SEGMENT`, `K8-DOT`, and `K8-DOTDOT`
- R-057 | Modes: 120000 and 160000 on either side deny with `(symlink or submodule)` (AC-13) | P2-T3 | TEST: helper suites rows `K8-LINK-OLD`, `K8-LINK-NEW`, `K8-SUBMODULE-OLD`, and `K8-SUBMODULE-NEW`
- R-058 | Statuses `A`, `M`, `D`, and `T` are accepted | P2-T3 | TEST: helper suites row `ADMIT-STATUSES`
- R-059 | Another status, a truncated record, or a missing path is an unreadable change list (AC-13) | P2-T3 | TEST: helper suites rows `K8-STATUS-U`, `K8-STATUS-R`, `K8-TRUNCATED`, and `K8-NO-PATH`
- R-060 | The deletion half of a rename from a production path denies at K8 (AC-13) | P2-T3 | TEST: helper suites row `K8-RENAME-HALF`
- R-061 | An empty diff denies with `an empty change list`, and a failed `diff-tree` with `an unreadable change list` (AC-13) | P2-T3 | TEST: helper suites rows `K8-EMPTY` and `K8-GIT-FAIL`
- R-062 | The whole list is parsed first, then the first failing entry in git order is named | P2-T3 | TEST: helper suites rows `K8-PARSE-BEFORE-PATH` and `K8-FIRST-IN-ORDER`
- R-063 | The first failing order decides when several fail | P2-T3 | TEST: helper suites rows `ORDER-K1-K2`, `ORDER-K3-K4`, and `ORDER-K5-K6`
- R-064 | Git calls: the exact arguments, order, and root of each call, and five calls for an admitted merge (AC-18) | P2-T3 | TEST: helper suites test `uses the git calls of the spec table for every row`
- R-065 | Git calls: a denial at orders 1 to 8 makes only the worktree listing (AC-18) | P2-T3 | TEST: helper suites test `makes no git call beyond the listing for orders 1 to 8`
- R-066 | The leg makes no `gh` call and never fetches | P2-T3 | TEST: helper suites test `uses the git calls of the spec table for every row`
- R-067 | `fast_mode` is not read: an absent or false value is admitted (AC-2) | P2-T3 | TEST: helper suites rows `ADMIT-NO-FAST-MODE` and `ADMIT-FAST-MODE-FALSE`
- R-068 | A target of `main` or another branch outside the pattern keeps its decision without a planner read (AC-17) | P2-T3 | TEST: helper suites rows `T-MAIN` and `T-OTHER-BRANCH`
- R-069 | Error handling: a throw from either reader gives the verification-error text (AC-14) | P2-T3 | TEST: helper suites rows `ERR-PLANNER-THROW` and `ERR-EPIC-THROW`
- R-070 | Error handling: a non-terminating error from either reader gives the verification-error text (AC-14) | P2-T3 | TEST: helper suites rows `ERR-PLANNER-NONTERMINATING` and `ERR-EPIC-NONTERMINATING`
- R-071 | Seam: NUL separators and non-ASCII paths survive the real git seam | P2-T4 | TEST: seam suite test `keeps NUL separators and a non-ASCII path`
- R-072 | Seam: a path that contains a line feed stays one record | P2-T4 | TEST: seam suite test `keeps a path that contains a line feed as one record`
- R-073 | AC-1: the incident layout is admitted, failing before and passing after | P1-T1, P2-T2, P2-T7 | TEST: gate suites row `INCIDENT-ADMIT` and helper suites row `ADMIT-FEATURE-FOLDER`
- R-074 | AC-20: each gate passes the planner reader, shown by one K-stage denial | P2-T5 | TEST: gate suites row `GATE-K2-READY`
- R-075 | Claude reader: reads `artifacts/orchestration/epic-planner-state.json` beneath each worktree root | P2-T5 | TEST: Claude gate suite row `GATE-READER-PATH`
- R-076 | Codex: the leg stays enabled without the planner reader and keeps stage T | P2-T5 | TEST: Codex gate suite row `GATE-NO-PLANNER-READER`
- R-077 | Codex: the entry-point tail defines `$readPlanner` for the planner checkpoint and passes it | P2-T6 | TEST: planner parity suite test `passes the planner reader from the Codex entry point`
- R-078 | AC-21: the helper and leg are byte-identical in the four hook folders | P2-T6 | TEST: planner parity suite test `keeps the four copies of the helper and the leg byte-identical`
- R-079 | AC-21: both manifests list the helper | P2-T6 | TEST: planner parity suite test `lists the helper in both core pack manifests`
- R-080 | AC-21: both gates load the helper on one guarded line after the leg line | P2-T6 | TEST: planner parity suite test `dot-sources the helper once, guarded, after the leg`
- R-081 | A helper load failure follows the dependency-failure denial | P2-T2 | TEST: `hook-dependency-guard-completeness.Tests.ps1` rows S2, S4, and S6 for both gates
- R-082 | AC-21: the helper holds no file read, `artifacts/` literal, or quoted script name, and the helper and leg stay below 700 lines | P2-T6 | TEST: planner parity suite test `meets the seam and size rules`
- R-083 | AC-26: the helper header states the seven residual risks | P2-T6 | TEST: planner parity suite test `states each residual risk in the helper header`
- R-084 | AC-19: the existing leg suites and decision table pass without modification | P2-T2, P4-T5 | TEST: both `enforce-epic-merge-gate-direct.Tests.ps1` suites
- R-085 | Skill step 1: push, then `git fetch origin`, before recording | P3-T2 | TEST: fan-in wording suite row `STEP-PUSH-FETCH`
- R-086 | Skill step 2: record the `planner_worktrees` entry and the `features[]` fields, including `head_sha`, before the merge (AC-22) | P3-T2 | TEST: fan-in wording suite row `STEP-RECORD-BEFORE-MERGE`
- R-087 | Skill step 2: the definition of `head_sha`, `plan_path`, and no trailing slash; Codex keeps its other fields | P3-T2 | TEST: fan-in wording suite row `STEP-RECORD-FIELDS`
- R-088 | Skill step 3: the exact canonical command as the only command of its call, with the denied forms (AC-22) | P3-T2 | TEST: fan-in wording suite row `STEP-CANONICAL-COMMAND`
- R-089 | Skill step 4: manifest backfill, then worktree removal | P3-T2 | TEST: fan-in wording suite row `STEP-BACKFILL`
- R-090 | Skill: a commit after clearance requires a new clearance and a new `head_sha` | P3-T2 | TEST: fan-in wording suite row `RULE-RECLEARANCE`
- R-091 | Skill: a gate denial is recorded and halts fan-in, and an execution checkpoint is never written to pass the gate | P3-T2 | TEST: fan-in wording suite row `RULE-DENIAL-HALTS`
- R-092 | Skill: `## Preparation Worktree Records` says the entry is recorded before the merge | P3-T2 | TEST: fan-in wording suite row `RECORDS-BEFORE-MERGE`
- R-093 | Skill: conflict, additive index, agent-memory, and `fanned_in` text keep their meaning | P3-T1 | TEST: `agent-memory-skill-contract.Tests.ps1` and `planner-worktree-removal-contract.Tests.ps1`
- R-094 | AC-23: the brief sentence follows the kept sentence in all four copies | P3-T3 | TEST: fan-in wording suite row `BRIEF-PLANNER-EXCEPTION`
- R-095 | AC-23: generated copies match their sources | P3-T1, P3-T3 | TEST: `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- R-096 | AC-24: 0017 `Current` fences match the changed regions and its `Prior` fences restore the earlier text | P2-T1, P2-T2, P3-T3 | TEST: `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`
- R-097 | AC-24: 0017 lists the helper and its tests, and both commits carry `reduction: 0017` | P2-T6, P2-T7, P3-T3, P3-T4 | NO-TEST: the ledger suites check block text and index rows, not new file entries or commit subjects; the evidence is the phase-gate artifacts and code review
- R-098 | AC-25: excluded files are not in the branch diff | P4-T5 | NO-TEST: a unit test starts no git process; the evidence is `scope-diff.<timestamp>.md`
- R-099 | AC-27: coverage of at least 85% without regression, and a clean full toolchain pass | P4-T1, P4-T2, P4-T3, P4-T4 | NO-TEST: a test cannot observe its own suite's coverage; the evidence is the four final artifacts
- R-100 | Follow-up for abort, continue, and main sync during planning is recorded | P4-T6 | NO-TEST: an issue record has no runtime behavior; the evidence is `follow-up.<timestamp>.md`
- PF-001 | Order 8: a repeated `-C` resolves to the last worktree and denies at K3, also when that worktree is the integration worktree | P2-T3 | TEST: helper suites row `K3-REPEATED-C`
- PF-002 | Order 8: a `-c` global option, a redirection, and a command substitution in the message deny at K3 (AC-7) | P2-T3 | TEST: helper suites rows `K3-GLOBAL-OPTION`, `K3-REDIRECT`, and `K3-SUBSTITUTION`
- PF-003 | A `-C` value attached to its option keeps today's decision (the unresolved-target denial from an integration worktree) and never reaches the helper | P2-T3 | TEST: helper suites row `T-C-ATTACHED`
- PF-004 | Order 2 decides before order 4: `merge --abort` beside a damaged planner checkpoint keeps stage T (DEC-3) | P2-T3 | TEST: helper suites row `ORDER-ABORT-K1`
- PF-005 | Order 3 decides before order 4: a malformed epic text beside a damaged planner text keeps stage T | P2-T3 | TEST: helper suites row `ORDER-EPIC-K1`
- PF-006 | Order 4 decides before order 5, order 7 before order 8, and order 9 before order 10 | P2-T3 | TEST: helper suites rows `ORDER-K1-O5`, `ORDER-K2-K3`, and `ORDER-K4-K5`
- PF-007 | Order 5: a null, blank, or case-variant-key `integration_branch` does not match | P2-T3 | TEST: helper suites rows `O5-NULL`, `O5-BLANK`, and `O5-KEY-CASE`
- PF-008 | Order 4: a planner object with two keys that differ only in case does not parse and denies at K1 | P2-T3 | TEST: helper suites row `K1-DUPLICATE-KEY-CASE`
- PF-009 | Order 7: a case-variant `next_step` key counts as missing | P2-T3 | TEST: helper suites row `K2-KEY-CASE`
- PF-010 | Order 10: a recorded blank `branch` does not match an empty `for-each-ref` result | P2-T3 | TEST: helper suites row `K5-BRANCH-BLANK`
- PF-011 | Order 10: two remote refs at the operand that two different prepared entries record deny at K5 | P2-T3 | TEST: helper suites row `K5-TWO-REFS`
- PF-012 | Order 10: a null `purpose` or `preparation_status` denies at K5 | P2-T3 | TEST: helper suites rows `K5-PURPOSE-NULL` and `K5-STATUS-NULL`
- PF-013 | Order 10: a recorded non-ASCII child branch matches its remote ref | P2-T3 | TEST: helper suites row `ADMIT-NON-ASCII-BRANCH`
- PF-014 | Comparison: an array that holds one entry is an array, for `planner_worktrees` and for `features` | P2-T3 | TEST: helper suites row `ADMIT-ONE-ENTRY`
- PF-015 | Order 11: a case-variant `preparation_status` or a null `preflight_status` in `features[]` denies at K6 | P2-T3 | TEST: helper suites rows `K6-PREPARED-CASE` and `K6-PREFLIGHT-NULL`
- PF-016 | Order 12: a blank `head_sha` and a case-variant `head_sha` key deny with the `head_sha` text | P2-T3 | TEST: helper suites rows `K6-SHA-BLANK` and `K6-SHA-KEY-CASE`
- PF-017 | Claude gate: a worktree without a planner checkpoint file keeps the stage T text | P2-T5 | TEST: Claude gate suite row `GATE-ABSENT-FILE`
- PF-018 | The Claude gate stays within its pinned 500-line bound after the dot-source line | P2-T2 | TEST: `session-root-reads-850.Constraints.Tests.ps1` test `keeps every changed file within the line cap`
- PF-019 | Skill: a conflict still halts fan-in as a decomposition defect with the blocked state recorded | P3-T2 | TEST: fan-in wording suite row `RULE-CONFLICT-HALTS`

## Write Set

- `.dev/potential/promoted/2026-12-31-fast-merge-gate-denies-epic-planner-fan-in.md` (create)
- `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (create)
- `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` (create)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` (create)
- `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (modify)
- `.agents/skills/epic-plan/SKILL.md` (modify)
- `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (modify)
- `.claude/skills/epic-plan/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-plan/SKILL.md` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (modify)
- `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json` (create)
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` (create)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` (create)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` (create)
- `tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1` (create)
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/**`
