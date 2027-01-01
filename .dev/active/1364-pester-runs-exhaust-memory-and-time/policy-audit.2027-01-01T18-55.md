# Policy Compliance Audit: Pester runs exhaust memory and time (Issue #1364)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1` of `main` and reviewed head `cb052939b57351049cd961c35e93771de5a5dac8` (PR #1366); 80 files changed, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 19 files (5 production, 5 bundle copies, 9 test) | 37012 tests (full run before the merge); 9841 tests (sync check at the head) | 36989 pass, 0 fail, 23 not run; 9834 pass, 0 fail, 7 skipped | 97.16% lines | 97.17% lines (full run before the merge) | 99.08% and 100% lines |
| Python | 1 test file, 0 production | 17686 tests | 17679 pass, 0 fail, 7 skipped | 98.02% lines, 95.56% branches (CI) | 98.02% lines, 95.56% branches (CI) | N/A - no production file changed |

TypeScript, C#, and Bash have no changed files on the branch. The other changed files are Markdown skills and their copies, a README, a changelog, one process-reduction patch, and feature records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/baseline/pester.2027-01-01T16-20.md`
- PowerShell post-change coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/pester.2027-01-01T18-14.md`
- Python baseline coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-55.md`
- Python post-change coverage artifact: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-55.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch makes coverage of a scoped local Pester run optional, prepares coverage once per run, runs the test files in batches with one process each, and adds duration, progress, and memory limits. No policy requirement is FAIL or PARTIAL.

This is the second review. The first review at `ec9c8fd11` passed. Since then the branch merged `origin/main` (#1337) and changed two behaviors: a running batch that started less than 30 seconds ago counts as 1 GB in the memory check, and the stop message names the parameter of the limit. Both fix a Minor finding of the first review.

The reviewer read the whole new change, checked the merge, ran the changed scheduler in an independent simulation, and read the coverage and test results of the sync check from the raw reports. Results marked "first review" are carried over. They still hold because the files they concern are identical at both heads.

CI run 53179459383 on the head of the first review completed with every required check successful. CI on the reviewed head had not completed at the last update of this audit, and no result is claimed for a pending check.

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

None. The caller required a verdict over the full branch diff and named points to concentrate on. The instruction not to run a scoped `pester` suite without `-Coverage` protects the current report and does not reduce the scope.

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
| **No Coverage Regression** | PASS | First review: 54679 measured lines in 526 unchanged files, the same set, 0 lost, 2 gained. Head: no changed module has a lower percentage, and every executable line changed after the first review is covered. |
| **Changed Files Meet Thresholds** | PASS | 88.52% to 97.75%, against 85%. |
| **New Code Coverage** | PASS | `PoshQC.ParallelCoverage.psm1` 99.08% (108 of 109), `PoshQC.ParallelSchedule.psm1` 100% (66 of 66), read by the reviewer from the report of the sync check, and again from the reviewer run at the head (`evidence/qa-gates/review-pester-selection.2027-01-01T18-55.md`). |
| **Positive Flows** | PASS | CS01, CS04, CS06, PL01, SS01, CR01 to CR03. |
| **Negative Flows** | PASS | CP03 to CP06, CR05, CR06, CS05, CS08, CS09, PL03, PL09. |
| **Edge Cases** | PASS | Batch-count boundaries, 200 and 201 files, each limit at its boundary, non-ASCII paths, both separators. SR04 now has exactly 2 GB left, one byte less, and a batch at exactly 30 seconds. |
| **Error Handling** | PASS | CT02, CT03, SS04, SK03, SK05. |
| **Concurrency** | PASS | SS01 to SS05, SR01 to SR08, PL02, PL12. |
| **State Transitions** | PASS | Waiting, running, finished, and stopped batches in the SS and SL cases. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.16% lines -> Post-change: 97.17% lines. Change: +0.01% lines. New/changed-code coverage: 99.08% and 100%. Disposition: PASS. Evidence: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/coverage-comparison.2027-01-01T18-14.md`.
- Python: Baseline: 98.02% lines -> Post-change: 98.02% lines. Change: 0.00% lines. New/changed-code coverage: no production line changed; the one changed file is a test. Branches: 95.56% before and after. Disposition: PASS. Evidence: `.dev/active/1364-pester-runs-exhaust-memory-and-time/evidence/qa-gates/review-python-selection.2027-01-01T18-55.md`.

Pester measures line and command coverage only, so no branch figure applies. The bundle copies are byte-identical to the measured files. The PowerShell totals come from the full runs before the merge; CI measured 97.25% (53842 of 55365 lines) at `ec9c8fd11`. The Python totals are CI totals of commits `49e2fdcf9` and `ec9c8fd11`; the merge and the later commits change no Python production file. CI measures both totals again at the head.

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
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T18-45.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | `research/2027-01-01-runner-contracts-research.md` covers #1048, #1158, and #1307. |
| **Document the plan** | PASS | `plan.2027-01-01T10-05.md` and `post-review-tasks.2027-01-01T18-31.md`, no unchecked task. |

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
| **At or below the 800-line hard limit** | PASS | Reviewer count: largest production file 633 logical lines, largest test file 358. No file reaches the 700-line advisory tier. |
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
| **1. Formatting** | PASS | `static-powershell.2027-01-01T18-45.md` and `static-python.2027-01-01T17-43.md`: no file rewritten. Reviewer formatter comparison over the 19 changed PowerShell files: no difference. |
| **2. Linting** | PASS | Same artifacts. Reviewer run over the 19 changed PowerShell files with the repository settings at the head: 0 findings. |
| **3. Type checking** | PASS | Pyright 0 errors; PowerShell has no type checker. |
| **4. Testing** | PASS | Full local runs before the merge, and the sync check at the head: 0 failures. |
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
| **Process-reduction ledger** | PASS | Commit `2e2e8ba03` carries `reduction: 0014` and updates patch 0014 with the skill texts. The commits after the first review reduce nothing. First review: `PRC-LEDGER-CHAIN-HOLDS` passed in the final run. |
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
| **Windows PowerShell 5.1 loading** | PASS | First review: `PSUseCompatibleSyntax` for 5.1 and 7.0, 0 findings. The later change adds only a hashtable, a filter, and arithmetic. Not executed on a 5.1 host. |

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
| `PoshQC.ParallelSchedule.psm1` (new) | 100% (66 of 66) | none | PASS |
| `PoshQC.Parallel.psm1` | 97.75% (217 of 222) | 326, 327, 329, 330 (process start, unchanged); 521 (default stop seam) | PASS |
| `PoshQC.Testing.psm1` | 94.42% (220 of 233) | 13 lines, none changed | PASS |
| `PoshQC.psm1` | 88.52% (54 of 61) | 20 to 25, 139; none changed | PASS |

Read by the reviewer from `artifacts/pester/powershell-coverage.xml`, first as the sync check wrote it and then after the reviewer run; the figures are equal. Line 521 is one call of a tested function; the first review ran that function against real processes.

### Requirement Test Inventory

The plan holds 33 rows. The first review found every named case in the JUnit report of the final full run and read the assertions. The reviewer confirmed that the seven suites are present without a failure in the report of the sync check, and read the changed cases SL05, PL05, SR04, and SR06 to SR08. R-020 and R-022 still hold.

| Row | Verification | Result |
|---|---|---|
| R-013 | The reason holds: the first review compared both full reports. | PASS |
| R-014 | First review: 36880 plus 132 added cases is 37012. Five cases were added later, which gives 137. Two names differ and both tests are present: PR06 was retitled, and one title of `new-claude-worktree-session.Tests.ps1` depends on a leaked variable. | PASS |
| R-027 | The raw sampler summaries agree with the two measurement artifacts. | PASS |
| R-028 | The settings file is unchanged; the CI result at the head is pending. | PASS |

### Reviewer checks of the change after the first review

| Point | Result |
|---|---|
| No deadlock | The start loop leaves without a start only when a batch is running. With none running it always starts one, with a warning when memory is low. |
| No endless wait | The count of a new batch ends after 30 seconds or when the batch finishes. Both limits are evaluated in each poll before the start loop. |
| Simulation | 400 seeded runs with 1 to 20 batches, 1 to 8 workers, 0.5 to 9.5 GB, gradual memory growth, unknown memory, and batches that never end: 0 violations of order, worker limit, or memory rule; 0 batches left running; 64 stops at a limit; no run passed 1,200 simulated seconds. |
| Time value | The start loop uses the time read at the start of the poll. A batch started in the same poll then has an age of zero or less and is counted, as intended. |
| Effect on a normal run | Four starts need 5 GB. The measured runs kept about 13 GB available, so no start is delayed and the 530.3 s and 4,228 MB figures remain representative. |
| Effect with little memory | When the available memory itself is at least 2 GB, a further start waits at most 30 seconds after the latest start. |
| Stop message | It names `-DurationLimitMinutes` or `-ProgressLimitMinutes`, which are the parameters of the public function. SL05 compares the complete text. |
| Fail-before | `fail-before-post-review.2027-01-01T18-45.md`: 6 failures, each for the expected reason. The expected times agree with the reviewed code. |

### Merge of `origin/main`

| Point | Result |
|---|---|
| Conflict resolution | The merge commit equals the automatic merge (`git show --remerge-diff` is empty). |
| Overlap | No file is changed by both sides. |
| Interaction | #1337 changes the preimplementation gate, a pack manifest, and the skills `execution-environment` and `orchestrate`, and adds the task-trial scripts. None of these is a part of the runner. |
| Test files from main | Nine new Pester files; each has one suite in the merged report, with the counts that the sync check states. |

### Carried over from the first review

The coverage union, the distinct command keys, the process stop, the bounded waits, the exit codes, the deletion of old reports, the contract steps, and PR01, PR02, and PR06 were checked at the first review. `PoshQC.ParallelCoverage.psm1`, `PoshQC.Testing.psm1`, `PoshQC.psm1`, and the three skills have not changed since. In `PoshQC.Parallel.psm1` only comment help changed.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 36880 tests, 36856 passed, 1 failed (no `python` command on the host), 569.8 s | PASS |
| Final full Pester run | 37012 tests, 36989 passed, 0 failed, 530.3 s | PASS |
| Final full pytest run | 17679 passed, 0 failed, 7 skipped, 46.5 s | PASS |
| Sync check at the head, Pester, 190 files | 9841 tests, 9834 passed, 0 failed, 7 skipped, 162.1 s, peak 2,800 MB | PASS |
| Reviewer Pester selection with coverage, 37 files | 617 tests, 0 failed, 7 skipped, 22.3 s | PASS |
| Sync check at the head, Python and Jest | 140 passed; 2 passed | PASS |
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

Each row is a local claim to be compared with CI run 53182870088 at the head below. At the last update of this audit, `Python 3.13 static` had passed and the other rows were pending. All five checks passed in run 53179459383 at `ec9c8fd11`, including `Enforce Python coverage thresholds`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | cb052939b57351049cd961c35e93771de5a5dac8 | static-powershell.2027-01-01T18-45.md |
| poshqc / PowerShell QC | pass | 97.17% line repository (full run before the merge); new modules 99.08% and 100%; 0 failed | cb052939b57351049cd961c35e93771de5a5dac8 | pester.2027-01-01T18-14.md and sync-check.2027-01-01T18-45.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed on a Linux host | cb052939b57351049cd961c35e93771de5a5dac8 | pester.2027-01-01T18-14.md and sync-check.2027-01-01T18-45.md |
| quality-checks7 / Python 3.13 static | pass | 0 findings | cb052939b57351049cd961c35e93771de5a5dac8 | static-python.2027-01-01T17-43.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch; 0 failed | cb052939b57351049cd961c35e93771de5a5dac8 | pytest.2027-01-01T18-14.md and sync-check.2027-01-01T18-45.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- CI has not completed on the reviewed head. Not blocking for this review; the S9 CI green gate remains required before merge.
- No full local run exists after the merge. The sync check covers the changed modules, every test file from the merge, and the readers of the changed skills; CI runs the full suite.
- The local Python coverage report was older than the merge commit, and the PowerShell report was written 75 seconds before commit `2b15d7f89`. The reviewer ran both selections with coverage again. All figures are equal to the earlier ones.
- One Minor finding of the first review remains open. It is not blocking.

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
- Feature records: issue, spec, plan, post-review tasks, research, evidence, and the first review.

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

- New: `PoshQC.ParallelSchedule` (43 cases), `scoped-coverage-wording` (22), `PoshQC.ParallelLimits` (20), `PoshQC.ParallelCoverage` (19), `PoshQC.ParallelCoverageReport` (16), `PoshQC.ParallelCoverageSwitch` (12), `PoshQC.TestingDisableCoverage` (5)
- Changed: `PoshQC.ParallelRunner`, `PoshQC.ParallelScoped`, `test_poshqc_bundled_parity.py`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1..cb052939b57351049cd961c35e93771de5a5dac8
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator drift
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Python selection with coverage
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py tests/scripts/dev_tools/test_quality_tiers_contract.py --cov-report=term-missing --cov
# CI state
gh pr checks 1366
# Merge check
git -C <worktree> show --remerge-diff --stat --format= 606c198af
# Reviewer checks: analyzer and formatter on the changed files, byte comparison of copies, logical line counts,
# coverage and JUnit figures from the raw reports, and the scheduler simulation
# Read from executor evidence, not re-run: format, leak scan, full Pester, full pytest, Black, Ruff, Pyright
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
