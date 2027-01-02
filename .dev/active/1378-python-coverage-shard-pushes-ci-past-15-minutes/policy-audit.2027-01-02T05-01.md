# Policy Compliance Audit: Python coverage shard pushes CI past 15 minutes (Issue #1378)

---

**Audit Date:** 2027-01-02
**Audit Type:** Initial review, full branch diff
**Code Under Test:** merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` of `origin/main` and reviewed head `a9b76cfec08e9a0cf874e2572034420036a4aba6`; 25 changed files, 4 of them outside the feature folder. No pull request exists.

**Coverage Metrics by Language:**

The totals come from the final full runs of the executor, which ran after the last commit that changes code (`7746af1f3`). Later commits change only the feature folder. This review read the raw reports and obtained the same figures.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 1 script, 1 test file | 39145 tests | 39132 pass, 0 fail, 13 skipped | 97.32% lines | 97.24% lines | 100.00% lines (all added executable lines of the script) |
| Python | 0 production files, 1 test file | 17703 tests | 17696 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | 98.02% lines (repository total; the branch changes 0 Python production lines) |

TypeScript, C#, and Bash have no changed files. The fourth file is the workflow `_quality-checks.yml`.

- PowerShell baseline coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md`
- PowerShell post-change coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pester-full.2027-01-02T04-57.md`
- Python baseline coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md`
- Python post-change coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pytest-full.2027-01-02T04-57.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds `--dist worksteal` to the pytest command of the Python 3.13 coverage shards, pins the flag with a contract test, and makes the combine job reject a test id that occurs more than once in the JUnit reports.

This review read the complete diff, read the scheduler source of the installed pytest-xdist 3.8.0, and ran the old and new verification function on 13 input forms and on the real reports of run 53244560893. It found no defect in the workflow or in the script. One blocking finding remains:

- **F1 (waiting for CI):** the branch changes a workflow, and no successful run exists for the reviewed head.

Two minor findings (M1, M2) are in the code review. They do not block.

The time saving is an estimate. Only CI runs of the pull request can confirm it.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` (one test file)
- PASS `.claude/rules/ci-workflows.md`, except the pending run (F1)
- N/A TypeScript and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary file is in the branch diff, and the worktree was clean before this review.

---

## Rejected Scope Narrowing

None. The caller requested a review of the whole diff from the merge base.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` exited 0 for the worktree.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | The new cases share only constant manifest text. |
| **Isolation** | PASS | Each case checks one rule of the verification function or of the shard step. |
| **Fast Execution** | PASS | In-memory text only. |
| **Determinism** | PASS | No clock, random value, or wait. |
| **Readability & Maintainability** | PASS | Each case has an ID and a scenario name; the Python test has a docstring. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run 53244560893, whose head is the merge base. |
| **No Coverage Regression** | PASS | `Select-PythonTestShard.ps1`: 89.86% to 90.67%. Python totals are equal. |
| **Changed Files Meet Thresholds** | PASS | 90.67% lines (68 of 75). |
| **New Code Coverage** | PASS | No added line is among the uncovered lines (37, 146, 269, 292, 293, 294, 296). |
| **Comprehensive Coverage** | PASS | SH13 cases and `test_shard_pytest_step_distributes_with_worksteal`. |
| **Positive Flows** | PASS | SH13-UNIQUE-IDS-PASS and SH09-VERIFY-PASSES. |
| **Negative Flows** | PASS | Repeated id in one report and in two reports. |
| **Edge Cases** | PASS | Case difference; one test name in two classes; reports without `testcase` elements. |
| **Error Handling** | PASS | SH13-DUPLICATE-ID-BEFORE-COUNT and SH13-ENTRY-DUPLICATE-EXIT-ONE. |
| **Concurrency** | N/A | The changed function has no concurrency. The scheduler is part of pytest-xdist. |
| **State Transitions** | N/A | No stateful component was added. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.32% lines -> Post-change: 97.24% lines. Change: -0.08% lines. New/changed-code coverage: 90.67% for the changed script and 100.00% for its added lines. Disposition: PASS. Evidence: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md` and `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pester-full.2027-01-02T04-57.md`. The baseline is a CI figure on Windows with the integration lane, and the post-change figure is a local Linux figure without that lane. The difference is in files that the branch does not change; S9 compares CI with CI.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: 98.02% lines (this is the repository total, because the branch changes 0 Python production lines). Disposition: PASS. Evidence: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md` and `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pytest-full.2027-01-02T04-57.md`.

Raw reports read by this review: `artifacts/pester/powershell-coverage.xml` (55271 covered, 1569 missed lines), `artifacts/pester/pester-junit.xml`, and `artifacts/python/lcov.info` (35901 of 36625 lines, 13314 of 13932 branches).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The Python assertions name the count and the mode; the Pester cases match the test id in the message. |
| **Arrange-Act-Assert Pattern** | PASS | The cases keep this order. |
| **Document Intent** | PASS | Docstring and case names. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process or network access. |
| **Use Mocks/Stubs** | PASS | The entry case uses the existing `FindFile` and `ReadText` seams. |
| **Environment Stability** | PASS | No temporary file. |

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
| **Document the plan** | PASS | `plan.2027-01-01T23-28.md`; all tasks are checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One flag and one loop. |
| **Reusability** | PASS | The reports are parsed once and used by both checks. |
| **Extensibility** | PASS | No signature changed. |
| **Separation of concerns** | PASS | The check is pure; I/O stays in the entry seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The check is in the function that verifies the shard results. |
| **At or below the 800-line hard limit** | PASS | 297, 348, and 559 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No new function. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `seenIds`, `testId`, `SHARD_DISTRIBUTION_MODE`. |
| **Docs/docstrings** | PASS | The script help and the function help state the new check. |
| **Comment why, not what** | PASS | The workflow comment and the script comment give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `static-powershell.2027-01-02T04-49.md` and `static-python.2027-01-02T04-49.md`. No changed PowerShell file is below a dot folder. |
| **2. Linting** | PASS | Same artifacts: 0 findings, including actionlint. |
| **3. Type checking** | PASS | Pyright: 0 errors. |
| **4. Testing** | PASS | Two full suites, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass on the code of `7746af1f3`. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and the research file. |
| **Update supporting documents** | PASS | The script help is complete. The workflow README lists the earlier checks only (M2, minor). |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | None of the four files has a bundle copy. |
| **modified-workflow-needs-green-run** | FAIL (waiting) | `_quality-checks.yml` changed. The branch is not on the remote and has no run (F1). The S9 CI green gate of the orchestrator remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final pull request head before DONE. |
| **Process-reduction ledger** | PASS | The branch removes no gate, test, or evidence. The step that entry 0016 pins is unchanged. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | No new project; `quality-tiers.yml` is unchanged. |
| **Requirement test inventory** | PASS | All 21 rows hold: the named tests exist and assert the requirement, and the three `NO-TEST` reasons for a property of the change hold, as does the one for the CI criteria. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings. |
| **Error handling** | PASS | The function throws with the test id; the entry function returns 1. A malformed report still throws. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`. |
| **Python: pytest under `tests/`** | PASS | `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Status |
|---|---|---|
| `scripts/ci/Select-PythonTestShard.ps1` | 90.67% (68 of 75) | PASS |

The uncovered lines exist in the base version also: the default seams and the entry call at the end of the file.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full (executor) | 39132 passed, 0 failed, 13 skipped, 362 s | PASS |
| pytest, full with `--dist worksteal` (executor) | 17696 passed, 0 failed, 7 skipped, 107 s | PASS |
| Probe of old and new verification function (this review) | 13 forms, results as expected | PASS |
| Mutation of the shard step in memory (this review) | 3 of 4 wrong forms rejected (M1) | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check --no-fix`, `pyright` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs | 0 findings, 0 failures | PASS |
| Workflow lint | actionlint 1.7.12 | 0 findings | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run exists for the reviewed head.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | a9b76cfec08e9a0cf874e2572034420036a4aba6 | static-python.2027-01-02T04-49.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | a9b76cfec08e9a0cf874e2572034420036a4aba6 | pytest-full.2027-01-02T04-57.md |
| poshqc / PowerShell QC static | pass | 0 findings | a9b76cfec08e9a0cf874e2572034420036a4aba6 | static-powershell.2027-01-02T04-49.md |
| poshqc / PowerShell QC | pass | 97.24% line, 0 failed | a9b76cfec08e9a0cf874e2572034420036a4aba6 | pester-full.2027-01-02T04-57.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1: no CI run for the reviewed head.
- AC6 to AC12 need runs of the pull request.
- The local full run used 8 workers. CI uses 4, so the local run shows only that the tests pass with this mode.
- 11 Python integration tests and the Pester integration lane did not run locally, as the repository policy requires. CI runs them.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

`--dist worksteal` in the shard step with a two-line comment; one contract test; a case-sensitive check for repeated test ids in Verify mode with six Pester cases; updated help text.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

Only the pending CI run (F1) is open. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell and Python policies
- Waiting: the workflow rule (F1)

### Recommendation

**Push the head, open the pull request, and wait for CI.**

---

## Appendix A: Test Inventory

- `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`: SH13-DUPLICATE-ID-ONE-REPORT, SH13-DUPLICATE-ID-TWO-REPORTS, SH13-DUPLICATE-ID-BEFORE-COUNT, SH13-CASE-DIFFERENCE-PASSES, SH13-UNIQUE-IDS-PASS, SH13-ENTRY-DUPLICATE-EXIT-ONE (new)
- `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`: `test_shard_pytest_step_distributes_with_worksteal` (new)

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff 8ae47115e..HEAD
env -u VIRTUAL_ENV poetry -C <worktree> run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
pwsh -NoProfile -File <scratch>/probe.ps1   # old and new Test-PythonTestShardResult
python <scratch>/c.py                       # test ids and sums of the JUnit reports of two CI runs
poetry run python <scratch>/m.py            # contract test against changed shard commands, in memory
gh run list --branch bug/python-coverage-shard-pushes-ci-past-15-minutes-1378
# Read from artifacts, not repeated
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --dist worksteal --cov --cov-branch
```

Results of the independent checks:

- The old function accepts a repeated id when the count is correct. The new function rejects it in one report, in two reports, and in a run with one report.
- Both versions accept the real reports of run 53244560893 (17713 tests). The new check adds about 20 ms. With one copied element, only the new version fails, and it names the test.
- Ids that differ only in case or in Unicode normal form stay separate. No false rejection was found.
- Runs 53242683843 and 53244560893 have the same 17713 ids without repetition. The sums of test time are 522, 980, 650, and 1401 s, as recorded.
- The job maxima of the baseline (10.9, 11.5, and 10.5 minutes) were recalculated from the stored job data and agree.
- pytest-xdist source: `worksteal` reassigns a test only after the worker has removed it from its queue under a lock. A running test cannot be taken.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
