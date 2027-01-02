# Policy Compliance Audit: Pester slow files and lane tags (#1307), re-audit after remediation cycle 1

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1` to head `ec8bbb1368c9d2566300ac4c6ff856f028f50883` (branch `bug/pester-slow-files-and-lane-tags-1307`, pull request #1372). The PR context artifacts carry the same head (generated 2027-01-02 02:02:33 UTC). The audit covers the full branch diff of 163 files: 77 outside the feature folder and 86 inside it. Remediation cycle 1 changed 10 of the 77.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 65 (9 production modules, 1 module manifest, 13 byte-identical copies, 42 test files) | 38193 total: 38180 passed, 13 skipped | ✅ 0 failures | 97.30% lines repo-wide (CI) | 97.24% lines repo-wide (local, without lanes) | 100% of new and changed instrumented lines |
| Python | 2 (test files only) | 17696 total: 17689 passed, 7 skipped | ✅ 0 failures | 98.02% lines, 95.56% branches repo-wide | 98.02% lines, 95.56% branches repo-wide | N/A - no production Python file changed |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md
- PowerShell post-change coverage artifact: evidence/qa-gates/remediation-coverage-and-scope.2027-01-02T02-00.md and `artifacts/pester/powershell-coverage.xml` (read by the reviewer)
- Python baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md
- Python post-change coverage artifact: evidence/qa-gates/final-pytest.2027-01-01T23-44.md; no Python file changed after that run
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. PowerShell has no branch figure, because Pester does not measure branches.

---

## Executive Summary

Remediation cycle 1 rewrote the helpers of the epic-state isolation guard around one syntax index and made `Test-SpeedFirstModuleReadOnly` return early. The reviewer compared the changed code with the merge-base code.

- Guard, committed tree: identical output for all suites of both surfaces (1,805 report, finding, and census lines).
- Guard, inputs that the tree does not contain: 6,954 synthetic or mutated suites. Two defects were found. One of them loses a finding (CR-8).
- `Test-SpeedFirstModuleReadOnly`: 13,770 input combinations, no difference in result, error message, or error identifier.
- Caches: a syntax tree is released after use, a dot-source empties every memo, and a run over all suites retains 175 MB.

Three findings block the merge:

1. CR-7: the branch conflicts with `origin/main` in eight files. Pull request #1372 is `CONFLICTING`, and GitHub started no pull-request run for the head.
2. CR-8: `Get-EpicStateIsolationOrderedCommand` does not sort. A suite whose first `Mock` precedes the hook dot-source can pass the guard, although the merge-base guard reports it.
3. CR-9: `_poshqc.yml` is changed, and no qualifying green run exists for the head.

Verdict: REMEDIATION_REQUIRED.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python, ci-workflows, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer wrote its comparison scripts to the session scratch directory, outside the repository.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Every dot-source starts with empty memos (`SIX-RESET`); the reviewer measured the release of the retained memory |
| Isolation | ✅ PASS | One behavior per new case |
| Fast execution | ⚠️ PARTIAL | The two outlier files are faster locally (13.4 s and 16.8 s in the full run with coverage). The 60 s limit is decided in CI, which has not run on this head |
| Determinism | ✅ PASS | No clock read, sleep, or random value without a seed |
| Readability | ✅ PASS | Case names carry an identifier and the scenario |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md |
| No regression | ✅ PASS | No changed module has a lower line percentage than the baseline; see section 5 |
| New file `PoshQC.Lane.psm1` | ✅ PASS | 100% (22/22) |
| Modified production files | ✅ PASS | 88.52% to 100% |
| Requirement Test Inventory | ✅ PASS | The reviewer found all 97 case identifiers of both inventories in the JUnit file of the final run |
| Positive, negative, and edge cases | ❌ FAIL | No case gives `Get-EpicStateIsolationOrderedCommand` a list that is out of order (CR-8), and no case covers a load call without an argument (CR-10) |
| Error handling | ✅ PASS | Parse fallback, missing and duplicate file, invalid module map |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.24% lines. Change: -0.06%. The baseline is a CI report with the lane files; the local run leaves them out. CI run 53218578094 with the lane files gave 97.32% before this cycle. New/changed-code coverage: 100% of instrumented lines. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/remediation-coverage-and-scope.2027-01-02T02-00.md.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00%. Branches stayed at 95.56%. New/changed-code coverage: not applicable, test files only. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/final-pytest.2027-01-01T23-44.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/remediation-coverage-and-scope.2027-01-02T02-00.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failure messages | ✅ PASS | `-Because` texts name the file, code, or row |
| Arrange-Act-Assert | ✅ PASS | Reviewer reading of the new suites |
| Document intent | ✅ PASS | Header of each new file states what it proves |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external service or process in new unit tests | ✅ PASS | The cases that start processes are in `*.Integration.Tests.ps1` files |
| No temporary file | ✅ PASS | Reviewer diff inspection |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before merge | ✅ PASS | evidence/qa-gates/self-review.2027-01-02T02-01.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md and remediation-plan.2027-01-02T00-14.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One index file; the callers keep their functions and parameters |
| Reusability | ✅ PASS | One pattern function and one index for all helpers |
| Extensibility | ✅ PASS | New parameters of `Invoke-PoshQCTest` are optional |
| Separation of concerns | ✅ PASS | Lane selection, manifest, and completeness check are pure functions |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer. The largest changed file is `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` with 699; `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, docblocks, comments | ⚠️ PARTIAL | The comment of `Get-EpicStateIsolationOrderedCommand` states an order that the function does not produce (CR-8) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/remediation-final-static-powershell.2027-01-02T02-00.md; reviewer formatter comparison of the 65 changed PowerShell files: 0 differences |
| Linting | ✅ PASS | Same artifact; reviewer `Invoke-ScriptAnalyzer` run over the 65 files: 0 findings |
| Type checking | ✅ PASS | evidence/qa-gates/final-static-python.2027-01-01T23-44.md: pyright 0 errors; PowerShell has no type checker |
| Architecture boundaries | N/A | No boundary check is defined for these files |
| Testing | ✅ PASS | evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md and evidence/qa-gates/remediation-final-pytest.2027-01-02T02-00.md |
| Contract checks | ✅ PASS | Mirror and manifest contract tests are part of the final runs |
| Integration tests | ⚠️ PARTIAL | They run in CI. CI run 53218578094 passed on the head before this cycle; no run exists for the present head (CR-9) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | evidence/regression-testing/remediation-runtime.2027-01-02T02-00.md states the residual and the decision input |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Black, Ruff, Pyright clean | ✅ PASS | evidence/qa-gates/final-static-python.2027-01-01T23-44.md |
| No suppression added | ✅ PASS | Reviewer reading of the two test-file hunks |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Analyzer and formatter clean | ✅ PASS | evidence/qa-gates/remediation-final-static-powershell.2027-01-02T02-00.md and the reviewer runs above |
| Suppressions justified | ✅ PASS | Suppressions of `PSUseShouldProcessForStateChangingFunctions` on in-memory factories, each with a reason |
| Mirror copies identical | ✅ PASS | The reviewer compared the five changed `.claude/lib` modules with their bundle copies byte by byte |

### Section 3F: GitHub Actions

| Requirement | Status | Evidence |
|------------|--------|----------|
| modified-workflow-needs-green-run | ❌ FAIL | `_poshqc.yml` is changed. Run 53218578094 is green, but 10 files outside the feature folder changed after its head, so neither condition (a) nor condition (b) of the rule holds. GitHub lists no run for the present head (CR-9) |
| Failure reaches the required check | ✅ PASS | The aggregator needs the lane job and exits 1 unless it succeeded |
| Consistent with the workflow on `main` | ❌ FAIL | CR-7 |

TypeScript, C#, and Bash: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester 5 or later, `*.Tests.ps1`, mirrored `tests/` tree | ✅ PASS | New suites sit beside the suites of the same source |
| No assertion removed or weakened | ✅ PASS | Cycle 1 changed no existing suite. The three replaced lines of `PoshQcWorkflow.Tests.ps1` were assessed in the first review |
| Detection strength of the guard kept | ❌ FAIL | CR-8 |

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pytest structure | ✅ PASS | `test_brief_names_pester_integration_lane_job` follows Arrange-Act-Assert |

---

## 5. Test Coverage Detail

| File | Lines covered | Line coverage | Baseline | Changed lines missed |
|------|---------------|---------------|----------|----------------------|
| `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | 109 of 111 | 98.20% | 98.00% | 0 |
| `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | 102 of 102 | 100% | 100% | 0 |
| `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | 53 of 53 | 100% | 95.65% | 0 |
| `.claude/lib/docs/DocsPythonTokens.psm1` | 163 of 163 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsSchema.psm1` | 143 of 143 | 100% | 100% | 0 |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | 133 of 134 | 99.25% | 98.21% | 0 |
| `scripts/powershell/PoshQC/PoshQC.Lane.psm1` | 22 of 22 | 100% | new file | 0 |
| `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | 230 of 243 | 94.65% | 94.42% | 0 |
| `scripts/powershell/PoshQC/PoshQC.psm1` | 54 of 61 | 88.52% | 88.52% | 0 |

The guard helpers are test files and are not in the coverage denominator.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, full local run without lanes | 38180 passed, 0 failed, 13 skipped; 403 s | evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md and its JUnit file |
| Pytest, full local run before this cycle | 17689 passed, 0 failed, 7 skipped; 142 s | evidence/qa-gates/final-pytest.2027-01-01T23-44.md |
| Pytest, selected contract tests | 158 passed, 0 failed, 1 skipped | evidence/qa-gates/remediation-final-pytest.2027-01-02T02-00.md |
| CI on the present head | no run | GitHub API: 0 runs for the head SHA |

The reviewer ran no test suite.

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| `validate_evidence_locations.py --root` (reviewer run) | Exit 0, no violation | ✅ |
| Trial merge with `origin/main` at `5435fdaaa` | Conflicts in 8 files (CR-7) | ❌ |
| Protected files | `config/test-cadence.json` and `config/test-execution-policy.json` are not in the diff | ✅ |
| Tier classification | `quality-tiers.yml` exists. The changed modules are in listed T3 and T4 projects; property and mutation tests are not required | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | Entry 0016 is one of the conflicting files; the merged text must describe both changes (CR-7) | ❌ |
| Guard output compared with the merge base | Identical for the committed tree; two defects for other inputs (CR-8, CR-10) | ❌ |

## CI Cross-check

The outcomes below come from local evidence. No CI run exists for this head, so none of them is confirmed.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format changes, 0 analyzer findings, 0 leak-scan failures | ec8bbb1368c9d2566300ac4c6ff856f028f50883 | evidence/qa-gates/remediation-final-static-powershell.2027-01-02T02-00.md |
| poshqc / PowerShell QC | pass | 0 failures; 97.24% lines local without lanes | ec8bbb1368c9d2566300ac4c6ff856f028f50883 | evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md, evidence/qa-gates/remediation-coverage-and-scope.2027-01-02T02-00.md |
| quality-checks7 / Python 3.13 static | pass | black, ruff, and pyright: 0 findings | ec8bbb1368c9d2566300ac4c6ff856f028f50883 | evidence/qa-gates/final-static-python.2027-01-01T23-44.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% lines, 95.56% branches; includes `Enforce Python coverage thresholds` | ec8bbb1368c9d2566300ac4c6ff856f028f50883 | evidence/qa-gates/final-pytest.2027-01-01T23-44.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- CR-7, CR-8, and CR-9 block the merge.
- AC-9, AC-16, AC-17, and AC-20 wait for a CI run on the final head. AC-23 waits for the merge.
- The executor records 65 s as the decision input for the epic-state guard. It is not a result, but it shows that the 60 s limit is not certain to be met in CI.
- CR-10 and the earlier CR-3, CR-4, CR-5, and CR-6 do not block the merge.

### Approved Exceptions

None.

### Removed/Skipped Tests

No test was removed.

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Thresholds, shard count, and shard weights: unchanged, except that four entries of files that left the shards were removed. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt asks for the full branch diff.

---

## 9. Summary of Changes

The branch adds the CI integration-lane job with its selector and completeness check, a parsed lane classifier, two content caches, a faster JSON string escape, a faster lexer path, shared scans in the guard suites, shared planner row observations, and four integration test files. Cycle 1 adds the syntax index, shared closure and finding results, and the early return of the speed-first module check.

## 10. Compliance Verdict

### Overall Status: FAIL

Remediation inputs: `remediation-inputs.2027-01-02T02-25.md`.

---

## Appendix A: Test Inventory

- Added in cycle 1: `enforce-gate-suites.EpicStateIsolation.SyntaxIndex` (84 cases) and `BlastRadiusSpeedFirst.ModuleReadOnly` (13 cases).
- Added before cycle 1: see `policy-audit.2027-01-02T00-14.md`, Appendix A.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1..HEAD
git -C <worktree> merge-tree --write-tree --name-only HEAD origin/main
PYTHONPATH=<worktree> python3 <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
gh pr view 1372 --json mergeable,mergeStateStatus,headRefOid
gh api "repos/drmoisan/drm-harness/actions/runs?head_sha=ec8bbb1368c9d2566300ac4c6ff856f028f50883"
# Scratch scripts: Invoke-ScriptAnalyzer and Invoke-Formatter with pssa.settings.psd1 over the 65 changed files;
# output comparison of the guard helpers and of Test-SpeedFirstModuleReadOnly with the merge base

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 90
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <five contract suites>
```
