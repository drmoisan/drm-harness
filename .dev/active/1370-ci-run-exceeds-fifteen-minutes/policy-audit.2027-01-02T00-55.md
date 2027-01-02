# Policy Compliance Audit: CI run exceeds fifteen minutes (Issue #1370)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full re-audit after remediation cycle 1
**Code Under Test:** merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec` of `origin/main` and reviewed head `77cd42e769ffaefcea4eb64c25a07173cda5c8fd`; 78 changed files. No pull request exists.

**Coverage Metrics by Language:**

The PowerShell and Python totals come from the final full runs of the executor. Those runs finished before the merge of `origin/main` into the branch (`a87dd9e94`). Since that merge commit, the diff has Markdown files only (11 files), which this review confirmed with `git diff --name-only`. The first review ran a selection of 3480 tests at `a87dd9e94`. This review ran 285 tests again on the reviewed head, because the coverage report of the earlier run no longer existed (Appendix B).

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 modules with bundle copies; 10 test files | 37876 tests | 37857 pass, 0 fail, 19 skipped | 97.30% lines | 97.23% lines | 98.32% lines (410 of 417, the three changed modules) |
| Python | 0 files | 17695 tests | 17688 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | N/A (no Python file changed) |

TypeScript, C#, and Bash have no changed files. The remaining files are YAML, JSON, Markdown, and one stored patch.

- PowerShell baseline coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-01T21-00.md`
- PowerShell post-change coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/pester-full.2027-01-02T00-17.md`
- Python baseline coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-01T21-00.md`
- Python post-change coverage artifact: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/pytest-full.2027-01-02T00-17.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch runs the PowerShell CI jobs through the concurrent Pester runner, adds an outer shard to that runner, gives every CI job a 15-minute limit, and replaces the shard weights. In the accepted probe run, the PowerShell job group took 11.3 minutes, compared with 24.4 minutes before.

This review read the complete branch diff again. It found no defect in the code, the workflows, the tests, or the corrected documents. One blocking finding remains:

- **F2 (waiting for CI):** the branch changes workflows, and no successful run exists for the reviewed head.

The earlier findings are resolved:

- **F1:** spec section 1, AC3, and plan rows R-011, R-012, and R-018 now agree with the code and the tests.
- **M1:** `extensions/drm-harness/CHANGELOG.md` has an entry for the new parameters.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/ci-workflows.md`, except the pending run (F2)
- N/A Python, TypeScript, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS The temporary workflow `ci-time-probe-1370.yml` and the temporary failing test are not in the branch diff.

---

## Rejected Scope Narrowing

None. The caller requested a review of the complete branch diff. The permission to cite earlier test evidence is not a narrowing; its condition (Markdown changes only) was verified.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root .` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own state; the suites run in concurrent processes. |
| **Isolation** | PASS | Process start, files, registry, memory, and time are injected seams. |
| **Fast Execution** | PASS | The 285 tests of the reviewer selection took 22 seconds, including the coverage preparation. |
| **Determinism** | PASS | Fixed clock, no wait, no random value. |
| **Readability & Maintainability** | PASS | Each test has an ID and a scenario name. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run 53187705660. |
| **No Coverage Regression** | PASS | The probe run has 1521 missed lines, equal to the baseline run. |
| **Changed Files Meet Thresholds** | PASS | Lowest changed module: 97.91% lines. |
| **New Code Coverage** | PASS | Of the new lines, only the default seam that calls `CreateSubKey` (1 line) is uncovered on Linux. The Windows probe covers it. |
| **Comprehensive Coverage** | PASS | OS01 to OS10, CP09, CP10, SB02, SB03, TR01 to TR04, PS13 to PS15, WF07 to WF09, TL01 to TL03. |
| **Positive Flows** | PASS | OS01, OS02, and OS08. |
| **Negative Flows** | PASS | All six incomplete combinations (OS03), the combination with a test path (OS04), and four invalid values (OS05). |
| **Edge Cases** | PASS | Apostrophe in the list path (PS01); 3 and 400 files (PS15). |
| **Error Handling** | PASS | OS07, OS10, and TR02. |
| **Concurrency** | PASS | Order of manifest, registry key, list file, and first start: OS02, OS09, and PS14. |
| **State Transitions** | N/A | No stateful component was added. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.23% lines. Change: -0.07% lines. New/changed-code coverage: 98.32% (410 of 417 lines of the changed modules). Disposition: PASS. Evidence: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-01T21-00.md` and `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/pester-full.2027-01-02T00-17.md`. The baseline is a CI figure on Windows and the post-change figure is a local Linux figure, so the difference is not a regression. The probe run on Windows has 97.31%: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/regression-testing/ci-probe-comparison.2027-01-01T23-45.md`.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: N/A (no Python file changed). Disposition: PASS. Evidence: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-01T21-00.md` and `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/pytest-full.2027-01-02T00-17.md`.

Raw reports: the first review read the full-run `artifacts/pester/powershell-coverage.xml` (54873 covered, 1566 missed lines), which a later selection run replaced. This review read `artifacts/python/lcov.info` (35901 of 36625 lines, 13314 of 13932 branches) and the Pester report of its own selection (the three changed modules).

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
| **4. Testing** | PASS | Two full suites, 0 failures. Reviewer selection on the reviewed head: 285 tests, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass at `4fff68958`. Later commits change the feature folder and the extension changelog, and merge `origin/main`; no file was changed on both sides of that merge. CI on the pull request is the full confirmation of the merged tree. |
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
| **modified-workflow-needs-green-run** | FAIL (waiting) | 12 workflow files changed. The newest successful run, 53216604426, has head `74acabe22` and is a run of the removed probe workflow. Later commits change the shard weights, the workflow folder, merged files, and the changelog, so it does not qualify (F2). The S9 CI green gate of the orchestrator remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final pull request head before DONE. |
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
| `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` | 98.23% (111 of 113) | PASS |
| `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | 100.00% (65 of 65) | PASS |

The full run and the reviewer selection run on the reviewed head give the same figures. The uncovered lines are 327, 328, 330, 331, and 542 of the first module, and the default seams in lines 52 and 120 of the second.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full (executor) | 37857 passed, 0 failed, 19 skipped, 526 s | PASS |
| pytest, full (executor) | 17688 passed, 0 failed, 7 skipped, 181 s | PASS |
| Pester selection on the reviewed head (this review) | 285 tests, 0 failed, 22 s | PASS |
| Pester selection at `a87dd9e94` (first review) | 3480 tests, 0 failed, 53 s | PASS |
| pytest mirror and brief tests at `a87dd9e94` (first review) | 28 passed, 0 failed | PASS |
| Pester remediation gate (executor) | 24 tests, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs | 0 findings, 0 failures | PASS |
| Generation | `Invoke-HarnessGeneration.ps1 -Check` (at `a87dd9e94`) | no drift | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run exists for the reviewed head.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 77cd42e769ffaefcea4eb64c25a07173cda5c8fd | python-static.2027-01-01T23-49.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | 77cd42e769ffaefcea4eb64c25a07173cda5c8fd | pytest-full.2027-01-02T00-17.md |
| poshqc / PowerShell QC static | pass | 0 findings | 77cd42e769ffaefcea4eb64c25a07173cda5c8fd | powershell-static.2027-01-01T23-49.md |
| poshqc / PowerShell QC | pass | 97.23% line, 0 failed | 77cd42e769ffaefcea4eb64c25a07173cda5c8fd | pester-full.2027-01-02T00-17.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | 77cd42e769ffaefcea4eb64c25a07173cda5c8fd | pester-full.2027-01-02T00-17.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F2, described in the code review and the remediation inputs.
- The remote branch is at `9e36f6868`. The reviewed head must be pushed before the pull request is opened.
- AC10 to AC14 need runs of the pull request.
- No run has used the new shard weights. The values are verified; their effect on the times is not.
- The full suites ran before the merge of `origin/main`, which added test files of issue #1298. The reviews ran selections on the merged tree, not the full suites. CI is the full confirmation.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

Outer-shard parameters, a batch-size parameter, a list file for child processes, and a registry preparation in the concurrent runner; both PowerShell test jobs moved to that runner; 21 job time limits with a contract test; new shard weights; updated documents and mirrors. Remediation cycle 1 corrected the spec and the plan, and added a changelog entry.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

Only the pending CI run (F2) is open. F1 and M1 of the first review are resolved. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS (no changed file).

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy
- Waiting: the workflow rule (F2)

### Recommendation

**Push the reviewed head, open the pull request, and wait for CI.**

---

## Appendix A: Test Inventory

- `tests/scripts/powershell/PoshQC/`: `ParallelOuterShard` and `ParallelTestRegistry` (new); `ParallelCoverage`, `ParallelCoverageSwitch`, `ParallelSchedule`, `ParallelScoped`, and `RunSettings` (changed)
- `tests/scripts/workflows/`: `CiJobTimeLimit` (new); `PoshQcWorkflow` and `HarnessSelfTestWorkflow` (changed)

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review on the reviewed head
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection> -Coverage
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
git diff --name-only a87dd9e94 77cd42e76
git diff origin/main...HEAD
gh run list --branch bug/ci-run-exceeds-fifteen-minutes-1370
# Read from artifacts, not repeated
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
```

Selection: all `PoshQC.Parallel*` suites, `RunSettings`, `ShardWeights`, `CiJobTimeLimit`, `PoshQcWorkflow`, `HarnessSelfTestWorkflow`, and `copilot-layer-retirement` (it reads the changelog). The first call ended with exit code 75, which is a queue timeout and not a failure. The report in `artifacts/pester/` is that of this selection and supplies per-file figures only.

Independent checks of this review:

- Changes since `a87dd9e94`: 11 files, all Markdown.
- The three modules and the PoshQC README are byte-identical to their bundle copies, and the four copies of the brief have equal hashes.
- `artifacts/python/lcov.info` has 35901 of 36625 lines and 13314 of 13932 branches, equal to the recorded full run.
- The weights file has 1008 entries in ordinal order. The recalculation of all medians was done by the first review; the file has not changed since.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
