# Policy Compliance Audit: Python coverage shard pushes CI past 15 minutes (Issue #1378)

---

**Audit Date:** 2027-01-02
**Audit Type:** Final review, full branch diff
**Code Under Test:** merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` of `origin/main` and reviewed head `12bc863fa2979eee707cb7a590673747187c71a0`; 33 changed files, 5 of them outside the feature folder. Pull request #1380.

**Coverage Metrics by Language:**

The post-change totals are the figures of the local full runs. CI run 53253179078 on `b8c9fd7b5` measured 97.32% lines for PowerShell, and 98.02% lines and 95.56% branches for Python.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 1 script, 1 test file | 39145 tests | 39132 pass, 0 fail, 13 skipped | 97.32% lines | 97.24% lines | 100.00% lines (all added executable lines of the script) |
| Python | 0 production files, 1 test file | 17703 tests | 17696 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches | 98.02% lines, 95.56% branches | 98.02% lines (repository total; the branch changes 0 Python production lines) |

TypeScript, C#, and Bash have no changed files. The other two files are the workflow `_quality-checks.yml` and the workflow README.

- PowerShell baseline coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md`
- PowerShell post-change coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pester-full.2027-01-02T04-57.md`
- Python baseline coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md`
- Python post-change coverage artifact: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pytest-full.2027-01-02T04-57.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds `--dist worksteal` to the pytest command of the Python 3.13 coverage shards, pins the flag with a contract test, makes the combine job reject a repeated test id, and updates the workflow README.

No blocking finding is open. F1 of the first review is resolved by two successful CI runs of the pull request. M1 and M2 of the first review are fixed in `b8c9fd7b5`, which this review read and tested independently.

This review downloaded the job data, logs, and artifacts of both runs and of the baseline run again, and calculated every figure for AC6 to AC11 with its own scripts. The results agree with the recorded evidence apart from rounding. All twelve criteria are met. Two informational notes are in the code review.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` (one test file)
- PASS `.claude/rules/ci-workflows.md`
- N/A TypeScript and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary file is in the branch diff, and the worktree was clean before this review.

---

## Rejected Scope Narrowing

None. The caller requested a review of the whole branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` exited 0 for the worktree.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | The new cases share only constant manifest text. Both CI runs passed with the new test order. |
| **Isolation** | PASS | Each case checks one rule of the verification function or of the shard step. |
| **Fast Execution** | PASS | In-memory text only. |
| **Determinism** | PASS | No clock, random value, or wait. |
| **Readability & Maintainability** | PASS | Each case has an ID and a scenario name; the Python test has a docstring that matches its assertions. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run 53244560893, whose head is the merge base. |
| **No Coverage Regression** | PASS | `Select-PythonTestShard.ps1`: 89.86% to 90.67%. CI totals are equal for both languages, and no Python file differs in covered lines or branches. |
| **Changed Files Meet Thresholds** | PASS | 90.67% lines (68 of 75). |
| **New Code Coverage** | PASS | No added line is among the uncovered lines (37, 146, 269, 292, 293, 294, 296). |
| **Comprehensive Coverage** | PASS | SH13 cases and `test_shard_pytest_step_distributes_with_worksteal`. |
| **Positive Flows** | PASS | SH13-UNIQUE-IDS-PASS and SH09-VERIFY-PASSES. |
| **Negative Flows** | PASS | Repeated id in one report and in two reports; missing, wrong, and overriding distribution flag. |
| **Edge Cases** | PASS | Case difference; one test name in two classes; reports without `testcase` elements. |
| **Error Handling** | PASS | SH13-DUPLICATE-ID-BEFORE-COUNT and SH13-ENTRY-DUPLICATE-EXIT-ONE. |
| **Concurrency** | N/A | The changed function has no concurrency. The scheduler is part of pytest-xdist. |
| **State Transitions** | N/A | No stateful component was added. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.32% lines -> Post-change: 97.24% lines. Change: -0.08% lines. New/changed-code coverage: 90.67% for the changed script and 100.00% for its added lines. Disposition: PASS. Evidence: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md` and `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pester-full.2027-01-02T04-57.md`. The post-change figure is local, on Linux and without the integration lane. Compared CI with CI, the figure is 97.32% before and after, as `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/ci-coverage-gate.2027-01-02T05-32.md` confirms.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: +0.00% lines. New/changed-code coverage: 98.02% lines (this is the repository total, because the branch changes 0 Python production lines). Disposition: PASS. Evidence: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md` and `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/qa-gates/pytest-full.2027-01-02T04-57.md`.

Raw reports read by this review: `artifacts/pester/powershell-coverage.xml` (55271 covered, 1569 missed lines), `artifacts/pester/pester-junit.xml`, `artifacts/python/lcov.info` (35901 of 36625 lines, 13314 of 13932 branches), and the combined `coverage.json` of each CI run (35901 of 36625 lines, 13313 of 13932 branches).

The local `lcov.info` was older than `b8c9fd7b5`. After reading it, this review ran the pytest selection of the phase gate again with coverage (87 passed, 0 failed), which replaced the file. It is now a selection report and has no repository total. The full local report remains in `artifacts/python/coverage.json`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The Python assertions print the flags or the mode that they found; the Pester cases match the test id in the message. |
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
| **At or below the 800-line hard limit** | PASS | 297, 348, and 562 logical lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No new function. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `seenIds`, `testId`, `SHARD_DISTRIBUTION_MODE`. |
| **Docs/docstrings** | PASS | The script help, the function help, and the test docstring state the checks. |
| **Comment why, not what** | PASS | The workflow comment and the script comment give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `static-powershell.2027-01-02T04-49.md` and `static-python.2027-01-02T04-49.md`. The test file changed later in `b8c9fd7b5`; this review ran Black on it, and the CI static job passed on that commit. |
| **2. Linting** | PASS | Same artifacts; Ruff on the changed test file: 0 findings. |
| **3. Type checking** | PASS | Pyright passed in the CI job `Python 3.13 static` on `b8c9fd7b5`. |
| **4. Testing** | PASS | Two local full suites and two full CI runs, 0 failures. |
| **Full toolchain loop** | PASS | CI ran every stage on `b8c9fd7b5`, the last commit that changes a file outside the feature folder. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and the research file. |
| **Update supporting documents** | PASS | The workflow README names the mode and the check for repeated ids in the order in which the job does them. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | None of the five files has a bundle copy. |
| **modified-workflow-needs-green-run** | PASS | Run 53253179078 of `ci.yml` succeeded on `b8c9fd7b5`. That commit is an ancestor of the reviewed head and the latest commit outside the feature folder; the one later commit changes only the feature folder. The S9 CI green gate of the orchestrator remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE. |
| **Process-reduction ledger** | PASS | The branch removes no gate, test, or evidence. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | No new project; `quality-tiers.yml` is unchanged. |
| **Requirement test inventory** | PASS | All 21 rows hold. R-001 and R-003 were checked again after the change of their test. |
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
| **Formatter and analyzer** | PASS | 0 drift, 0 findings; the CI job `PowerShell QC static` passed. |
| **Error handling** | PASS | The function throws with the test id; the entry function returns 1. |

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
| Pester, full, local | 39132 passed, 0 failed, 13 skipped | PASS |
| pytest, full, local | 17696 passed, 0 failed, 7 skipped | PASS |
| pytest, both CI runs, both shards | 17714 tests, 0 failed, 7 skipped in each run | PASS |
| Mutation of the steps in memory (this review) | 6 of 7 wrong forms rejected (I1) | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check`, `ruff check --no-fix`, `pyright` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | PoshQC runs | 0 findings, 0 failures | PASS |
| Workflow lint | actionlint 1.7.12 | 0 findings | PASS |

---

## CI Cross-check

The head is the last pushed commit. The reviewed head adds only files of the feature folder.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | b8c9fd7b5e3004b5a616b270f7e70d4965dc5974 | static-python.2027-01-02T04-49.md; run 53253179078 |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | b8c9fd7b5e3004b5a616b270f7e70d4965dc5974 | ci-run-measurement.2027-01-02T05-32.md; run 53253179078 |
| poshqc / PowerShell QC static | pass | 0 findings | b8c9fd7b5e3004b5a616b270f7e70d4965dc5974 | static-powershell.2027-01-02T04-49.md; run 53253179078 |
| poshqc / PowerShell QC | pass | 97.32% line, 0 failed | b8c9fd7b5e3004b5a616b270f7e70d4965dc5974 | ci-coverage-gate.2027-01-02T05-32.md; run 53253179078 |

---

## 8. Gaps and Exceptions

### Identified Gaps
- The reviewed head is not pushed. It differs from the tested commit only in the feature folder. The S9 gate must see a successful run on the final head.
- Two runs do not cover every runner speed. Run 2 had a reserve of 1.6 minutes, with 2.1 minutes of runner wait on its longest path.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

`--dist worksteal` in the shard step with a two-line comment; one contract test, later made stricter; a case-sensitive check for repeated test ids in Verify mode with six Pester cases; updated help text and workflow README.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

Coverage verdicts: PowerShell coverage PASS, Python coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell and Python policies
- PASS The workflow rule

### Recommendation

**Ready to merge after the S9 CI green gate passes on the final pushed head.**

---

## Appendix A: Test Inventory

- `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`: SH13-DUPLICATE-ID-ONE-REPORT, SH13-DUPLICATE-ID-TWO-REPORTS, SH13-DUPLICATE-ID-BEFORE-COUNT, SH13-CASE-DIFFERENCE-PASSES, SH13-UNIQUE-IDS-PASS, SH13-ENTRY-DUPLICATE-EXIT-ONE (new)
- `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`: `test_shard_pytest_step_distributes_with_worksteal` (new)

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff 8ae47115e..HEAD
gh api repos/drmoisan/drm-harness/actions/runs/<run>/jobs        # also artifacts and job logs
gh run download <run> -p 'python-coverage*'
python <scratch>/rev1378/jobs.py                                 # totals, waits, job and artifact names
python <scratch>/rev1378/use.py                                  # worker use, test ids, combined coverage
poetry run python <scratch>/rev1378/mut.py                       # contract test against changed commands, in memory
poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
poetry run black --check <changed test file>
poetry run ruff check --no-fix <changed test file>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <four test files of the phase gate> --cov-report=lcov:artifacts/python/lcov.info --cov
# Read from artifacts, not repeated
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --dist worksteal --cov --cov-branch
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
