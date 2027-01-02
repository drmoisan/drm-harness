# Policy Compliance Audit: UX Penpot live-check corrections (Issue #1369)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f` of `epic/ux-gated-workflow-integration` and reviewed head `642a610bf4c7a5b34a7a90936abc80518d0a0b6e`; the full branch diff, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 6 files (2 production, 2 bundle copies, 1 new test, 1 changed test) | 38957 tests | 0 failures, 0 errors, 23 disabled | 97.23% lines | 97.26% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are Markdown runbooks and feature records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1369-ux-penpot-live-check-corrections/evidence/baseline/pester.2027-01-01T19-48.md`
- PowerShell post-change coverage artifact: `.dev/active/1369-ux-penpot-live-check-corrections/evidence/qa-gates/pester.2027-01-01T21-07.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds a named tolerance of 0.001 to the number comparison of the Penpot read-back, records two observed facts in the live-check runbook, and reduces a two-line comment in the Codex preimplementation gate hook to one line so that the file returns to its 500-line limit. Bundle copies carry the same changes. No blocking policy finding was identified.

The reviewer read `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/pester-junit.xml` of the final full run and did not re-run the suite. The commits after that run's head `9790904b1` change only paths in the feature folder.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (`.claude/lib/ux-evidence` and `.codex/hooks` are T3; the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow against the resolved base branch.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1369-ux-penpot-live-check-corrections/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own in-memory tables; the imported modules are removed in `AfterAll`. |
| **Isolation** | PASS | One comparison behavior per case group. |
| **Fast Execution** | PASS | Pure in-memory comparisons. |
| **Determinism** | PASS | No clock, randomness, network, or file write. |
| **Readability & Maintainability** | PASS | Descriptive case names and a file description that states the fixtures are synthetic. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester.2027-01-01T19-48.md`. |
| **No Coverage Regression** | PASS | Module 92.05% to 92.94%; repository 97.23% to 97.26%. |
| **Changed Files Meet Thresholds** | PASS | `UxPenpotJournal.psm1` 158 of 170 (92.94%); `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` 190 of 190 (100.00%), comment change only. |
| **New Code Coverage** | PASS | 20 of 20 added executable lines of the module are covered. |
| **Positive Flows** | PASS | Noise values return `full` for `property-change` and `create`. |
| **Negative Flows** | PASS | Values above the tolerance and values of another type return `none`. |
| **Edge Cases** | PASS | Both sides of the limit, the exact limit, nested values, key case, array length and order. |
| **Error Handling** | N/A | No error path added. |
| **Concurrency** | N/A | No concurrent behavior. |
| **State Transitions** | N/A | The changed function is a pure comparison. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.26% lines. Change: +0.03% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1369-ux-penpot-live-check-corrections/evidence/qa-gates/coverage-comparison.2027-01-01T21-07.md`.

Pester measures line and command coverage only, so no branch figure applies. The reviewer recomputed the post-change figures from the coverage XML and obtained the same values. The baseline ran before the merge of the integration branch, so the two repository figures cover different trees (549 and 553 files). The baseline artifact records no per-file figure for the Codex hook; its diff changes no executable line.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | `Should -BeExactly` reports the expected and actual classification under a case name that states the input. |
| **Arrange-Act-Assert Pattern** | PASS | A shared helper arranges and acts; each case asserts. |
| **Document Intent** | PASS | `.DESCRIPTION` of the new file states the source of the noise values. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No Penpot call, network, child process, or temporary file. |
| **Use Mocks/Stubs** | PASS | No mock is needed for a pure function. |
| **Environment Stability** | PASS | Paths resolve from `$PSScriptRoot`. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T21-10.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` with eight acceptance criteria. |
| **Read existing change plans** | PASS | Research file under `research/`. |
| **Document the plan** | PASS | `plan.2027-01-01T14-14.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One private function and one named constant. |
| **Reusability** | PASS | Reuses the canonical JSON and shape-field helpers. |
| **Extensibility** | PASS | No exported function or parameter changed. |
| **Separation of concerns** | PASS | The comparison is pure. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The function sits beside its only caller. |
| **At or below the 800-line hard limit** | PASS | Logical lines: module 487, Codex hook 500, new test 100, runbook test 40. |
| **Public vs internal** | PASS | `Test-UxPenpotValueMatch` is not exported. |
| **No circular dependencies** | PASS | No import changed. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Test-UxPenpotValueMatch`, `$script:ReadBackNumberTolerance`. |
| **Docs/docstrings** | PASS | Help for the new function; the help of `Compare-UxPenpotReadBack` states the tolerance and its effect. |
| **Comment why, not what** | PASS | The constant's comment states the cause of the noise. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static-powershell.2027-01-01T20-53.md`: no file rewritten. |
| **2. Linting** | PASS | Same artifact: 0 PSScriptAnalyzer findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester run, 0 failures. |
| **Full toolchain loop** | PASS | Static and test gates passed after the last code commit, `7066f9bd7`. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per step with the issue number in the code commits. |
| **Design choices explained** | PASS | Scope and Design section of the plan. |
| **Update supporting documents** | PASS | Runbook and its bundle copy updated. |
| **Provide next steps** | PASS | Section 8. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer hash comparison: module, runbook, and Codex hook each equal their bundle copy. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. The line limit and its tests are unchanged. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| **Requirement Test Inventory** | PASS | Rows R-001 to R-013 and PF-001: each named test exists, asserts the requirement, and its file has 0 failures in the final run. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | No file rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType([bool])]` on the new function. |
| **Parameter validation** | PASS | `[AllowNull()]` on both values, which are expected to be any JSON value. |
| **Avoid global state** | PASS | One module-scope constant, beside the existing `$script:DispatchLimit`. |
| **Error handling** | PASS | Unreadable input handling of the caller is unchanged. |
| **Approved verbs** | PASS | `Test`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | `#Requires` Pester 5.0.0; `Describe`, `It`, `-ForEach`. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Cases assert the classification of `Compare-UxPenpotReadBack`. One case reads the constant and help text, which AC1 requires to be named and documented. |
| **Organization** | PASS | `tests/scripts/claude-lib/ux-evidence/` follows the mirror of the library. |
| **File Naming** | PASS | Ends in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### UxPenpotJournal.psm1

| Test Name | Scenario Type | Status |
|---|---|---|
| reads the noise value as 120 for each kind (4 cases) | Positive, regression | PASS |
| within and above the tolerance, and at the exact limit (5 cases) | Boundary | PASS |
| compares a value of each other type exactly (4 cases) | Negative | PASS |
| nested values (6 cases) | Positive and negative | PASS |
| names the tolerance 0.001 and documents it | Contract | PASS |

**Coverage:** 92.94% (158 of 170 lines). The 12 missed lines existed before this change.

**Not covered:** No added line.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 38079 tests, 2 failures that predate the branch | Recorded |
| Final full Pester run | 38957 tests, 0 failures, 0 errors, 23 disabled, 672 s | PASS |
| New test file in the final run (JUnit) | 20 tests, 0 failures | PASS |
| Runbook contract file in the final run | 33 tests, 0 failures | PASS |
| Fail-before run on the unfixed module | 0 passed, 4 failed, expected | PASS |
| Bundle contract pytest files | 16 passed at the phase gate; 11 Codex contract tests passed after the hook fix | PASS |

The two baseline failures were the 500-line limit tests of the Codex gate hook, which had 501 lines on the base branch. Both pass in the final run.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-PoshQCFormat` | no file rewritten | PASS |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with repository settings | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contract | launcher `pytest` on the two push-down contract files | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

No pull request exists for the branch and no CI result is relied on, so each row is a local claim to be compared with CI where it runs. The Python total (`Enforce Python coverage thresholds`) has no local claim, because no Python file changed. The head is the reviewed head; the last code change is `7066f9bd7`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, no file reformatted | 642a610bf4c7a5b34a7a90936abc80518d0a0b6e | final-qc-static-powershell.2027-01-01T20-53.md |
| poshqc / PowerShell QC | pass | 97.26% line repository; 38957 tests, 0 failures | 642a610bf4c7a5b34a7a90936abc80518d0a0b6e | pester.2027-01-01T21-07.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract files only: 16 passed | 642a610bf4c7a5b34a7a90936abc80518d0a0b6e | phase-gate.P1.2027-01-01T20-14.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- `evidence/issue-updates/issue-1369.2027-01-01T21-10.md` is untracked at the reviewed head. Commit it with the review artifacts. Not blocking.
- `git diff --check` reports trailing whitespace in `evidence/baseline/test-cadence-tier.2027-01-01T19-15.md`, line 7. Not blocking.
- The Codex hook comment change is outside the issue's acceptance criteria. It is recorded in `evidence/other/codex-gate-line-limit-fix.2027-01-01T20-53.md`, added to the plan's Write Set, and committed alone. Not blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The branch removes and skips no test.

---

## 9. Summary of Changes

- `.claude/lib/ux-evidence/UxPenpotJournal.psm1` and bundle copy: tolerance constant, `Test-UxPenpotValueMatch`, updated help of `Compare-UxPenpotReadBack`.
- `.claude/lib/ux-evidence/penpot-live-check-runbook.md` and bundle copy: `session_id` source and observed I1 result.
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` and bundle copy: comment reduced by one line.
- `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1`: new, 20 cases.
- `tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1`: five tokens added.
- Feature records: `issue.md`, plan, research, evidence, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**Ready for merge into the integration branch flow.** Any CI run required for the pull request must be green before merge.

---

## Appendix A: Test Inventory

- `UxPenpotReadBack.Tests.ps1`: `reads <Actual> as 120 for <Kind>`; `is full for <Actual>, within the tolerance`; `is none for <Actual>, above the tolerance`; `is full at the exact limit`; `names the tolerance 0.001 and documents it`; `compares a <Type> exactly`; `applies the tolerance to a number nested in an array and an object`; `keeps a nested <Difference> as a mismatch`
- `UxPenpotRunbook.Tests.ps1`: `holds the token "<_>"`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --name-status 1c48c57cfc8e101fca5e691191dcd9f12c937a2f..642a610bf4c7a5b34a7a90936abc80518d0a0b6e
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: coverage XML and JUnit parsing, sha256sum of mirrored files,
# logical line counts, pwsh probes of Compare-UxPenpotReadBack with parsed JSON values
# Read from executor evidence, not re-run: format, lint, full Pester, bundle contract pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
