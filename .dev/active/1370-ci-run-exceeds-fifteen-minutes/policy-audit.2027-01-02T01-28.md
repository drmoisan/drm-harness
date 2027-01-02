# Policy Compliance Audit: CI run exceeds fifteen minutes (Issue #1370)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full re-audit after the CI runs of pull request #1373
**Code Under Test:** merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec` of `origin/main` and reviewed head `d249a4473275ba045ff22e5e2f3b379a41806f07`; 85 changed files. The head of pull request #1373 on GitHub is `b3d24b8ce`; the reviewed head adds one commit that is not pushed.

**Coverage Metrics by Language:**

The totals come from the CI reports of the merge-base run 53217345447 and the pull request run 53227625574. This review downloaded both reports and read them. Run 53226154563 gives the same PowerShell figures. Since the last reviewed head (`77cd42e76`), only files in the feature folder changed (confirmed with `git diff --name-only`), so the code, test, and workflow checks of the earlier reviews remain valid.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 modules with bundle copies; 10 test files | 38806 tests (Windows shards) | 38787 pass, 0 fail, 19 skipped | 97.31% lines | 97.31% lines | 98.56% lines (411 of 417, the three changed modules) |
| Python | 0 files | 17712 tests | 17705 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | N/A (no Python file changed) |

TypeScript, C#, and Bash have no changed files. The remaining files are YAML, JSON, Markdown, and one stored patch.

- PowerShell baseline coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md`
- PowerShell post-change coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/ci-coverage-gate.2027-01-02T01-24.md`
- Python baseline coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md`
- Python post-change coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/ci-coverage-gate.2027-01-02T01-24.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch runs the PowerShell CI jobs through the concurrent Pester runner, adds an outer shard to that runner, gives every CI job a 15-minute limit, and replaces the shard weights. Two full CI runs on the pull request succeeded in 12.9 and 12.4 minutes. The merge-base run took 24.3 minutes.

No blocking finding remains:

- **F2 is resolved.** Runs 53226154563 and 53227625574 succeeded and contain the latest commit outside the feature folder.
- **AC14 stays open and does not block the merge (W1).** Shard 1 and the static job take 8.6 to 9.9 minutes, above the target of about 8. The reason is in the feature audit.
- **W2, not blocking:** the pull request closes the issue, and no open item covers the static job.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/ci-workflows.md`
- N/A Python, TypeScript, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS The temporary workflow `ci-time-probe-1370.yml` and the temporary failing test are not in the branch diff.

---

## Rejected Scope Narrowing

None. The caller requested a review of the complete branch diff. The permission to cite earlier evidence is not a narrowing; its condition (changes in the feature folder only) was verified.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root .` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own state; the suites run in concurrent processes. |
| **Isolation** | PASS | Process start, files, registry, memory, and time are injected seams. |
| **Fast Execution** | PASS | In the last review, the 285 tests of the selection took 22 seconds, including the coverage preparation. |
| **Determinism** | PASS | Fixed clock, no wait, no random value. |
| **Readability & Maintainability** | PASS | Each test has an ID and a scenario name. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Merge-base CI run 53217345447. |
| **No Coverage Regression** | PASS | 1527 missed lines in the merge-base run and in both pull request runs. In a comparison of all 543 files, only the three changed modules differ, and none has more missed lines. |
| **Changed Files Meet Thresholds** | PASS | Lowest changed module: 97.91% lines, in CI. |
| **New Code Coverage** | PASS | Of the new lines, only the default seam that calls `CreateSubKey` (1 line) is uncovered on Linux. The Windows CI runs cover it. |
| **Comprehensive Coverage** | PASS | OS01 to OS10, CP09, CP10, SB02, SB03, TR01 to TR04, PS13 to PS15, WF07 to WF09, TL01 to TL03. |
| **Positive Flows** | PASS | OS01, OS02, and OS08. |
| **Negative Flows** | PASS | All six incomplete combinations (OS03), the combination with a test path (OS04), and four invalid values (OS05). |
| **Edge Cases** | PASS | Apostrophe in the list path (PS01); 3 and 400 files (PS15). |
| **Error Handling** | PASS | OS07, OS10, and TR02. |
| **Concurrency** | PASS | Order of manifest, registry key, list file, and first start: OS02, OS09, and PS14. |
| **State Transitions** | N/A | No stateful component was added. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.31% lines. Change: +0.00% lines. New/changed-code coverage: 98.56% (411 of 417 lines of the changed modules). Disposition: PASS. Evidence: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md` and `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/ci-coverage-gate.2027-01-02T01-24.md`. Counters: 55187 covered and 1527 missed before; 55207 covered and 1527 missed after.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: N/A (no Python file changed). Disposition: PASS. Evidence: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md` and `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/ci-coverage-gate.2027-01-02T01-24.md`. Both runs cover 35901 of 36625 lines and 13313 of 13932 branches.

Raw reports read by this review: the artifacts `poshqc-test-results` (all three runs) and `python-coverage` (merge base and 53227625574). The recorded comparison of the two runs has the result `COMPARE_OK` for both suites.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | `-Because` text on order, count, and limit assertions. |
| **Arrange-Act-Assert Pattern** | PASS | The cases keep this order. |
| **Document Intent** | PASS | Each new suite has a header. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or registry access in the added tests. |
| **Use Mocks/Stubs** | PASS | Injected script blocks. |
| **Environment Stability** | PASS | No temporary file. Workflow tests read committed files in place. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | Research file in the feature folder. |
| **Document the plan** | PASS | `plan.2027-01-01T15-56.md` and `remediation-plan.2027-01-02T00-30.md`. Rows R-011, R-012, and R-018 now match the delivered change. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | The existing runner gets optional parameters; no second runner. |
| **Reusability** | PASS | Shard selection, manifest, and merge code are reused. The log-printing lines appear twice in the workflow, as the plan states. |
| **Extensibility** | PASS | New parameters are optional, with defaults that keep the earlier batch size. |
| **Separation of concerns** | PASS | I/O stays in seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The registry preparation is beside the coverage preparation of the same run. |
| **At or below the 800-line hard limit** | PASS | Largest covered file: `PoshQC.Parallel.psm1`, 676 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | The new registry function is internal. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs. |
| **Docs/docstrings** | PASS | Comment-based help covers each new parameter. |
| **Comment why, not what** | PASS | Comments state the reason for the registry key, the list file, and the worker count. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `powershell-static.2027-01-01T23-49.md` and `python-static.2027-01-01T23-49.md`. No changed PowerShell file is below a dot folder. |
| **2. Linting** | PASS | Same artifacts: 0 findings. |
| **3. Type checking** | PASS | Pyright: 0 errors. |
| **4. Testing** | PASS | Two full CI runs with 0 failures on the merged tree, and two full local suites with 0 failures. |
| **Full toolchain loop** | PASS | One clean pass at `4fff68958`. Later commits change the feature folder and the extension changelog, and merge `origin/main`; no file was changed on both sides of that merge. The two CI runs on the pull request confirm the merged tree. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and `ci-probe-comparison.2027-01-01T23-45.md`. |
| **Update supporting documents** | PASS | Both READMEs, the brief, and the extension changelog are updated. The changelog entry agrees with the code. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The check at `a87dd9e94` found no drift, and no source or generated file has changed since. |
| **Mirror parity** | PASS | Equal hashes of the three modules, the README, and the four copies of the brief. |
| **modified-workflow-needs-green-run** | PASS | Condition (b) holds. Run 53227625574 (`ci.yml`, success) has head `b3d24b8ce`, an ancestor of the reviewed head. It contains `0f78c3bee`, the latest commit that changes a path outside the feature folder. All later commits change the feature folder only. The S9 CI green gate of the orchestrator remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final pull request head before DONE. |
| **Process-reduction ledger** | PASS | The branch removes no gate, test, or evidence. It updates recorded wording in entries 0001, 0011, and 0016 in one commit with the `reduction:` token. The ledger replay and chain suites passed at `a87dd9e94`; their inputs have not changed since. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | No new project; `quality-tiers.yml` is unchanged. |
| **Requirement test inventory** | PASS | All 30 rows of the plan and the 3 rows of the remediation plan hold. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. No Python file changed. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings. |
| **Parameter validation** | PASS | Ranges by attributes; combinations checked before any work. |
| **Error handling** | PASS | A failed preparation returns exit code 1 with a message; a failed registry call throws before any child starts. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/powershell/PoshQC/` and `tests/scripts/workflows/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Status |
|---|---|---|
| `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | 97.91% (234 of 239) | PASS |
| `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` | 99.12% (112 of 113) | PASS |
| `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | 100.00% (65 of 65) | PASS |

These are the figures of both CI runs. The missed line counts (5, 1, and 0) equal those of the merge-base run.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Windows shards, run 53226154563 | 38806 tests, 0 failed, 19 skipped | PASS |
| Windows shards, run 53227625574 | 38806 tests, 0 failed, 19 skipped | PASS |
| Windows shards, merge-base run 53217345447 | 38760 tests, 0 failed, 19 skipped | PASS |
| Linux hook suites, all three runs | 20366 tests, 0 failed, 8 skipped | PASS |
| pytest with coverage, run 53227625574 | 17705 passed, 0 failed, 7 skipped | PASS |
| Full local suites (executor) | 37857 Pester and 17688 pytest tests passed, 0 failed | PASS |

The 46 added tests are in seven test files that this branch adds or changes. No other file has a different count.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs | 0 findings, 0 failures | PASS |
| Generation | `Invoke-HarnessGeneration.ps1 -Check` (at `a87dd9e94`) | no drift | PASS |

---

## CI Cross-check

Each row was also compared with run 53227625574 on `b3d24b8ce`; all of these checks succeeded there. The full run on the final pull request head is still required by S9.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | d249a4473275ba045ff22e5e2f3b379a41806f07 | python-static.2027-01-01T23-49.md; run 53227625574 |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`: success) | d249a4473275ba045ff22e5e2f3b379a41806f07 | ci-coverage-gate.2027-01-02T01-24.md; run 53227625574 |
| poshqc / PowerShell QC static | pass | 0 findings | d249a4473275ba045ff22e5e2f3b379a41806f07 | powershell-static.2027-01-01T23-49.md; run 53227625574 |
| poshqc / PowerShell QC | pass | 97.31% line, 0 failed | d249a4473275ba045ff22e5e2f3b379a41806f07 | ci-coverage-gate.2027-01-02T01-24.md; run 53227625574 |
| poshqc / PowerShell hook suites (Linux) | pass | 20366 tests, 0 failed | d249a4473275ba045ff22e5e2f3b379a41806f07 | ci-full-runs.2027-01-02T01-24.md; run 53227625574 |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC14 is open (W1). It does not block the merge.
- The reviewed head `d249a4473` and the files of this review are not pushed. The final pull request head needs its own successful CI run before the merge (S9).
- The recorded claim that only #1307 is needed for AC14 is incomplete: the static job also exceeds the target.
- The evidence writer of `Invoke-TestCadence.ps1 compare` raises an exception for a missing `reason` property. This branch does not change that script. A separate issue is suitable.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

Outer-shard parameters, a batch-size parameter, a list file for child processes, and a registry preparation in the concurrent runner; both PowerShell test jobs moved to that runner; 21 job time limits with a contract test; new shard weights; updated documents and mirrors. Remediation cycle 1 corrected the spec and the plan, and added a changelog entry. Since the last review, the branch has only added records.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No blocking finding is open. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS (no changed file).

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy
- PASS Workflow rule (F2 resolved)

### Recommendation

**Go. Push the final head, wait for its CI run, and then merge.**

---

## Appendix A: Test Inventory

- `tests/scripts/powershell/PoshQC/`: `ParallelOuterShard` and `ParallelTestRegistry` (new); `ParallelCoverage`, `ParallelCoverageSwitch`, `ParallelSchedule`, `ParallelScoped`, and `RunSettings` (changed)
- `tests/scripts/workflows/`: `CiJobTimeLimit` (new); `PoshQcWorkflow` and `HarnessSelfTestWorkflow` (changed)

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff --name-only 77cd42e76 HEAD -- . ":!<feature-folder>"
git log b3d24b8ce..HEAD -- . ":!<feature-folder>"
gh run view <run> --json headSha,conclusion,event,jobs
gh api repos/drmoisan/drm-harness/actions/runs/<run>/artifacts
gh run download <run> -n poshqc-test-results
gh run download <run> -n poshqc-linux-hook-test-results
gh run download <run> -n python-coverage
gh pr view 1373 --json headRefOid,mergeStateStatus,statusCheckRollup,body
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
# Read from artifacts, not repeated
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
```

This review ran no local test suite. The downloaded CI reports supply all test and coverage figures.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
