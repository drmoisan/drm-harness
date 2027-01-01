# Policy Compliance Audit: Pester runs exhaust memory and time (Issue #1364)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `49e2fdcf90266083dd0d7efd4d952909058ae284` of `main` and reviewed head `ec9c8fd112222402dcc124f46c38c8254a0d1c93` (PR #1366); 71 files changed, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 19 files (5 production, 5 bundle copies, 9 test) | 37012 tests | 36989 pass, 0 fail, 23 not run | 97.16% lines | 97.17% lines | 99.08% and 100% lines |
| Python | 1 test file, 0 production | 17686 tests | 17679 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches (CI) | 98.02% lines, 95.56% branches (CI) | N/A - no production file changed |

TypeScript, C#, and Bash have no changed files on the branch. The other changed files are Markdown skills and their copies, a README, a changelog, one process-reduction patch, and feature records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/baseline/pester.2027-01-01T16-20.md`
- PowerShell post-change coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/pester.2027-01-01T18-14.md`
- Python baseline coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-25.md`
- Python post-change coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-25.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch makes coverage of a scoped local Pester run optional, prepares coverage once per run, runs the test files in batches with one process each, and adds duration, progress, and memory limits. No policy requirement is FAIL or PARTIAL.

The reviewer recomputed the main results instead of relying on the evidence text: the merged coverage report equals the union of the 20 raw hits files, no covered line of an unchanged file is lost against the baseline report, and no test is missing. The reviewer also exercised the process stop with real processes.

CI on the reviewed head had not completed at the last update of this audit. No result is claimed for a pending check.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (no project is added)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` (one test file)
- N/A TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller required the full workflow and named points of special attention. The instruction not to run a scoped `pester` suite protects the current coverage report and does not reduce the audit scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. An added-line scan for home-directory paths returned no match.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each new case builds its own state and seams; module-scope variables are removed in `finally`. |
| **Isolation** | PASS | Schedule, memory, stop, preparation, tracing, report, and runner have separate `Describe` blocks. |
| **Fast Execution** | PASS | The new suites are in-memory; simulated time replaces waiting. |
| **Determinism** | PASS | Time, memory, process, log length, and sleep are seams. SM04 reads the real collector value and asserts only a non-negative result. |
| **Readability & Maintainability** | PASS | Case identifiers equal those of the plan inventory. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester.2027-01-01T16-20.md`, 97.16% (53578 of 55145 lines). |
| **No Coverage Regression** | PASS | Reviewer comparison of the two reports: 54679 measured lines in 526 unchanged files, the same set, 0 lost, 2 gained. |
| **Changed Files Meet Thresholds** | PASS | 88.52% to 97.75%, against 85%. |
| **New Code Coverage** | PASS | `PoshQC.ParallelCoverage.psm1` 99.08% (108 of 109), `PoshQC.ParallelSchedule.psm1` 100% (61 of 61). |
| **Positive Flows** | PASS | CS01, CS04, CS06, PL01, SS01, CR01 to CR03. |
| **Negative Flows** | PASS | CP03 to CP06, CR05, CR06, CS05, CS08, CS09, PL03, PL09. |
| **Edge Cases** | PASS | Batch-count boundaries, 200 and 201 files, exactly 2 GB, each limit at its boundary, non-ASCII paths, both separators. |
| **Error Handling** | PASS | CT02, CT03, SS04, SK03, SK05. |
| **Concurrency** | PASS | SS01 to SS05, SR01 to SR05, PL02, PL12. |
| **State Transitions** | PASS | Waiting, running, finished, and stopped batches in the SS and SL cases. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.16% lines -> Post-change: 97.17% lines. Change: +0.01% lines. New/changed-code coverage: 99.08% and 100%. Disposition: PASS. Evidence: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/coverage-comparison.2027-01-01T18-14.md`.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: 0.00% lines. New/changed-code coverage: no production line changed; the one changed file is a test. Branches: 95.56% before and after. Disposition: PASS. Evidence: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-25.md`.

Pester measures line and command coverage only, so no branch figure applies. The bundle copies are byte-identical to the measured files. The Python totals are CI totals of the merge base (run 53131826180) and of the reviewed head (run 53179459383): 35901 of 36625 lines and 13313 of 13932 branches in both.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Exact-text assertions; `-Because` where the reason is not evident. |
| **Arrange-Act-Assert Pattern** | PASS | Followed in the new suites. |
| **Document Intent** | PASS | Each suite header states scope and seams. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process is started and no temporary file is used. CT03 uses an in-process runspace. |
| **Use Mocks/Stubs** | PASS | A dynamic module stands for Pester; fakes stand for processes. |
| **Environment Stability** | PASS | Paths are synthetic; path-style cases take their input as data. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T18-16.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | `research/2027-01-01-runner-contracts-research.md` covers #1048, #1158, and #1307. |
| **Document the plan** | PASS | `plan.2027-01-01T10-05.md`, no unchecked task. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | A batch reuses the existing shard slice; one polling loop holds all limits. |
| **Reusability** | PASS | The preparation reuses `Invoke-PoshQCTest` and Pester's own functions. |
| **Extensibility** | PASS | New parameters have defaults; existing calls keep working. |
| **Separation of concerns** | PASS | Schedule and coverage are separate modules; the report function is pure. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Two new modules with one responsibility each. |
| **At or below the 800-line hard limit** | PASS | Reviewer count: largest production file 632 logical lines, largest test file 336. No file reaches the 700-line advisory tier. |
| **Public vs internal** | PASS | The new functions are not exported by the manifest. |
| **No circular dependencies** | PASS | Neither new module imports another module. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs and the module prefix. |
| **Docs/docstrings** | PASS | Comment help on each function and parameter. |
| **Comment why, not what** | PASS | For example, the reasons for the bounded waits and for `finally`. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `static-powershell.2027-01-01T17-43.md` and `static-python.2027-01-01T17-43.md`: no file rewritten. |
| **2. Linting** | PASS | Same artifacts. Reviewer run over the 19 changed PowerShell files with the repository settings: 0 findings. |
| **3. Type checking** | PASS | Pyright 0 errors; PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester and full pytest, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass without a restart. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit subjects and the pull request body. |
| **Design choices explained** | PASS | `spec.md`, Proposed Fix and Rejected options. |
| **Update supporting documents** | PASS | PoshQC `README.md`, three skills, extension changelog. |
| **Provide next steps** | PASS | `spec.md`, Rollout & Follow-up. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer `cmp`: all changed PoshQC files and the three skills equal their bundle copies. `convert-poshqc-coverage.ps1` has no bundle copy, as before the branch. Generator `-Check`: no drift. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | Commit `2e2e8ba03` carries `reduction: 0014` and updates patch 0014 with the skill texts. No new reduction exists: the contract already stated that task checks and phase gates measure no coverage. `PRC-LEDGER-CHAIN-HOLDS` passed in the final run. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | `settings/pester.runsettings.psd1`, `config/`, and the push-down manifest are unchanged. The measured population keeps every unchanged line and adds the new modules. |
| **Tier classification** | PASS | The branch adds no project. |
| **Requirement Test Inventory** | PASS | Section 5. |
| **Permission settings** | PASS | `.claude/settings.json` has no difference from the merge base. |
| **CI, MCP, and VS Code paths** | PASS | `.github/` and `.vscode/` are unchanged; `Invoke-PoshQCTest` keeps coverage on by default (TD01). |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | `static-python.2027-01-01T17-43.md`. Two strings are added to one tuple in a test. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings. One suppression with a reason, on a function that changes nothing outside memory. |
| **Advanced functions** | PASS | `CmdletBinding` on each new function. |
| **Parameter validation** | PASS | Limits and counts reject non-positive values. |
| **Avoid global state** | PASS | None added. |
| **Design seams** | PASS | Process, file, time, memory, and Pester access are seams. |
| **Error handling** | PASS | Failures return exit code 1 with a message that names the cause. |
| **Windows PowerShell 5.1 loading** | PASS | Reviewer run of `PSUseCompatibleSyntax` for 5.1 and 7.0 on the five production modules: 0 findings. Not executed on a 5.1 host. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **pytest, mirrored layout** | PASS | The parity list names both new modules. |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | Pester 6.2.0. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Exit codes, written files, log lines, and order are asserted. |
| **Organization** | PASS | `tests/scripts/powershell/PoshQC/` and `tests/scripts/claude-runtime/`. |
| **File Naming** | PASS | All end in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### Changed production files

| File | Line coverage | Lines not covered | Status |
|---|---|---|---|
| `PoshQC.ParallelCoverage.psm1` (new) | 99.08% (108 of 109) | 45, default logger | PASS |
| `PoshQC.ParallelSchedule.psm1` (new) | 100% (61 of 61) | none | PASS |
| `PoshQC.Parallel.psm1` | 97.75% (217 of 222) | 326, 327, 329, 330 (process start, unchanged); 520 (default stop seam) | PASS |
| `PoshQC.Testing.psm1` | 94.42% (220 of 233) | 13 lines, none changed | PASS |
| `PoshQC.psm1` | 88.52% (54 of 61) | 20 to 25, 139; none changed | PASS |

Read by the reviewer from `artifacts/pester/powershell-coverage.xml`. Line 520 is one call of a tested function; the reviewer ran that function against real processes.

### Requirement Test Inventory

The plan holds 33 rows. The reviewer found all 77 named cases in the final JUnit report, where no case failed, found the two cases named by title, and read the assertions of the seven new suites.

| Row | Verification | Result |
|---|---|---|
| R-013 | The reason holds: both full reports were compared again by the reviewer. | PASS |
| R-014 | 36880 plus 132 added cases is 37012. Two names differ and both tests are present: PR06 was retitled, and one title of `new-claude-worktree-session.Tests.ps1` depends on a leaked variable. | PASS |
| R-027 | The raw sampler summaries agree with the two measurement artifacts. | PASS |
| R-028 | The settings file is unchanged; the CI result is pending. | PASS |

### Reviewer checks of the special points

| Point | Result |
|---|---|
| Coverage union | The report was rebuilt from `coverage-points.tsv` and the 20 hits files: 55365 lines with identical covered and missed command counts. |
| Several commands at one position | The 99763 points have 99763 distinct keys of path, line, and column, so no hit can be assigned to a second command. |
| Instruction counts | No line of an unchanged file has a lower covered count than in the baseline; 12 have a higher one, as the spec states. |
| Process stop | A `pwsh` worker with a shell and two child processes was ended in 140 ms; none remained. |
| Endless waits | Each wait for a process has a 10-second limit; the loop ends at the duration limit in every state, including low memory. |
| Exit codes | A limit stop, a failed preparation, and an empty selection return 1. No path returns 75 or 2. |
| Coverage read as a pass | A scoped run deletes both files before preparation and before the first worker, so a failed or stopped run leaves none. A failed full run keeps an older report, as before; the unchanged freshness check of the review hook blocks it when it is older than the newest commit of the language. |
| Contract steps | `-Coverage` is named only in the three skills for the three steps; SW04 guards this in four roots. |
| PR01, PR02, PR06 | PR01 still asserts the exact end of the command. PR02 changed only its reason text. PR06 asserts the same message, exit code, and absence of output. Strength is equal. |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 36880 tests, 36856 passed, 1 failed (no `python` command on the host), 569.8 s | PASS |
| Final full Pester run | 37012 tests, 36989 passed, 0 failed, 530.3 s | PASS |
| Final full pytest run | 17679 passed, 0 failed, 7 skipped, 46.5 s | PASS |
| Reviewer pytest selection | 46 passed, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | PoshQC format | 0 files changed | PASS |
| PSScriptAnalyzer | repository settings, repository-wide and 19 changed files | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Python format, lint, types | `black --check`, `ruff check`, `pyright` | 0 findings | PASS |
| pytest full gate | launcher `pytest` suite | exit 0 | PASS |
| Generator drift | `Invoke-HarnessGeneration.ps1 -Check` (also run by the reviewer) | no drift | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

Each row is a local claim to be compared with CI run 53179459383 at the head below. At the last update of this audit, both static checks and the Python 3.13 job had passed, including `Enforce Python coverage thresholds`. The Pester shards and the Linux hook suites were pending.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | ec9c8fd112222402dcc124f46c38c8254a0d1c93 | static-powershell.2027-01-01T17-43.md |
| poshqc / PowerShell QC | pass | 97.17% line repository; new modules 99.08% and 100%; 36989 passed, 0 failed | ec9c8fd112222402dcc124f46c38c8254a0d1c93 | pester.2027-01-01T18-14.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed on a Linux host | ec9c8fd112222402dcc124f46c38c8254a0d1c93 | pester.2027-01-01T18-14.md |
| quality-checks7 / Python 3.13 static | pass | 0 findings | ec9c8fd112222402dcc124f46c38c8254a0d1c93 | static-python.2027-01-01T17-43.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch; 17679 passed, 0 failed | ec9c8fd112222402dcc124f46c38c8254a0d1c93 | pytest.2027-01-01T18-14.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI has not completed on the reviewed head. Not blocking for this review; the S9 CI green gate remains required before merge.
- The local pytest runs of the executor wrote no coverage report. The reviewer ran the plan's Python selection with coverage and read the repository totals from CI.
- The CI run of the merge base on `main` failed in `harness-self-test / powershell-reference`. That job is skipped in the pull request run, so this review makes no statement about it.
- Three Minor findings are recorded in the code review. None is blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- `PoshQC.ParallelSchedule.psm1` and `PoshQC.ParallelCoverage.psm1`: new, with bundle copies.
- `PoshQC.Parallel.psm1`, `PoshQC.Testing.psm1`, `PoshQC.psm1`, and `README.md`, with bundle copies.
- Skills `test-execution-policy`, `powershell-qa-gate`, and `feature-review-workflow`: four copies each.
- Process-reduction patch 0014 and the extension changelog.
- Seven new Pester suites, two changed ones, and one changed pytest file.
- Feature records: issue, spec, plan, research, and evidence.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell and Python policies

### Recommendation

**No remediation.** CI must be green at the pull request head before merge.

---

## Appendix A: Test Inventory

- New: `PoshQC.ParallelSchedule` (38 cases), `scoped-coverage-wording` (22), `PoshQC.ParallelLimits` (20), `PoshQC.ParallelCoverage` (19), `PoshQC.ParallelCoverageReport` (16), `PoshQC.ParallelCoverageSwitch` (12), `PoshQC.TestingDisableCoverage` (5)
- Changed: `PoshQC.ParallelRunner`, `PoshQC.ParallelScoped`, `test_poshqc_bundled_parity.py`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 49e2fdcf90266083dd0d7efd4d952909058ae284..ec9c8fd112222402dcc124f46c38c8254a0d1c93
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator drift
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Python selection with coverage
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py tests/scripts/dev_tools/test_quality_tiers_contract.py --cov-report=term-missing --cov
# CI state
gh pr checks 1366
# Reviewer checks: analyzer and PSUseCompatibleSyntax, byte comparison of copies, logical line counts, coverage
# rebuild from raw hits, report and JUnit comparison with the baseline, and process-stop probes
# Read from executor evidence, not re-run: format, leak scan, full Pester, full pytest, Black, Ruff, Pyright
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
