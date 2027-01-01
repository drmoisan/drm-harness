# Policy Compliance Audit: Parallel admission script loses its JSON reader (Issue #1354)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `aec03726953ad71d9e765cb18b09387110dced05` of `main` and reviewed head `9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa`; the diff holds 26 files, of which three are outside `.dev/`, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 files (1 production, 1 bundle copy, 1 new test) | 35899 tests | 35876 pass, 0 fail, 23 not run | 97.15% lines | 97.15% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are Markdown feature records and evidence.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/baseline/pester-baseline.2027-01-01T03-58.md`
- PowerShell post-change coverage artifact: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.2027-01-01T04-22.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch moves the `ParallelAdmissionJson.psm1` import in `Invoke-ParallelAdmission.ps1` after the `ParallelSchedulingInput.psm1` import, applies the same change to the bundle copy, and adds a regression test with two cases. The audit covers the full branch diff against `main`. No blocking policy finding was identified.

The final full Pester run (scope `full`, 04:12 to 04:22 UTC) ran after the last code commit, `94d2984c5`, and reports 0 failures. The reviewer read the coverage XML and the JUnit file of that run and did not re-run the suite, because both are current.

The branch is not pushed, so no CI result exists. `origin/main` has advanced to `dfceb57c3` since the merge base; none of the three code files of this branch is changed there.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow and did not narrow the scope.

## Evidence Location Compliance

PASS. `git diff --name-only` for the branch lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case creates and disposes its own runspace. |
| **Isolation** | PASS | One case asserts `guard-run`; one asserts command resolution. |
| **Fast Execution** | PASS | In-process runspace; the failing run recorded durations under one second per case. |
| **Determinism** | PASS | In-memory checkpoint and fixed clock; native command names are excluded, so `PATH` has no effect. |
| **Readability & Maintainability** | PASS | Descriptive case names and a file description that states the purpose. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester-baseline.2027-01-01T03-58.md`. |
| **No Coverage Regression** | PASS | Repository 97.15% to 97.15% lines; script 96.79% (271 of 280) to 96.79%. |
| **Changed Files Meet Thresholds** | PASS | `Invoke-ParallelAdmission.ps1` 96.79% against 85%. |
| **New Code Coverage** | PASS | No new production file. The moved import, line 64, is covered. |
| **Positive Flows** | PASS | `guard-run` on an open run. |
| **Negative Flows** | PASS | Existing rejection cases in the unchanged suites. |
| **Edge Cases** | PASS | The resolution case fails on an empty command list. |
| **Error Handling** | PASS | Existing unreadable-checkpoint case, unchanged. |
| **Concurrency** | N/A | No concurrent behavior. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines -> Post-change: 97.15% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.2027-01-01T04-22.md`.

Pester measures line and command coverage only, so no branch figure applies. The bundle copy is byte-identical to the measured repository file.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The first case passes the script's standard error as the reason; the second lists the unresolved names. |
| **Arrange-Act-Assert Pattern** | PASS | Both cases are marked. |
| **Document Intent** | PASS | `.DESCRIPTION` states why dot-sourcing in a Pester session did not detect the defect. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No child process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | The file-read and clock seams are redefined inside the runspace. |
| **Environment Stability** | PASS | The runspace is disposed in `finally`; paths resolve from `$PSScriptRoot`. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T04-25.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` with seven acceptance criteria. |
| **Read existing change plans** | PASS | The plan states the disposition of the existing tests. |
| **Document the plan** | PASS | `plan.2026-12-31T22-36.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One import statement moved. |
| **Reusability** | PASS | The comment follows the form of the existing import-order comment. |
| **Extensibility** | PASS | No interface changed. |
| **Separation of concerns** | PASS | No logic changed. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Unchanged. |
| **At or below the 800-line hard limit** | PASS | Logical lines: script 776, bundle copy 776, new test 67. The script is above the 700-line advisory tier (Warning in the code review). |
| **Public vs internal** | PASS | No export changed. |
| **No circular dependencies** | PASS | The import graph is unchanged. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Invoke-InFreshRunspace`, approved verb. |
| **Docs/docstrings** | PASS | Comment-based help in the new test file. |
| **Comment why, not what** | PASS | The two-line comment states the cause of the order and names the issue. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-static.2027-01-01T04-12.md`: 0 files changed. |
| **2. Linting** | PASS | Same artifact: 0 PSScriptAnalyzer findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester run, 0 failures. |
| **Full toolchain loop** | PASS | Static and test gates passed in one pass; no later code change. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per step with the issue number. |
| **Design choices explained** | PASS | Design section of the plan. |
| **Update supporting documents** | PASS | No documented command or rule changed. |
| **Provide next steps** | PASS | The receipt-stage data fault of another branch is recorded in `manual-runs.2027-01-01T04-25.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer hash comparison: both copies are `c12fa45c...b8f30e6`. No Codex or generated counterpart exists. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| **Requirement Test Inventory** | N/A | The plan carries no such section. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | N/A | No production function changed. |
| **Parameter validation** | N/A | Unchanged. |
| **Avoid global state** | PASS | The fix relies on imports into the session state of the script start; the test confines them to a disposed runspace. |
| **Error handling** | PASS | `-ErrorAction Stop` is kept on the moved import. |
| **Approved verbs** | PASS | `Invoke`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | `Describe`, `It`, `BeforeAll`. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | The first case asserts exit code and result; the second reads the syntax tree to list the commands the script names. |
| **Organization** | PASS | `tests/scripts/claude-lib/parallel-admission/` follows the existing mirror of `.claude/lib/parallel-admission/`. |
| **File Naming** | PASS | Ends in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### Invoke-ParallelAdmission.ps1

| Test Name | Scenario Type | Status |
|---|---|---|
| guard-run reads the checkpoint of an open run | Positive, regression | PASS |
| resolves every Verb-Noun command the script names | Regression, contract | PASS |
| Existing dot-sourcing suites of the folder | Positive, negative, error | PASS |

**Coverage:** 96.79% (271 of 280 lines). The nine missed lines are the baseline's, shifted by two.

**Not covered:** No changed line. Execution inside the new runspace is not counted by Pester coverage; the dot-sourcing suites supply the measured coverage.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 35897 tests, 35874 passed, 0 failed, 589 s | PASS |
| Final full Pester run | 35899 tests, 35876 passed, 0 failed, 583 s | PASS |
| New test file in the final run (JUnit) | 2 tests, 0 failures | PASS |
| Fail-before run on the unfixed script | 0 passed, 2 failed, expected | PASS |
| Bundle contract pytest file | 14 passed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `mcp__drm-harness__run_poshqc_format` | 0 files changed | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contract | launcher `pytest` on `test_push_down_claude_resource_contracts.py` | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

The branch is not on any remote, so every row is a local claim to be compared with CI at the pull request head. The Python total (`Enforce Python coverage thresholds`) has no local claim, because no Python file changed. The head below is the reviewed head; the last code change is `94d2984c5`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | 9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa | final-static.2027-01-01T04-12.md |
| poshqc / PowerShell QC | pass | 97.15% line repository; 35876 passed, 0 failed | 9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa | final-pester.2027-01-01T04-22.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract file only: 14 passed | 9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa | phase-gate.P1.2027-01-01T04-10.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- `Invoke-ParallelAdmission.Integration.Tests.ps1` was not run locally, as the integration lane rule prescribes. Recorded in `evidence/other/local-lane-deviation.2027-01-01T04-04.md`. Not blocking.
- The CI baseline was not available (`BASELINE_NO_GREEN_RUN`), so the baseline is a local run. Not blocking.
- No CI result exists for the branch. Not blocking for this review; the CI gate remains required before merge.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The branch removes and skips no test.

---

## 9. Summary of Changes

- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: JSON module import moved after the scheduling input import, with a two-line comment.
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: the same change.
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1`: new, two cases.
- Feature records: `issue.md`, plan, evidence, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**Ready for pull request.** CI must be green at the pull request head before merge.

---

## Appendix A: Test Inventory

- `Invoke-ParallelAdmission.FreshStart.Tests.ps1`: `guard-run reads the checkpoint of an open run`; `resolves every Verb-Noun command the script names`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat aec03726953ad71d9e765cb18b09387110dced05..9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: both import orders in a new pwsh process; logical line counts and hashes;
# pwsh -File starts of Invoke-ParallelAdmission.ps1 (scheduling-mode, estimate-durations, guard-run)
# Read from executor evidence, not re-run: format, lint, full Pester, bundle contract pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
