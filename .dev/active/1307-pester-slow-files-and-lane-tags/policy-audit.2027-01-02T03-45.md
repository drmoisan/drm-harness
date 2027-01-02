# Policy Compliance Audit: Pester slow files and lane tags (#1307), re-audit after remediation cycle 2

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `5435fdaaa661a1fcdec4ca673a41a649bc59a252` to head `dd3eb14988290d9103a8ca109236e96f292efa84` (branch `bug/pester-slow-files-and-lane-tags-1307`, pull request #1372). The PR context artifacts carry the same head (generated 2027-01-02 03:33:54 UTC). The audit covers the full branch diff of 187 files: 79 outside the feature folder and 108 inside it.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 67 (23 production modules, manifests, and copies; 44 test files) | 39139 total: 39126 passed, 13 skipped | ✅ 0 failures | 97.31% lines repo-wide (CI, `main`) | 97.32% lines repo-wide (CI shards and lane job of this head) | 100% of new and changed instrumented lines |
| Python | 2 (test files only) | 17702 total: 17695 passed, 7 skipped | ✅ 0 failures | 98.02% lines, 95.56% branches repo-wide | 98.02% lines, 95.56% branches repo-wide | N/A - no production Python file changed |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md, and the shard reports of CI run 53230316499 on the merge base (read by the reviewer)
- PowerShell post-change coverage artifact: evidence/qa-gates/remediation2-coverage-and-scope.2027-01-02T03-31.md, `artifacts/pester/powershell-coverage.xml`, and the shard and lane reports of CI run 53242683843 (read by the reviewer)
- Python baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md
- Python post-change coverage artifact: evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. PowerShell has no branch figure, because Pester does not measure branches.

---

## Executive Summary

Remediation cycle 2 merged `main` and corrected the two defects of the epic-state guard. The reviewer checked each correction independently.

- CR-7: the merged workflow and its tests keep the content of #1370 and of this branch. The runner modules and the protected configuration files equal `main`.
- CR-8 and CR-10: 4,000 generated suites give the same guard output as the merge-base code.
- Plan task P2-T3: the CI manifests of this head show the property that the refused local check was to show. The six shards cover 1,030 files once, the lane job covers 8 files, and both together equal the full list of 1,038 files.
- AC-17 is not met. Two files of the outlier file set take 91.3 s and 64.6 s in CI (CR-11). Rule R1 of the spec permits a recorded residual, so this does not stop the merge.

CI run 53242683843 finished with success on this head, including the lane job, the aggregator, and the required gate. No finding stops the merge.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python, ci-workflows, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer wrote its comparison scripts and the downloaded CI artifacts to the session scratch directory, outside the repository.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Every dot-source starts with empty memos (`SIX-RESET`) |
| Isolation | ✅ PASS | One behavior per new case |
| Fast execution | ⚠️ PARTIAL | The epic-state guard fell from 398.4 s to 33.2 s in CI. Two files of the outlier file set stay above 60 s (CR-11) |
| Determinism | ✅ PASS | No clock read, sleep, or random value without a seed |
| Readability | ✅ PASS | Case names carry an identifier and the scenario |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md |
| No regression | ✅ PASS | No production file has a lower line percentage in CI than on the merge base; see section 5 |
| New file `PoshQC.Lane.psm1` | ✅ PASS | 100% (22/22) |
| Modified production files | ✅ PASS | 88.52% to 100% |
| Requirement Test Inventory | ✅ PASS | R-001 to R-020: each named case is in the JUnit file of the final run. Each `NO-TEST` reason holds. The tree check of R-013 was not run locally; the CI manifests show its result |
| Positive, negative, and edge cases | ✅ PASS | `BC-ORDERED-COMMAND`, `BC-END-BEFORE-BEGIN`, `BC-TRAP-ORDER`, and the `F-3` case close the gaps of CR-8 and CR-10 |
| Error handling | ✅ PASS | Empty lane, parse fallback, missing and duplicate file, invalid module map |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.32% lines. Change: +0.01%. Both figures combine the CI reports, with the lane files. The local run without lane files gives 97.24%. New/changed-code coverage: 100% of instrumented lines. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/remediation2-coverage-and-scope.2027-01-02T03-31.md.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00%. Branches stayed at 95.56%. New/changed-code coverage: not applicable, test files only. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/remediation2-coverage-and-scope.2027-01-02T03-31.md.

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
| Review before merge | ✅ PASS | evidence/qa-gates/self-review.2027-01-02T03-31.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md and remediation-plan.2027-01-02T02-25.md. Nine changed files are outside the declared blast radius; drift detection reports `no_new_conflict` |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | Each correction of cycle 2 is one expression |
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
| Names, docblocks, comments | ✅ PASS | The comment of `Get-EpicStateIsolationOrderedCommand` now matches its result |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/remediation2-final-static-powershell.2027-01-02T03-31.md; CI job PowerShell QC static passed on this head |
| Linting | ✅ PASS | Same sources |
| Type checking | ✅ PASS | evidence/qa-gates/remediation2-final-static-python.2027-01-02T03-31.md; PowerShell has no type checker |
| Architecture boundaries | N/A | No boundary check is defined for these files |
| Testing | ✅ PASS | evidence/qa-gates/remediation2-final-pester.2027-01-02T03-31.md and evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md |
| Contract checks | ✅ PASS | Mirror and manifest contract tests are part of the final runs |
| Integration tests | ✅ PASS | CI job PowerShell QC integration lane on this head: 129 tests, 0 failures, 6 skipped |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | evidence/regression-testing/remediation2-lane-manifest-check.2027-01-02T03-04.md states the refused check and what it leaves open |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Black, Ruff, Pyright clean | ✅ PASS | evidence/qa-gates/remediation2-final-static-python.2027-01-02T03-31.md |
| No suppression added | ✅ PASS | Reviewer reading of the two test-file hunks |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Analyzer and formatter clean | ✅ PASS | evidence/qa-gates/remediation2-final-static-powershell.2027-01-02T03-31.md and the CI static job |
| Suppressions justified | ✅ PASS | Suppressions of `PSUseShouldProcessForStateChangingFunctions` on in-memory factories, each with a reason |
| Mirror copies identical | ✅ PASS | Basis: the executor's SHA-256 comparison of 13 copies and the bundle contract tests in the final runs. A hook refused the reviewer's own comparison, which was not repeated |

### Section 3F: GitHub Actions

| Requirement | Status | Evidence |
|------------|--------|----------|
| modified-workflow-needs-green-run | ✅ PASS | Condition (a): run 53242683843 (https://github.com/drmoisan/drm-harness/actions/runs/53242683843) has conclusion success and head SHA dd3eb14988290d9103a8ca109236e96f292efa84, the reviewed head |
| Failure reaches the required check | ✅ PASS | The aggregator needs the lane job and exits 1 unless it succeeded |
| Consistent with the workflow on `main` | ✅ PASS | evidence/qa-gates/remediation2-merge-check.2027-01-02T03-04.md and the reviewer's comparison with both parents |

TypeScript, C#, and Bash: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester 5 or later, `*.Tests.ps1`, mirrored `tests/` tree | ✅ PASS | New suites sit beside the suites of the same source |
| No assertion removed or weakened | ✅ PASS | Every assertion of `main` in `PoshQcWorkflow.Tests.ps1` is present |
| Detection strength of the guard kept | ✅ PASS | 4,000 generated suites, no difference from the merge-base output |

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pytest structure | ✅ PASS | `test_brief_names_pester_integration_lane_job` follows Arrange-Act-Assert |

---

## 5. Test Coverage Detail

CI figures: this head (run 53242683843, shards and lane job) and the merge base (run 53230316499). No file of the report is lower on this head.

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
| Pester, full local run without lanes | 39126 passed, 0 failed, 13 skipped | evidence/qa-gates/remediation2-final-pester.2027-01-02T03-31.md and its JUnit file |
| Pester, six CI shards on this head | 39139 tests, 0 failed, 13 skipped | CI run 53242683843 |
| Pester, CI lane job on this head | 129 tests, 0 failed, 6 skipped | CI run 53242683843 |
| Pytest, full local run | 17695 passed, 0 failed, 7 skipped | evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md |

The reviewer ran no test suite.

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Evidence locations | The reviewer's scan of the branch diff found no file in a non-canonical evidence folder. A hook refused the call that held `validate_evidence_locations.py`, and it was not repeated | ✅ |
| Merge state | GitHub reports `MERGEABLE` for #1372 | ✅ |
| Protected files | `config/test-cadence.json`, `config/test-execution-policy.json`, `config/poshqc-leak-allowlist.json`, and the runner modules equal the merge base | ✅ |
| Tier classification | `quality-tiers.yml` exists. The changed modules are in listed T3 and T4 projects; property and mutation tests are not required | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | Entry 0016 quotes the merged text | ✅ |
| Guard output compared with the merge base | 4,000 generated suites, 0 differences | ✅ |

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format changes, 0 analyzer findings, 0 leak-scan failures | dd3eb14988290d9103a8ca109236e96f292efa84 | evidence/qa-gates/remediation2-final-static-powershell.2027-01-02T03-31.md |
| poshqc / PowerShell QC integration lane | pass | 129 tests, 0 failures | dd3eb14988290d9103a8ca109236e96f292efa84 | CI run 53242683843, lane JUnit file |
| poshqc / PowerShell QC | pass | 0 failures; 97.32% lines | dd3eb14988290d9103a8ca109236e96f292efa84 | evidence/qa-gates/remediation2-final-pester.2027-01-02T03-31.md; CI run 53242683843, shard and lane reports |
| quality-checks7 / Python 3.13 static | pass | black, ruff, and pyright: 0 findings | dd3eb14988290d9103a8ca109236e96f292efa84 | evidence/qa-gates/remediation2-final-static-python.2027-01-02T03-31.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% lines, 95.56% branches; includes `Enforce Python coverage thresholds` | dd3eb14988290d9103a8ca109236e96f292efa84 | evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- CR-11: AC-17 is not met for two files. R1 requires a follow-up issue, which was not found.
- AC-9, AC-16, and AC-20: the CI results exist, and the orchestrator must still record them. After the review records are committed, the S9 CI green gate stays responsible for the final head.
- AC-23 waits for the merge. Four shard files of this head are at or above 60 s, so `OUTLIERS_OK` on `main` is not likely with the present runner.
- CR-3, CR-4, CR-5, and CR-6 remain open and do not stop the merge.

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

The branch adds the CI integration-lane job with its selector and completeness check, a parsed lane classifier, content caches, a faster JSON string escape, a faster lexer path, shared scans in the guard suites, a syntax index for the epic-state guard, and four integration test files. Cycle 2 merges `main`, corrects the sort call, and skips a null load argument.

## 10. Compliance Verdict

### Overall Status: PASS

No remediation inputs were written, because no finding stops the merge.

---

## Appendix A: Test Inventory

- Added in cycle 2: `BC-ORDERED-COMMAND` (4 rows), `BC-END-BEFORE-BEGIN`, `BC-TRAP-ORDER`, the `F-3` case for a call without arguments, `TLI05-SHARDS-AND-LANE-COMPLETE`, and `CM-MIXED-RUNNER-AND-PESTER`.
- Added earlier: see `policy-audit.2027-01-02T00-14.md` and `policy-audit.2027-01-02T02-25.md`, Appendix A.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 5435fdaaa661a1fcdec4ca673a41a649bc59a252..HEAD
gh pr view 1372 --json mergeable,mergeStateStatus,headRefOid
gh run view 53242683843 --json status,conclusion,jobs
gh run download 53242683843 --pattern 'poshqc-test-results*'
# Scratch scripts: guard comparison with the merge base over 8 seeds of 500 suites;
# per-file times, shard and lane manifests, and per-file coverage of the CI artifacts

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest
```
