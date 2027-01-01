# 2027-01-01-ux-penpot-live-check-corrections (Plan)

- **Issue:** #1369
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T14-14
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit

## Scope and Design

Requirements come only from `## Acceptance Criteria` of `issue.md` in the feature folder (AC1 to AC8, in list order). `<FEATURE>` is `.dev/active/1369-ux-penpot-live-check-corrections`. The design is in the research file under `<FEATURE>/research/`. No `spec.md` or `user-story.md` is created.

- `Compare-UxPenpotReadBack` in `.claude/lib/ux-evidence/UxPenpotJournal.psm1` compares each property with a new module-private function, `Test-UxPenpotValueMatch -Expected -Actual`, which returns a Boolean.
- Order of the function: equal canonical JSON text (`-ceq`) is a match; two numbers (`int`, `long`, `double`, `decimal`) match when their absolute difference is at most the tolerance; two lists match when the counts are equal and every index matches; two objects match when the key counts are equal, every expected key is present (case-sensitive), and every value matches; every other pair is a mismatch.
- The tolerance is `$script:ReadBackNumberTolerance = 0.001`, absolute and inclusive, declared with a comment beside `$script:DispatchLimit`. The `.DESCRIPTION` of `Compare-UxPenpotReadBack` states the value and that a change of 0.001 or less cannot be told apart from the old value.
- **Nested values (decision):** the same tolerance applies to a number at any depth inside an object or array property. AC1 is read as including nested numbers.
- `ConvertTo-UxPenpotCanonicalJson`, `Get-UxPenpotOperationId`, and `Add-UxPenpotJournalRecord` are not edited, so the operation id hash and the journal format do not change.
- Bundle copies live under `extensions/drm-harness/resources/claude-customizations/`. Each task that edits a mirrored file copies it in the same task.

Execution rules:

- Toolchain routes, launchers, and command-text limits are those of the `execution-environment` skill. `SCRATCH` is `<session scratchpad>/issue-1369/`.
- Each task is followed by the task check of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill.
- Runtime tiers: `pester=CURRENT`, recorded in the `test-cadence-tier` file under `<FEATURE>/evidence/baseline/`. This item is a fast-mode epic child with `child_ci: integration_only`, so the Phase 0 Pester baseline and the final QA run are local full runs.
- The scope base is the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`.
- No task calls a Penpot tool or edits a record under the feature folder of issue #1329. All new test values are synthetic fixtures and the test file says so.

## Implementation Plan

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the PowerShell static baseline for `.claude/lib/ux-evidence/UxPenpotJournal.psm1`, its bundle copy, and `tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1` in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`: a non-writing format comparison (`Invoke-Formatter` output against file content) and an `Invoke-ScriptAnalyzer` run with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, both from a helper under `SCRATCH`. Type checking is not applicable. Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:` with the count of files that differ and the analyzer finding count, and `git status --porcelain` lists no change to the three files.
- [x] [P0-T2] Record the `Phase 0 baseline` Pester run (one full `pester` launcher run, lanes excluded) in `<FEATURE>/evidence/baseline/pester.<timestamp>.md`. Acceptance: the artifact carries the four required fields, `Duration seconds:`, pass and fail counts, repo-wide line coverage, and the line coverage of `.claude/lib/ux-evidence/UxPenpotJournal.psm1` read from `artifacts/pester/powershell-coverage.xml`.

### Phase 1 — Constrained Implementation

- [x] [P1-T1] [expect-fail] Create `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1`, which calls `Compare-UxPenpotReadBack` through `InModuleScope UxPenpotJournal` with in-memory tables, removes the imported modules in `AfterAll`, and holds `It 'reads <Actual> as 120 for <Kind>'` with four cases (120.0000048 and 119.9999976, each for `property-change` and `create`) that expect `full`. In every case the payload is one shape whose only property is `width` 120 and the read-back is one shape of the same name, and case values reach the module scope through `InModuleScope -Parameters`. Run it through the `pester` launcher with `-TestPath` before any module edit. Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same value as `ExpectedExitCode:`, and exactly these four failing cases, with actual result `none` for each `property-change` case and `partial` for each `create` case.
- [x] [P1-T2] Add `$script:ReadBackNumberTolerance` and `Test-UxPenpotValueMatch` to `.claude/lib/ux-evidence/UxPenpotJournal.psm1`, call the function from the `$held` filter of `Compare-UxPenpotReadBack`, update its `.DESCRIPTION`, and copy the module to its bundle copy. Acceptance: the four cases of [P1-T1] pass, `UxPenpotJournal.Tests.ps1` (including `It 'is the SHA-256 of the canonical JSON'`) and `Invoke-UxPenpotAdapter.Tests.ps1` pass unedited, the export list is unchanged, both module copies have equal hashes and at most 500 lines, and `<FEATURE>/evidence/regression-testing/pass-after.<timestamp>.md` records the run.
- [x] [P1-T3] Add to `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1` the limit, exact-type, and nested cases: `It 'is full for <Actual>, within the tolerance'` (120.0009, 119.9991); `It 'is none for <Actual>, above the tolerance'` (120.0011, 119.9989); `It 'is full at the exact limit'` (payload 0, read-back 0.001); `It 'compares a <Type> exactly'` (string including a case variant, boolean against 1, null against 0, number against numeric string, each with its equal pair returning `full`); `It 'applies the tolerance to a number nested in an array and an object'`; and `It 'keeps a nested <Difference> as a mismatch'` (number above the tolerance, array length, array order, extra key, key that differs only in letter case with the same key count); and `It 'names the tolerance 0.001 and documents it'`, which asserts in module scope that `$script:ReadBackNumberTolerance` is 0.001 and that the help description of `Compare-UxPenpotReadBack` (`ScriptBlock.Ast.GetHelpContent()`) holds `0.001`. The other cases use `property-change` with one compared property, so a mismatch returns `none`. Acceptance: the file passes with zero failures through the `pester` launcher with `-TestPath`.
- [x] [P1-T4] In section `8. Confirm the open assumptions` of `.claude/lib/ux-evidence/penpot-live-check-runbook.md`, keep the I1 table row and add below the table a note with these sentences on one line: `Observed on 2027-01-01 in Claude Code: I1 does not hold. The PNG export is saved as a file, so the agent can store it. This check keeps the SVG route of section 7. Codex was not observed.` Add to the token list of `It 'holds the token "<_>"'` in `UxPenpotRunbook.Tests.ps1` the tokens `I1 does not hold`, `The PNG export is saved as a file`, and `This check keeps the SVG route of section 7`, and copy the runbook to its bundle copy. Acceptance: `UxPenpotRunbook.Tests.ps1` passes and both runbook copies have equal hashes.
- [x] [P1-T5] In section `3. Write observations` of `.claude/lib/ux-evidence/penpot-live-check-runbook.md`, add a bullet stating that `session_id` is the Penpot session id, read with `execute_code` from `penpot.currentUser.sessionId`, that it is not the `<session>` name passed as `-SessionId`, and, on one line and with the backticks, the sentence ``An empty value is reported as `PENPOT_DISCONNECTED`.`` Add to the same token list `penpot.currentUser.sessionId` and that sentence as a single-quoted string with the same backticks, and copy the runbook to its bundle copy. Acceptance: `UxPenpotRunbook.Tests.ps1` passes, no `## ` heading changes, and both runbook copies have equal hashes.
- [x] [P1-T6] [phase-gate] Run stages 1 to 6 with the unit stage over this union: through the `pester` launcher, `UxPenpotReadBack.Tests.ps1`, `UxPenpotJournal.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1`, `UxPenpotRunbook.Tests.ps1`, and `UxEvidence.Manifest.Tests.ps1` (all in `tests/scripts/claude-lib/ux-evidence/`); through the `pytest` launcher, `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`. Acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records the union, the selection rule, and one clean pass with zero failures.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T1] or [P2-T2] restarts the loop at [P2-T1].

- [x] [P2-T1] Run PoshQC format, analyze, and `Invoke-PoshQCLeakScan` for the changed PowerShell files, and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with each step's command, exit code, and finding count. Acceptance: the SHA-256 of each changed PowerShell file and `git status --porcelain` are identical before and after the format step, the analyzer reports zero findings, the leak scan exits 0, and type checking is recorded as not applicable.
- [x] [P2-T2] Run one full `pester` launcher run on the final tree and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md`. Acceptance: zero failures; the artifact carries the four required fields, `Pass type:`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, pass and fail counts, repo-wide line coverage, and the line coverage of `UxPenpotJournal.psm1`.
- [x] [P2-T3] Write `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md` from the latest `pester.*.md` under `evidence/baseline/` and under `evidence/qa-gates/`. Acceptance: it states baseline, post-change, and changed-line coverage; `UxPenpotJournal.psm1` is at least 85% with no drop, every executable line added by [P1-T2] is covered, repo-wide coverage does not drop, and there is no new failing test. PowerShell has no branch gate.
- [x] [P2-T4] Verify scope and check off AC1 to AC8 in `<FEATURE>/issue.md`, recording `<FEATURE>/evidence/other/scope-and-ac.<timestamp>.md`. Use `git merge-base origin/epic/ux-gated-workflow-integration HEAD`, then `git diff --name-status <merge base>` together with `git status --porcelain`. Acceptance: every listed path is covered by `## Write Set`; the diff of the module does not touch `ConvertTo-UxPenpotCanonicalJson`, `Get-UxPenpotOperationId`, or `Add-UxPenpotJournalRecord`; both bundle copies have hashes equal to their sources; and each checked criterion names its test or evidence file.
- [ ] [P2-T5] Resolve the audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item, including the `Superseded statements` and `Multi-runtime edge values` rows and the selector names without returned paths. Acceptance: no FAIL row; a FAIL row is fixed, the QA loop is re-run from [P2-T1], and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC1: two numbers within the tolerance are equal | P1-T2, P1-T3 | TEST: is full for <Actual>, within the tolerance
- R-002 | AC1: the tolerance is inclusive at 0.001 | P1-T2, P1-T3 | TEST: is full at the exact limit
- R-003 | AC1: the tolerance is named and documented in the module | P1-T2, P1-T3 | TEST: names the tolerance 0.001 and documents it
- R-004 | AC1: nested numbers use the same tolerance | P1-T2, P1-T3 | TEST: applies the tolerance to a number nested in an array and an object
- R-005 | AC2: 120.0000048 and 119.9999976 give full for property-change and create | P1-T1, P1-T2 | TEST: reads <Actual> as 120 for <Kind>
- R-006 | AC3: a difference above the tolerance stays a difference on both sides | P1-T3 | TEST: is none for <Actual>, above the tolerance
- R-007 | AC4: string, boolean, null, and number against string stay exact | P1-T3 | TEST: compares a <Type> exactly
- R-008 | AC4: nested shape differences remain mismatches | P1-T3 | TEST: keeps a nested <Difference> as a mismatch
- R-009 | AC5: the operation id does not change | P1-T2 | TEST: is the SHA-256 of the canonical JSON
- R-010 | AC5: the journal format does not change | P1-T2, P2-T4 | TEST: UxPenpotJournal.Tests.ps1
- R-011 | AC6: the runbook records the observed I1 result and keeps the SVG route | P1-T4 | TEST: holds the token "<_>"
- R-012 | AC7: the runbook names the session_id source and the PENPOT_DISCONNECTED report | P1-T5 | TEST: holds the token "<_>"
- R-013 | AC8: bundle copies are byte-identical | P1-T2, P1-T4, P1-T5 | TEST: UxEvidence.Manifest.Tests.ps1 bundle context
- PF-001 | AC4: nested object keys are compared case-sensitively | P1-T2, P1-T3 | TEST: keeps a nested <Difference> as a mismatch

## Write Set

- `.claude/lib/ux-evidence/UxPenpotJournal.psm1` (modify)
- `.claude/lib/ux-evidence/penpot-live-check-runbook.md` (modify)
<!-- Added during execution at the main session's request: the Codex gate line-limit fix. -->
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxPenpotJournal.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/penpot-live-check-runbook.md` (modify)
- `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1` (create)
- `tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1` (modify)
- `.dev/active/1369-ux-penpot-live-check-corrections/**` (modify)
- `.dev/potential/promoted/2027-01-01-ux-penpot-live-check-corrections.md` (create)

## Pre-Mortem

- Review checklists: a reviewer may read nested tolerance as wider than AC1, or find the sub-tolerance change undocumented; both are stated in Scope and Design and in the function help.
- Coverage: the list and object branches of `Test-UxPenpotValueMatch` could stay unexecuted; the nested cases of [P1-T3] run them, and [P2-T3] checks every added line.
- Mirror parity: each editing task copies its bundle file, so no task check sees a stale copy; no file is added to the library, so `pack-manifests/core.json` is unchanged. No fact in the execution-environment brief changes.
- File size: `UxPenpotJournal.Tests.ps1` is already above 500 lines, so new cases go in a new file; the module stays at or below 500 lines.
- Test isolation: the Pester gate is one `Invoke-PoshQCParallelTest` run, re-run only after a fix; the new file mocks nothing, writes nothing, and removes its modules in `AfterAll`. No `pytest` or Jest gate applies beyond the two contract files of [P1-T6].
- CI-only behavior: limit assertions avoid inexact decimals at 120 (the exact limit uses payload 0); no path or platform dependence is added. CI runs when the integration branch targets `main`.
- Evidence: no existing test reproduces finding 1, so [P1-T1] records the failing run before the fix; all artifacts go under `<FEATURE>/evidence/<kind>/`.
