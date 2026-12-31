# Feature Audit: records-leg-zero-byte-checkpoint-read-as-absent (#1301)

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent`
**Base Branch:** `main`
**Head Branch:** `bug/records-leg-zero-byte-checkpoint-read-as-absent-1301`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (origin/main, commit `9aec8aca0c049a696bccdf256633b5d6cb268453`)
- **Head branch/commit:** `bug/records-leg-zero-byte-checkpoint-read-as-absent-1301` (commit `759e9072352319920a881331206c1608ec081f89`)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/`
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml`
- **Feature folder used:** `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries the `full-bug` marker, so `spec.md` is the only acceptance-criteria source.
- **Scope note:** The full branch diff was reviewed. The PR context names the reviewed head, so it was not regenerated.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/spec.md` — only source

### Acceptance criteria

1. AC-1: `Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1` returns `$null` for an absent leaf, an empty string for an existing empty file, the file text for a non-empty file, and throws on a read error (`-ErrorAction Stop` retained). Verified by the reader rows of AC-3.
2. AC-2: The help text of `Get-ModelRoutingRecordsOnlyFileText` states that `$null` is returned only when the file does not exist and that an existing empty file gives an empty string. Verified by reading the function help in the committed file.
3. AC-3: `enforce-model-routing-receipt.RecordsLeg.Tests.ps1` contains reader rows that call the real `Get-ModelRoutingRecordsOnlyFileText` with `Mock Test-Path` and `Mock Get-Content` using parameter filters on a synthetic Linux-safe path, and no temporary file is created: (a) a present file whose `Get-Content` mock emits nothing gives a non-`$null` `[string]` of length zero (asserted with `($null -eq $result) | Should -BeFalse`, `($result -is [string]) | Should -BeTrue`, and `$result.Length | Should -Be 0`, not `-BeNullOrEmpty`); (b) an absent leaf gives `$null`; (c) a non-empty read gives the text; (d) a throwing `Get-Content` mock makes the reader throw. A row that only injects an empty string through a `Get-ModelRoutingRecordsOnlyFileText` mock or a `-CheckpointTextReader` scriptblock does not satisfy this criterion.
4. AC-4: A root-checkpoint row calls `Get-ModelRoutingRecordsOnlyDecision` with the default `-CheckpointTextReader` against the mocked cmdlets (a zero-byte root `artifacts/orchestration/orchestrator-state.json`) and asserts `DenySuffix` is like `* RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT: *`. The row fails on the tree before the reader fix and passes after it.
5. AC-5: An other-worktree row calls `Get-ModelRoutingRecordsOnlyDecision` with the default reader, a `-WorktreeListReader` listing another live worktree, and a `-GitInvoker` returning a finished folder from `ls-tree` and an added path under that folder in the diff, with a zero-byte `artifacts/orchestration/orchestrator-state.json` in the other worktree only, and asserts `DenySuffix` is like `* RECORDS_ONLY_DELEGATION_FOLDER_OPEN: *`. The row fails on the tree before the reader fix and passes after it.
6. AC-6: The existing absent-path assertion in the `model-routing records-only file-text seam (#1296)` Describe is tightened from `-BeNullOrEmpty` to an explicit `$null` check (`($null -eq $missing) | Should -BeTrue`).
7. AC-7: Behavior for an absent checkpoint and for a non-empty checkpoint is unchanged: the existing rows of `enforce-model-routing-receipt.RecordsLeg.Tests.ps1`, including the `a checkpoint at the root` row with code `CHECKPOINT_PRESENT` and the `denies a follow-up in an open folder with FOLDER_OPEN` row, pass without a change to their expected results.
8. AC-8: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1` is byte-identical to `.claude/hooks/enforce-model-routing-receipt-records.ps1`. Verified by the `Leaf = 'enforce-model-routing-receipt-records.ps1'` row of `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1`, which passes.
9. AC-9: The Python push-down resource contract tests `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`, and `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` pass, and no pack manifest changes.
10. AC-10: `hook-records-only-context.ps1` and `enforce-orchestration-preimplementation-gate-records.ps1` (and their mirrors) are unchanged on the branch diff, and the Non-Goals section records why each reader does not have the defect.
11. AC-11: Re-verification of #1296 AC-7 ("A folder held by a live non-prunable item, epic, or parallel checkpoint that is not terminal, or by an unparseable live checkpoint, is denied with `RECORDS_ONLY_FOLDER_OPEN` by the preimplementation and model-routing legs.") by the AC-5 row, and of #1296 AC-10 ("When a checkpoint file exists at the resolved root, the records legs do not decide, and the existing allow or deny outcome and text are unchanged.") by the AC-4 row, together with the existing records suites (`enforce-model-routing-receipt.RecordsLeg.Tests.ps1` and the parity suite) passing. The branch diff does not edit `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`.
12. AC-12: The CR-5 documentation correction is not part of this change: the branch diff contains no edit to the orchestrator-state rule source, the execution-environment brief, the pr-author skill, or any generated copy of them.
13. AC-13: Full toolchain pass completed in order (format, analyze, test) with one clean pass, line coverage of the changed reader at or above 85%, and no coverage regression on changed lines.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Lines 49 to 52 of the hook; four reader rows passed | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | The reviewer probe on a real zero-byte file gave a non-null string of length 0; an absent path gave `$null`. |
| 2 | AC-2 | PASS | Function synopsis in the committed hook | `git show 759e90723:.claude/hooks/enforce-model-routing-receipt-records.ps1` | Both statements are present. |
| 3 | AC-3 | PASS | Rows 1 to 4 of the #1301 Describe | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | Assertions match the required forms; no temporary file. |
| 4 | AC-4 | PASS | Row `declines with CHECKPOINT_PRESENT for a zero-byte root checkpoint`; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/regression-testing/fail-before.2026-12-31T21-34.md` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | Failed before the fix, passes after it; default reader used. |
| 5 | AC-5 | PASS | Row `declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree`; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/regression-testing/fail-before.2026-12-31T21-34.md` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | Failed before the fix, passes after it; default reader used. |
| 6 | AC-6 | PASS | Diff of the #1296 seam Describe | `git diff 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89 -- tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` | The required expression is present. |
| 7 | AC-7 | PASS | Existing rows unchanged in the diff except the AC-6 line; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 0 failures. |
| 8 | AC-8 | PASS | Parity row passed in `artifacts/pester/pester-junit.xml` | `cmp .claude/hooks/enforce-model-routing-receipt-records.ps1 extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1` | Exit 0. |
| 9 | AC-9 | PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pytest-contract-selection.2026-12-31T22-29.md`; no pack manifest in the diff | pytest launcher run; `git diff --name-only 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89` | 34 passed. |
| 10 | AC-10 | PASS | Neither reader nor a mirror is in the diff; the Non-Goals section gives the reason for each | `git diff --name-only 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89` | The classifier was read and performs no I/O. |
| 11 | AC-11 | PASS | AC-4 and AC-5 rows and the parity suite; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`; `git diff --name-only 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89` | The #1296 spec is not in the diff. |
| 12 | AC-12 | PASS | No CR-5 surface is in the diff | `git diff --name-only 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89` | Only three paths outside the feature folder changed. |
| 13 | AC-13 | PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md`; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md`; `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/coverage-comparison.2026-12-31T22-16.md` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 100% (38 of 38) for the changed hook; 97.07% repo-wide before and after. |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 13 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm that CI is green on the pull request head, including the Linux hook-suite job that the spec constraints name.
2. Open the separate CR-5 documentation follow-up named in the spec.

---

## Acceptance Criteria Check-off

All 13 criteria were already checked in `spec.md` at the reviewed head. This review confirmed each one and changed no source file.

### AC Status Summary

- Source: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/spec.md`
- Total AC items: 13
- Checked off (delivered): 13
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/spec.md` | 13 | 13 | 0 | Checkbox-backed |
