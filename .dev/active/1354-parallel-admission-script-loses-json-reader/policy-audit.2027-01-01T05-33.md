# Policy Compliance Audit: Parallel admission script loses its JSON reader (Issue #1354)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `aec03726953ad71d9e765cb18b09387110dced05` of `main` and reviewed head `f0f705813b86d3bd6c26858ecb82acd7bc0d4293`; four files in the diff are outside `.dev/`, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 4 files (1 production, 1 bundle copy, 2 test) | 35899 tests | 35876 pass, 0 fail, 23 not run | 97.15% lines | 97.15% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are Markdown feature records and evidence.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/baseline/pester-baseline.2027-01-01T03-58.md`
- PowerShell post-change coverage artifact: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.2027-01-01T05-29.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

This is the re-audit of remediation cycle 1. The scope is the full branch diff against `main`. The branch moves the `ParallelAdmissionJson.psm1` import in `Invoke-ParallelAdmission.ps1` after the `ParallelSchedulingInput.psm1` import, applies the same change to the bundle copy, adds a regression test with two cases, and, in this cycle, makes `Get-ReviewFindingReport.Tests.ps1` independent of outer-scope variables. No blocking policy finding was identified.

The cycle addresses finding CI-1: two cases of that test file failed in PowerShell QC shard 3 at head `061797789`. The correction is verified locally by a fail-before and a pass-after run in which the file that sets `$script:Path` and the corrected file share one shard. CI on the reviewed head had not completed when this audit was written, so no CI result is claimed for it.

The final full Pester run reports 0 failures. The reviewer read its coverage XML and JUnit file and did not re-run the suite. The SHA-256 of the corrected test file at the head equals the hash recorded by the cycle gates.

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

None. The caller required the full branch diff.

## Evidence Location Compliance

PASS. `git diff --name-only` for the branch lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/`. An added-line scan of the branch diff for home-directory paths and the local host name returned no match.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | The corrected cases pass in the same process as `hook-command-invocation.Issue824.Tests.ps1`, which sets `$script:Path`. Each fresh-start case disposes its own runspace. |
| **Isolation** | PASS | One behavior per case. |
| **Fast Execution** | PASS | In-process runspace and in-memory mocks. |
| **Determinism** | PASS | The mock filters test the bound parameters of each call; the fresh-start cases use an in-memory checkpoint and a fixed clock. |
| **Readability & Maintainability** | PASS | Descriptive case names and a file description that states the purpose. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester-baseline.2027-01-01T03-58.md`. |
| **No Coverage Regression** | PASS | Repository 97.15% (53400/54965) before and after; script 96.79% (271 of 280). |
| **Changed Files Meet Thresholds** | PASS | `Invoke-ParallelAdmission.ps1` 96.79% against 85%. |
| **New Code Coverage** | PASS | No new production file. The moved import, line 64, is covered. |
| **Positive Flows** | PASS | `guard-run` on an open run; the 19 cases of the review finding report file. |
| **Negative Flows** | PASS | Existing rejection cases are unchanged. |
| **Edge Cases** | PASS | The resolution case fails on an empty command list. |
| **Error Handling** | PASS | The six `RE-ERRORS` cases pass with the corrected mock filters. |
| **Concurrency** | N/A | No concurrent behavior. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines -> Post-change: 97.15% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.2027-01-01T05-29.md`.

Pester measures line and command coverage only, so no branch figure applies. The bundle copy is byte-identical to the measured repository file.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The fail-before run named the recorded invocation; the resolution case lists unresolved names. |
| **Arrange-Act-Assert Pattern** | PASS | Structure of the edited case is unchanged. |
| **Document Intent** | PASS | Existing case names; the fresh-start file states its blind spot. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No child process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | Disk read, root resolver, file-read seam, and clock seam are replaced. |
| **Environment Stability** | PASS | The cycle removes a dependence on outer-scope state. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T05-30.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md`; `remediation-inputs.2027-01-01T04-55.md` for the cycle. |
| **Read existing change plans** | PASS | The cycle plan names the comparison gate of cycle 0. |
| **Document the plan** | PASS | `plan.2026-12-31T22-36.md` and `remediation-plan.2027-01-01T04-55.md`; the latter passes the plan validator. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One import moved; one assertion replaced by two; three mock filters replaced. |
| **Reusability** | PASS | No duplication introduced. |
| **Extensibility** | PASS | No interface changed. |
| **Separation of concerns** | PASS | No production logic changed. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Unchanged. |
| **At or below the 800-line hard limit** | PASS | Logical lines: script 776, bundle copy 776, new test 67, edited test 158. The script is above the 700-line advisory tier (Warning in the code review). |
| **Public vs internal** | PASS | No export changed. |
| **No circular dependencies** | PASS | The import graph is unchanged. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | No new name in this cycle. |
| **Docs/docstrings** | PASS | Comment-based help in the new test file. |
| **Comment why, not what** | PASS | The import comment states the cause of the order and names the issue. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/phase-gate.P1.2027-01-01T05-15.md`: repository format, no change. |
| **2. Linting** | PASS | Same artifact: 0 findings across the repository; `final-static.2027-01-01T05-15.md`. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `final-pester.2027-01-01T05-29.md`, full run, 0 failures. |
| **Full toolchain loop** | PASS | Static and test gates passed without a later code change. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages state each step. |
| **Design choices explained** | PASS | Design sections of both plans. |
| **Update supporting documents** | PASS | No documented command or rule changed. |
| **Provide next steps** | PASS | CI confirmation at the pull request head. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer hashes of both script copies are equal (`c12fa45c...b8f30e6`). The edited test file has no bundle copy. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| **Requirement Test Inventory** | PASS | Six rows of the cycle plan verified in section 5; one observation recorded in the code review (Info). |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | N/A | No production function changed. |
| **Parameter validation** | N/A | Unchanged. |
| **Avoid global state** | PASS | The test correction removes a read of outer-scope variables. |
| **Error handling** | PASS | `-ErrorAction Stop` is kept on the moved import. |
| **Approved verbs** | PASS | `Invoke`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | Pester 6.2.0 locally, the version the CI workflows import; `$PesterBoundParameters` is available in it. |
| **Use PoshQC Configuration** | PASS | All test runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | The corrected assertions state one read, and that it is the root read. |
| **Organization** | PASS | Mirrored locations unchanged. |
| **File Naming** | PASS | Both files end in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### Invoke-ParallelAdmission.ps1

| Test Name | Scenario Type | Status |
|---|---|---|
| guard-run reads the checkpoint of an open run | Positive, regression | PASS |
| resolves every Verb-Noun command the script names | Regression, contract | PASS |

**Coverage:** 96.79% (271 of 280 lines), read from `artifacts/pester/powershell-coverage.xml` of the final full run. No changed line is missed.

**Selection re-run by the reviewer:** the full-run report was written at 05:29 UTC, before the head commit at 05:31 UTC, and the review completion check treated it as stale. The reviewer re-ran coverage through the launcher `pester` suite over `tests/scripts/claude-lib/parallel-admission` and `Get-ReviewFindingReport.Tests.ps1` (05:44 to 05:45 UTC): exit 0, 317 tests, 0 failures. The script is again at 271 of 280 lines with line 64 covered. That report now replaces the full-run file and supplies per-file figures only; the repository figure of 97.15% comes from `final-pester.2027-01-01T05-29.md`. Earlier attempts ended with `TEST_EXECUTION_QUEUE_TIMEOUT` while another worktree held the suite lock; no test ran in them.

### Requirement Test Inventory (remediation plan)

| Row | Verification | Result |
|---|---|---|
| R-001 | `fail-before.2027-01-01T05-06.md`: both `RE-SAMPLE` cases failed with the two files in shard 4. | PASS |
| R-002 | The `RE-SAMPLE` cases exist, and `pass-after.2027-01-01T05-12.md` shows them passing with `$script:Path` set in the same shard. | PASS |
| R-003 | Total calls exactly 1 and calls with `$Root -ceq 'given'` exactly 1 exclude any label-file read. | PASS |
| R-004 | `RE-EMPTY` exercises a corrected filter: it reports 0 files only when the `Root` mock is selected. The reviewer confirmed by reading that no `{ $Path }` or `{ $Root }` filter remains. | PASS |
| R-005 | `NO-TEST:` reason holds: `git diff --name-status 061797789..HEAD` lists the test file and feature records only. | PASS |
| R-006 | `NO-TEST:` reason holds: final run 35876 passed, 0 failed, 97.15% lines. | PASS |

The cycle-0 plan has no inventory section.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 35897 tests, 35874 passed, 0 failed, 589 s | PASS |
| Final full Pester run | 35899 tests, 35876 passed, 0 failed, 591 s | PASS |
| `Get-ReviewFindingReport.ps1 entry` in the final run (JUnit) | 19 passed | PASS |
| Fresh-start cases in the final run (JUnit) | 2 passed | PASS |
| Reproduction selection before the correction | 257 passed, 2 failed, expected | PASS |
| Reproduction selection after the correction | 259 passed, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `mcp__drm-harness__run_poshqc_format` | 0 files changed | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contract | launcher `pytest` on `test_push_down_claude_resource_contracts.py` (cycle 0; no covered file changed since) | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

CI on the reviewed head had not completed when this audit was written. Every row is a local claim to be compared with CI at the pull request head; none is a CI result. The Python total (`Enforce Python coverage thresholds`) has no local claim, because no Python file changed. The run at head `061797789` failed in `poshqc / PowerShell QC shard 3`, as recorded in `remediation-inputs.2027-01-01T04-55.md`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | f0f705813b86d3bd6c26858ecb82acd7bc0d4293 | phase-gate.P1.2027-01-01T05-15.md |
| poshqc / PowerShell QC shard 3 | pass | reproduction selection: 259 passed, 0 failed; not the CI shard allocation | f0f705813b86d3bd6c26858ecb82acd7bc0d4293 | pass-after.2027-01-01T05-12.md |
| poshqc / PowerShell QC | pass | 97.15% line repository; 35876 passed, 0 failed | f0f705813b86d3bd6c26858ecb82acd7bc0d4293 | final-pester.2027-01-01T05-29.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract file only: 14 passed | f0f705813b86d3bd6c26858ecb82acd7bc0d4293 | phase-gate.P1.2027-01-01T04-10.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI has not completed on the reviewed head. The local selection reproduces the shard pairing, not the CI allocation. Not blocking for this review; a green CI gate remains required before merge.
- `Invoke-ParallelAdmission.Integration.Tests.ps1` was not run locally, as the integration lane rule prescribes (`evidence/other/local-lane-deviation.2027-01-01T04-04.md`). Not blocking.
- `git diff --check` reports trailing whitespace in two baseline evidence files (empty field values). Not blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** One assertion was replaced by two stronger assertions; no test was removed or skipped.

---

## 9. Summary of Changes

- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: JSON module import moved after the scheduling input import, with a two-line comment.
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: the same change.
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1`: new, two cases.
- `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`: mock filters test bound parameters; the `RE-SAMPLE` assertion no longer reads an outer-scope variable.
- Feature records: issue, plans, reviews, remediation inputs, evidence, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**No further remediation.** CI must be green at the pull request head before merge.

---

## Appendix A: Test Inventory

- `Invoke-ParallelAdmission.FreshStart.Tests.ps1`: `guard-run reads the checkpoint of an open run`; `resolves every Verb-Noun command the script names`
- `Get-ReviewFindingReport.Tests.ps1`: 19 cases, names unchanged

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat aec03726953ad71d9e765cb18b09387110dced05..f0f705813b86d3bd6c26858ecb82acd7bc0d4293
git -C <worktree> diff --name-status 061797789..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: file hashes, logical line counts, coverage XML and JUnit parsing,
# search for other assignments of $script:Path under tests/
# Read from executor evidence, not re-run: format, lint, full Pester, reproduction selection, bundle contract pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
