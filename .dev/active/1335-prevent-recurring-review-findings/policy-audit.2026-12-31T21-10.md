# Policy Compliance Audit: Prevent recurring review findings (Issue #1335)

---

**Audit Date:** 2026-12-31
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` of `main` and reviewed head `50838a8d30c0127fafebeeb24eeabc9bd337af81`; the diff between them holds 56 files, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 5 files (2 new production, 3 new test) | 34725 tests | 34706 pass, 1 fail (environment; passes in the review re-run), 18 skipped | 97.06% lines | 97.09% lines | 100.00% |
| Python | 2 files (tests only) | 17195 tests | 17189 pass, 0 fail, 6 skipped | 98.00% lines, 95.50% branches | 98.00% lines, 95.50% branches | No production line changed; 98.00% lines and 95.50% branches repository-wide |

TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are Markdown and evidence records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1335-prevent-recurring-review-findings/evidence/baseline/pester.2026-12-31T18-03.md`
- PowerShell post-change coverage artifact: `.dev/active/1335-prevent-recurring-review-findings/evidence/qa-gates/final-pester.2026-12-31T20-20.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds a PowerShell classifier for recorded review findings, a generated report, a tier check inside the staging step of both `orchestrate` skills, and two self-review rows in both `atomic-plan-contract` skills. The audit covers the full branch diff against `main`. No blocking policy finding was identified.

The final full Pester run exited 1 on one test that also failed in the Phase 0 baseline. The reviewer ran that test file with an interpreter named `python` on PATH and it passed, so the failure is a condition of this machine. The full Pester run precedes the merge of `origin/main`; the merged tree was covered by the sync check that the test cadence prescribes. CI at the pull request head must confirm the full pass.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (`scripts/dev-tools` and `scripts/dev_tools` have entries)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md` (test files only)
- N/A TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch. The two new scripts are kept and tested.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow and did not narrow the scope.

## Evidence Location Compliance

PASS. `git diff --name-only` for the branch lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root .` exited 0. All evidence is under `.dev/active/1335-prevent-recurring-review-findings/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own input; the suites pass in parallel shards and under `pytest -n auto`. |
| **Isolation** | PASS | Disk commands and the root resolver are mocked; each case asserts one rule. |
| **Fast Execution** | PASS | In-memory text and parser checks. |
| **Determinism** | PASS | No clock or network. The sample generator takes its seed as a parameter. |
| **Readability & Maintainability** | PASS | Case names begin with the identifier of the plan inventory. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester.2026-12-31T18-03.md` and `evidence/baseline/pytest.2026-12-31T18-08.md`. |
| **No Coverage Regression** | PASS | PowerShell 97.06% to 97.09% lines. Python 98.00% lines and 95.50% branches, unchanged. |
| **Changed Files Meet Thresholds** | PASS | No existing production file changed. |
| **New Code Coverage** | PASS | `ReviewFinding.psm1` 100.00% (369 of 369 lines) and `Get-ReviewFindingReport.ps1` 100.00% (19 of 19 lines) in the review re-run, against 85%. |
| **Positive Flows** | PASS | Report, sample, labels, each cause, and each blocking form. |
| **Negative Flows** | PASS | Non-blocking forms, PASS files, rejected label rows, and missing files. |
| **Edge Cases** | PASS | Fences, malformed tables, impossible dates, period boundaries, and reversed input order. |
| **Error Handling** | PASS | Six error cases assert exit 1, the exact message, and empty standard output. |
| **Concurrency** | N/A | Single-threaded functions. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.06% lines -> Post-change: 97.09% lines. Change: +0.03% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1335-prevent-recurring-review-findings/evidence/qa-gates/final-pester.2026-12-31T20-20.md`.
- Python: Baseline: 98.00% lines -> Post-change: 98.00% lines. Change: +0.00% lines. New/changed-code coverage: 98.00% lines and 95.50% branches repository-wide; no production Python line changed, because both changed files are tests. Disposition: PASS. Evidence: `.dev/active/1335-prevent-recurring-review-findings/evidence/qa-gates/final-pytest.2026-12-31T20-07.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Exact-value assertions; the contract tests list the missing fragments. |
| **Arrange-Act-Assert Pattern** | PASS | Followed; short cases join the last two steps. |
| **Document Intent** | PASS | Descriptive names, file comments, and docstrings. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file in the new tests. |
| **Use Mocks/Stubs** | PASS | The one read function and the root resolver are mocked. |
| **Environment Stability** | PASS | Paths resolve from `$PSScriptRoot`. The environment-dependent failure is in a test that the branch does not change. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md`, `spec.md`, and `user-story.md`. |
| **Read existing change plans** | PASS | The research file lists the existing checks and the rejected candidates. |
| **Document the plan** | PASS | `plan.2026-12-31T11-49.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One module and one entry script. The preventions reuse an existing check and an existing self-review. |
| **Reusability** | PASS | The default root reuses `Resolve-DevelopmentDocsRoot`. |
| **Extensibility** | PASS | Causes are one ordered table. |
| **Separation of concerns** | PASS | `Read-ReviewFindingSource` is the only function that accesses the disk, and a test asserts this. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Parsing, classification, merging, sampling, and rendering of one record type. |
| **At or below the 800-line hard limit** | PASS | Logical lines: module 698, script 67, Pester files 528, 194, and 157, pytest files 506 and 604. None reaches 700, and `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | Eleven functions are exported; helpers are private. |
| **No circular dependencies** | PASS | The module imports nothing. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs and a common noun prefix. |
| **Docs/docstrings** | PASS | Comment-based help on exported functions; docstrings on the new pytest functions. |
| **Comment why, not what** | PASS | Comments state rule boundaries. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Read from `sync-check.2026-12-31T19-56.md` on the merged tree: 0 files rewritten. |
| **2. Linting** | PASS | Same artifact: PSScriptAnalyzer and Ruff report 0 findings. |
| **3. Type checking** | PASS | Same artifact: Pyright reports 0 errors and 0 warnings. |
| **4. Testing** | PASS | Judged as no failure attributable to the branch. See the Executive Summary and `evidence/qa-gates/review-rerun.2026-12-31T21-10.md`. |
| **Full toolchain loop** | PASS | Final QA loop, main merge, and sync check. The full Pester run precedes the merge; see section 8. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with the issue number. |
| **Design choices explained** | PASS | `spec.md` and plan decisions D1 to D10. |
| **Update supporting documents** | PASS | Four skills and their bundle copies are updated together. |
| **Provide next steps** | PASS | Limits are stated in `self-review.2026-12-31T20-20.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | The reviewer compared the four source and bundle pairs at the head; all are identical. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | N/A | The change adds checks. The deleted paragraph was a duplicate, and the remaining copy states the same rule for each command-step artifact. The ledger chain suite passes in the review re-run. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | Tier check exit 0 with 41 entries and 41 projects. `scripts/dev-tools` is classified T4, for which property and mutation tests are not required. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 rewrites, 0 findings, 0 errors. |
| **Typing** | PASS | All new functions are annotated; no `Any` and no suppression. |
| **Error handling** | N/A | No production code changed. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings. One suppression in production code and one in each of two test files, each with a justification. |
| **Advanced functions** | PASS | `CmdletBinding` or typed parameters on exported functions. |
| **Parameter validation** | PASS | Mandatory parameters, with explicit checks for sample size and label rows. |
| **Avoid global state** | PASS | Script-scope values are constant patterns. |
| **Error handling** | PASS | Errors name the file or row. The entry script writes the message and exits 1. |
| **Approved verbs** | PASS | Read, Get, ConvertFrom, ConvertTo, New, Merge, Format, and Test. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Framework** | PASS | pytest only, parametrized over the four skill copies. |
| **Location and naming** | PASS | Existing files under `tests/scripts/dev_tools/`. |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `It`, `-TestCases`, `BeforeAll`, and module-scoped mocks. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Assertions are on returned objects, rendered lines, and exit codes. Two cases inspect the syntax tree to pin the parameter list and the single read function. |
| **Organization** | PASS | `tests/scripts/dev-tools/` mirrors `scripts/dev-tools/`. |
| **File Naming** | PASS | All files end in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### ReviewFinding.psm1 (two test files)

| Test Name | Scenario Type | Status |
|---|---|---|
| RF-READ, RF-DATE, RF-FEATURE | Positive, error | PASS |
| RF-SPLIT, RF-SECTION, RF-FINDING-TEST | Positive, negative, edge case | PASS |
| RF-BLOCKING, RF-NOT-BLOCKING, RF-PASS, RF-MALFORMED | Positive, negative, edge case | PASS |
| RF-R1 to RF-R5, RF-CAUSE, RF-ORDER | Positive, negative | PASS |
| RF-R7, RF-STABLE | Positive, negative, order | PASS |
| RF-SAMPLE, RF-EXCLUDE, RF-LABELS, RF-REPORT | Positive, error | PASS |

**Coverage:** 100.00% (369 of 369 lines).

### Get-ReviewFindingReport.ps1 (one test file)

| Test Name | Scenario Type | Status |
|---|---|---|
| RE-DEFAULT-ROOT, RE-REPORT, RE-SAMPLE, RE-EMPTY | Positive | PASS |
| RE-ERRORS (six cases) | Error | PASS |
| RE-SURFACE | Contract | PASS |

**Coverage:** 100.00% (19 of 19 lines).

**Not covered:** None.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 34725 total, 34706 passed, 1 failed, 18 skipped | One environment failure, also in the baseline |
| Failing test file in the review re-run | exit 0, 26 tests, 0 failures | PASS |
| Sync check on the merged tree, Pester | 6846 passed, then 1071 passed and 1 skipped | PASS |
| Final full pytest run, merged tree | 17189 passed, 0 failed, 6 skipped | PASS |
| Review re-run, Pester selection | exit 0, 278 tests, 0 failures | PASS |
| Review re-run, pytest selection | exit 0, 81 passed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-PoshQCFormat` | 0 files rewritten | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Black, Ruff, Pyright | `poetry run black --check .`, `ruff check`, `pyright` | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 1, one failure also in the baseline | PASS with exception (section 8) |
| pytest full gate | launcher `pytest` suite with coverage | exit 0 | PASS |

---

## CI Cross-check

No pull request exists and no CI result has been read. These are local claims for the orchestrator to compare with CI at the pull request head.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 50838a8d30c0127fafebeeb24eeabc9bd337af81 | sync-check.2026-12-31T19-56.md |
| poshqc / PowerShell QC | pass | 97.09% line; the one local failure passes when `python` is on PATH | 50838a8d30c0127fafebeeb24eeabc9bd337af81 | final-pester.2026-12-31T20-20.md and review-rerun.2026-12-31T21-10.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.00% line, 95.50% branch | 50838a8d30c0127fafebeeb24eeabc9bd337af81 | final-pytest.2026-12-31T20-07.md and sync-check.2026-12-31T19-56.md |

The evidence was recorded at earlier commits of the branch. Every commit after the merge of `origin/main` changes only the feature folder.

---

## 8. Gaps and Exceptions

### Identified Gaps
- The full Pester run exited 1 on this machine because it has no command named `python`. Not blocking: the failure is in the baseline and passes with the interpreter available.
- The full Pester run was not repeated after the merge of `origin/main`. Not blocking: the test cadence prescribes a sync check with a test selection after a main merge, and that check passed. CI runs the full suite.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The branch removes and skips no test.

---

## 9. Summary of Changes

- `scripts/dev-tools/ReviewFinding.psm1` and `Get-ReviewFindingReport.ps1`: classifier, blind sample, and report.
- Both `orchestrate` skills and bundle copies: tier check directly after staging.
- Both `atomic-plan-contract` skills and bundle copies: two self-review rows, one duplicate paragraph removed.
- Three Pester files and two pytest files.
- Feature records, including the generated report.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT, with one criterion that depends on CI

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell PASS, Python PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy
- PASS Python code change and unit test policy

### Recommendation

**Ready for pull request.** CI must be green at the pull request head before AC-13 is checked off and before merge.

---

## Appendix A: Test Inventory

- `ReviewFinding.Tests.ps1`: RF cases for reading, parsing, classification, merging, and ordering
- `ReviewFinding.Report.Tests.ps1`: RF cases for the sample, labels, and report
- `Get-ReviewFindingReport.Tests.ps1`: RE cases
- `test_check_quality_tiers.py`: the two `test_recorded_agent_memory_folder_*` tests
- `test_single_pass_preflight_contracts.py`: three `test_staging_step_*` tests and four self-review row and placement tests

---

## Appendix B: Toolchain Commands Reference

```bash
# Tests (review re-run)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the files in review-rerun.2026-12-31T21-10.md>
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --no-cov <the files in review-rerun.2026-12-31T21-10.md>
# Report reproduction
pwsh -NoProfile -File scripts/dev-tools/Get-ReviewFindingReport.ps1 -Root SCRATCH/inputs/.dev -LabelPath <labels.tsv>
# Evidence locations
PYTHONPATH=. python3 scripts/dev_tools/validate_evidence_locations.py --root .
# Scope
git diff --stat 9aec8aca0c049a696bccdf256633b5d6cb268453..50838a8d30c0127fafebeeb24eeabc9bd337af81
# Read from executor evidence, not re-run: format, lint, type check, full Pester, full pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2026-12-31
**Policy Version:** Current (as of audit date)
