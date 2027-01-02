# Policy Compliance Audit: Pester slow files and lane tags (#1307)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1` to head `e5f524bec8c8c994fa8be3ff38353a0d4cd4d403` (branch `bug/pester-slow-files-and-lane-tags-1307`, pull request #1372). The PR context artifacts carry the same head (generated 2027-01-01 23:46:56 UTC). The audit covers the full branch diff of 129 files: 70 outside the feature folder and 59 inside it.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 58 (8 production modules, 1 module manifest, 12 byte-identical copies, 37 test files) | 38094 total: 38081 passed, 13 skipped | ✅ 0 failures | 97.30% lines repo-wide (CI) | 97.24% lines repo-wide (local, without lanes); 97.32% in CI on the head | 100% of new and changed instrumented lines |
| Python | 2 (test files only) | 17696 total: 17689 passed, 7 skipped | ✅ 0 failures | 98.02% lines, 95.56% branches repo-wide | 98.02% lines, 95.56% branches repo-wide | N/A - no production Python file changed |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md
- PowerShell post-change coverage artifact: evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md, `artifacts/pester/powershell-coverage.xml` (read by the reviewer), and the merged report of CI run 53218578094
- Python baseline coverage artifact: evidence/baseline/ci-baseline.2027-01-01T20-28.md
- Python post-change coverage artifact: evidence/qa-gates/final-pytest.2027-01-01T23-44.md and `artifacts/python/coverage.json` (read by the reviewer)
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. PowerShell has no branch figure, because Pester does not measure branches.

---

## Executive Summary

The branch moves the Pester integration lane into its own CI job, makes the lane classifier parse tags, and removes repeated work from production modules and guard suites. The code is correct as far as this review could establish. Three reviewer comparisons against the merge base found identical output: the Python lexer over 266 inputs (371,551 tokens), the canonical JSON writer over 1,709 values, and the composed schema set.

CI run 53218578094 finished with success on the reviewed head while this review ran. The lane job, the aggregator, and `CI Required Gate` are green, and no shard holds a lane file.

The same run shows that the purpose of the item is not reached. `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53218578094` exits 1 with `DIAGNOSTIC_OUTLIER` for two files:

- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` at 330.2 s, against 333.5 s in the baseline run.
- `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` at 61.2 s, against 99.3 s.

Acceptance criterion AC-17 requires each of these files below 60 s, so it is not met. Both are blocking findings (CR-1 and CR-2), and both can be corrected on the branch. The other 13 files of the outlier set that stay in the shards are between 0.2 s and 43.9 s.

Verdict: REMEDIATION_REQUIRED.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python, ci-workflows, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer wrote its comparison scripts and the downloaded CI artifacts to the session scratch directory, outside the repository.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Shared values are computed on first use, and the aggregate planner cases pass alone (evidence/regression-testing/aggregate-cases-alone.2027-01-01T22-23.md) |
| Isolation | ✅ PASS | One behavior per new case; memos start empty on dot-source or `-Force` import |
| Fast execution | ❌ FAIL | Two unit files exceed the 60 s limit of the spec in CI run 53218578094: 330.2 s and 61.2 s (CR-1, CR-2) |
| Determinism | ✅ PASS | The seeded comparison prints its seed; no clock read, sleep, or random value without a seed |
| Readability | ✅ PASS | Case names carry an identifier and the scenario |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md: CI run 53187705660 on the merge base, reason `CI_BASELINE_OK` |
| No regression | ✅ PASS | Reviewer comparison of the merged CI reports of runs 53187705660 and 53218578094: no file has a lower line percentage |
| New file `PoshQC.Lane.psm1` | ✅ PASS | 100% (22/22) |
| Modified production files | ✅ PASS | 88.52% to 100%; see section 5 |
| Positive, negative, and edge cases | ✅ PASS | The reviewer found every new case identifier of `## Requirement Test Inventory` in the JUnit file of the final run and read the new suites that carry them |
| Error handling | ✅ PASS | Parse fallback, no lane file, missing and duplicate file, throw not cached |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.32% lines. Change: +0.02%. Both figures are merged CI reports. New/changed-code coverage: 100% of instrumented lines. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00%. Branches stayed at 95.56%. New/changed-code coverage: not applicable, test files only. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.2027-01-01T20-28.md and evidence/qa-gates/final-pytest.2027-01-01T23-44.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md.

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
| Review before merge | ✅ PASS | evidence/qa-gates/self-review.2027-01-01T23-45.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md and plan.2027-01-01T15-05.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | Content-keyed memos and one selector module |
| Reusability | ✅ PASS | Lane suffixes come from the existing policy functions; no suffix is written in the workflow |
| Extensibility | ✅ PASS | New parameters of `Invoke-PoshQCTest` are optional and default to the prior behavior |
| Separation of concerns | ✅ PASS | Lane selection, manifest, and completeness check are pure functions |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer. The largest changed file is `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` with 699. None reaches 700, and `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, docblocks, comments | ✅ PASS | The `DocsSchema.psm1` header describes the cache. One sentence in another skill is now incomplete (CR-3) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/final-static-powershell.2027-01-01T23-44.md and evidence/qa-gates/final-static-python.2027-01-01T23-44.md; reviewer formatter comparison of the 58 changed PowerShell files: 0 differences |
| Linting | ✅ PASS | Same artifacts; reviewer `Invoke-ScriptAnalyzer` run over the 58 files: 0 findings |
| Type checking | ✅ PASS | evidence/qa-gates/final-static-python.2027-01-01T23-44.md: pyright 0 errors; PowerShell has no type checker |
| Architecture boundaries | N/A | No boundary check is defined for these files |
| Testing | ✅ PASS | evidence/qa-gates/final-pester.2027-01-01T23-44.md and evidence/qa-gates/final-pytest.2027-01-01T23-44.md |
| Contract checks | ✅ PASS | Mirror, ledger, and brief contract tests are part of the final runs |
| Integration tests | ✅ PASS | CI run 53218578094: lane job 129 cases, 0 failures, 6 skipped by conditions that existed before the move |

The direct analyzer and formatter runs were needed because `Get-PoshQCFileList` enumerates without `-Force`, so a local Linux run skips files below dot folders.

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | evidence/other/lane-deviation.2027-01-01T21-51.md; residuals in evidence/regression-testing/runtime-before-after.2027-01-01T23-44.md |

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
| Analyzer and formatter clean | ✅ PASS | evidence/qa-gates/final-static-powershell.2027-01-01T23-44.md and the reviewer runs above |
| Suppressions justified | ✅ PASS | Two `PSUseShouldProcessForStateChangingFunctions` suppressions, each with a reason, on in-memory factories |
| Mirror copies identical | ✅ PASS | evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md; the parity tests pass |

### Section 3F: GitHub Actions

| Requirement | Status | Evidence |
|------------|--------|----------|
| modified-workflow-needs-green-run | ✅ PASS | `_poshqc.yml` changed. CI run 53218578094 has conclusion success and head SHA equal to the reviewed head, which satisfies condition (a) |
| Failure reaches the required check | ✅ PASS | The aggregator needs the lane job and exits 1 unless it succeeded; `CI Required Gate` needs the aggregator |

TypeScript, C#, and Bash: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester 5 or later, `*.Tests.ps1`, mirrored `tests/` tree | ✅ PASS | New suites sit beside the suites of the same source |
| No assertion removed or weakened | ✅ PASS | The reviewer's own comparison of all `Should` lines found three removed lines without an identical line, all in `PoshQcWorkflow.Tests.ps1`; each is replaced by a stricter line that the spec requires |

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pytest structure | ✅ PASS | `test_brief_names_pester_integration_lane_job` follows Arrange-Act-Assert |

---

## 5. Test Coverage Detail

| File | Lines covered | Line coverage | Baseline | Changed lines missed |
|------|---------------|---------------|----------|----------------------|
| `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | 109 of 111 | 98.20% | 98.00% | 0 |
| `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | 53 of 53 | 100% | 95.65% | 0 |
| `.claude/lib/docs/DocsPythonTokens.psm1` | 163 of 163 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsSchema.psm1` | 143 of 143 | 100% | 100% | 0 |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | 133 of 134 | 99.25% | 98.21% | 0 |
| `scripts/powershell/PoshQC/PoshQC.Lane.psm1` | 22 of 22 | 100% | new file | 0 |
| `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | 230 of 243 | 94.65% | 94.42% | 0 |
| `scripts/powershell/PoshQC/PoshQC.psm1` | 54 of 61 | 88.52% | 88.52% | 0 |

The merged CI report of run 53218578094 gives the same counts for all eight files.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, full local run without lanes | 38081 passed, 0 failed, 13 skipped; 427 s | evidence/qa-gates/final-pester.2027-01-01T23-44.md |
| Pytest, full local run | 17689 passed, 0 failed, 7 skipped; 142 s | evidence/qa-gates/final-pytest.2027-01-01T23-44.md |
| Pester, CI shards and lane | 39114 cases in 1033 files, 0 failures | CI run 53218578094, aggregator log |
| Runtime diagnostic | exit 1, `LANES_OK`, `DIAGNOSTIC_OUTLIER` | Reviewer run of `Invoke-TestCadence.ps1 diagnose` |

The reviewer ran no test suite.

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| `validate_evidence_locations.py --root` (reviewer run) | Exit 0, no violation | ✅ |
| Trial merge with `origin/main` at `33276909d` | No conflict | ✅ |
| Protected files | `config/test-cadence.json`, `config/test-execution-policy.json`, the leak allowlist, `DocsPythonTokens.Tests.ps1`, and the planner decision table are unchanged | ✅ |
| Tier classification | `quality-tiers.yml` exists. The changed modules are in listed T3 and T4 projects; property and mutation tests are not required | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no gate. Ledger entry 0016 was updated in a separate commit whose subject carries `reduction: 0016` | ✅ |
| Runtime outliers in the unit shards | Two files above 60 s (CR-1, CR-2) | ❌ |

## CI Cross-check

The outcomes below come from local evidence. CI run 53218578094 on the same head confirmed each of them before this audit was written.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format changes, 0 analyzer findings, 0 leak-scan failures | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | evidence/qa-gates/final-static-powershell.2027-01-01T23-44.md |
| poshqc / PowerShell QC | pass | 0 failures; 97.24% lines local, 97.32% in CI | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | evidence/qa-gates/final-pester.2027-01-01T23-44.md, evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md |
| poshqc / PowerShell QC integration lane | pass | 129 cases, 0 failures; the launcher refuses lane files, so the source is CI | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | CI run 53218578094, artifact `poshqc-test-results-integration-lane` |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failures in the local Linux run; its lane files ran only in CI | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | evidence/qa-gates/final-pester.2027-01-01T23-44.md |
| quality-checks7 / Python 3.13 static | pass | black, ruff, and pyright: 0 findings | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | evidence/qa-gates/final-static-python.2027-01-01T23-44.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% lines, 95.56% branches; `Enforce Python coverage thresholds` passed | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | evidence/qa-gates/final-pytest.2027-01-01T23-44.md |
| CI Required Gate | pass | not applicable | e5f524bec8c8c994fa8be3ff38353a0d4cd4d403 | CI run 53218578094 |

---

## 8. Gaps and Exceptions

### Identified Gaps

- CR-1 and CR-2 (blocking): two files of the outlier set are above 60 s in the PR-head run.
- The PR-head figures of AC-9, AC-16, AC-17, and AC-20 are not yet recorded in the feature folder. The orchestrator records them at S9.
- AC-23 needs a run on `main` after the merge. With the present outliers it would not pass.
- CR-3 to CR-6 are non-blocking.

### Approved Exceptions

None.

### Removed/Skipped Tests

No test was removed. The tagged and process-level blocks moved without a change to their code.

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Thresholds, shard count, and shard weights: unchanged, except that four entries of files that left the shards were removed. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt asks the reviewer to determine the scope.

---

## 9. Summary of Changes

The branch adds the CI integration-lane job with its selector and completeness check, a parsed lane classifier, two content caches, a faster JSON string escape, a faster lexer path, shared scans in the guard suites, shared planner row observations, four integration test files, and the matching documentation.

## 10. Compliance Verdict

### Overall Status: FAIL

Correctness, coverage, toolchain, and CI requirements pass. The runtime requirement of AC-17 is not met for two files. Remediation inputs: `remediation-inputs.2027-01-02T00-14.md`.

---

## Appendix A: Test Inventory

- New unit suites: `EpicMergeGateDirectPlanner.Observation`, `enforce-gate-suites.EpicStateIsolation.BlockContext`, `BlastRadiusConflict.MergeableMemo`, `DiscoveryEncoding.StringEscape`, `DocsPythonTokens.NameWhitespacePosition`, `DocsSchema.Cache`, `HookDependencyGraph.EdgeMemo`, `PoshQC.Lane`, `PoshQC.TestingLaneInclusion`.
- New lane suites: `PreToolUseDispatch.Parity.Integration`, `HookDispatchRunner.Integration`, `hook-dispatch.Integration`, `Measure-HookProcessCost.Integration`.
- Extended suites: `TestCadenceDiagnostic`, `PoshQcWorkflow`, `test-execution-policy.RepoConfig`, and two Python contract suites.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1..HEAD
git -C <worktree> merge-tree --write-tree origin/main HEAD
PYTHONPATH=<worktree> python3 <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
pwsh -NoProfile -File <worktree>/.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53218578094
gh pr checks 1372; gh run download 53218578094; gh run download 53187705660 -n poshqc-test-results
# Scratch scripts: Invoke-ScriptAnalyzer and Invoke-Formatter with pssa.settings.psd1 over the 58 changed files;
# output comparison of the lexer, canonical JSON, schema, and classifier functions with the merge base

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
```
