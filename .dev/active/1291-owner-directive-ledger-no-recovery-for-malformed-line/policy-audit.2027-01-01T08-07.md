# Policy Compliance Audit: Owner-directive ledger has no recovery for a malformed line (Issue #1291)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `49c91879da73b0a3426f20b094fc602209864462` of `main` and reviewed head `46b938902ce40de6b8d8a912574f835669da54d7` (PR #1360); 16 files in the diff are outside `.dev/`, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 5 files (1 production, 1 bundle copy, 3 test) | 36153 tests | 36130 pass, 0 fail, 23 not run | 97.23% lines | 97.15% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are Markdown: two skills, one rule, their copies, and feature records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/baseline/ci-baseline.pester.2027-01-01T06-21.md`
- PowerShell post-change coverage artifact: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/qa-gates/final-qc-pester.2027-01-01T08-00.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The scope is the full branch diff against `main`. The branch changes the orchestrator stop-hook sibling so that a ledger line that fails rules B2-B8, or is not a JSON object, is written as a stderr warning instead of blocking the stop. It applies the same change to the bundle copy, updates three documents through their sources, and adds or updates three test files. No blocking policy finding was identified.

The reviewer read the coverage XML and both JUnit files of the final full runs and did not re-run a suite. In addition, the reviewer ran the issue repro through the real hook functions with a ledger file in a scratch directory outside the repository and the default warning writer. The stop was allowed when the checkpoint held both valid entries, it was blocked with `OWNER_DIRECTIVE_RELAY_MISSING` when `OD-1` was absent, and one warning line reached stderr in each case.

CI on the reviewed head had not completed when this audit was written. No result is claimed for a pending check.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (`.claude/hooks` is tier T3; the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller required the full workflow for the branch.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/`. A scan of the added lines for home-directory paths and the local host name returned no match.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case registers its own in-memory file map and warning list; `AfterAll` resets the shared module binding. |
| **Isolation** | PASS | One rule or decision path per case. |
| **Fast Execution** | PASS | No process start, wait, or disk write. |
| **Determinism** | PASS | File read, clock, branch, and resolver seams are mocked; the clock is fixed at 2026-12-10. |
| **Readability & Maintainability** | PASS | Case names equal the names in the plan inventory. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/ci-baseline.pester.2027-01-01T06-21.md`, CI run 53097571034 at the merge base. |
| **No Coverage Regression** | PASS | No changed line is missed. Hook file 94.70% to 94.81%. The baseline source is `ci-merge-base`, so the repository figure is compared CI against CI at S9. |
| **Changed Files Meet Thresholds** | PASS | Hook file 94.81% (128 of 135 lines) against 85%. |
| **New Code Coverage** | PASS | Lines 243, 286, 287, 384, and 385 are covered. No new production file. |
| **Positive Flows** | PASS | Repro item stop; parent stop for epic and parallel. |
| **Negative Flows** | PASS | Missing entry, rules B2, B3, B5, B6, B7, B8, and a non-object line. |
| **Edge Cases** | PASS | Reused id (B4), only invalid lines, two ledgers in one warning, non-ASCII text. |
| **Error Handling** | PASS | Conflict and coverage gap still block beside an invalid line; checkpoint errors are not routed to the warning. |
| **Concurrency** | N/A | One synchronous process. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.15% lines. Change: -0.08% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line/evidence/qa-gates/coverage-comparison.2027-01-01T08-00.md`.

The baseline is a CI figure and the post-change figure is a local one. Under the baseline rule of the review workflow, a local figure below the CI figure is not a finding, and the drop is judged CI against CI at S9. Pester measures line and command coverage only, so no branch figure applies. The bundle copy is byte-identical to the measured file.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The fail-before run printed the former block message; wording assertions name the missing statement. |
| **Arrange-Act-Assert Pattern** | PASS | Followed in the new cases. |
| **Document Intent** | PASS | File help states scope and seams in both new files. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | Only I/O, clock, git, and writer seams are replaced. |
| **Environment Stability** | PASS | `Invoke-PoshQCLeakScan` reports 0 failures. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T08-01.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | The executed plan names the plan it supersedes. |
| **Document the plan** | PASS | `plan.2027-01-01T01-01.md`, all tasks checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One writer function and two call sites; no new ledger grammar. |
| **Reusability** | PASS | The error filter and coverage check are reused. The warning format string occurs at two call sites (Info in the code review). |
| **Extensibility** | PASS | `-Writer` is optional with a default. |
| **Separation of concerns** | PASS | The stream write is behind a seam; selection rules stay in the library module. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The change stays in the file that owns the check. |
| **At or below the 800-line hard limit** | PASS | Logical lines: 436, 436, 429, 321, and 101. No file reaches the 700-line advisory tier. |
| **Public vs internal** | PASS | No existing signature changed. |
| **No circular dependencies** | PASS | No import added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Write-OrchestratorOutputOwnerPassDownWarning`. |
| **Docs/docstrings** | PASS | Help added and two stale help statements corrected. |
| **Comment why, not what** | PASS | `.DESCRIPTION` states that the append-only ledger allows no repair. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static.2027-01-01T08-00.md`: no file changed. |
| **2. Linting** | PASS | Same artifact: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `final-qc-pester` and `final-qc-pytest`, full runs, 0 failures. |
| **Full toolchain loop** | PASS | The second pass is clean. The first pass had one failure caused by the host having no `python` command; the artifact records the cause and the correction. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with a descriptive subject. |
| **Design choices explained** | PASS | `spec.md`, sections Root Cause Analysis and Proposed Fix. |
| **Update supporting documents** | PASS | Two skills and one rule. A search of tracked files outside `.dev/` finds no document that still states the removed block. |
| **Provide next steps** | PASS | Two follow-up items are recorded in the self-review. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer byte comparison: the hook, the rule, both skills, and both Codex bundle skills equal their bundle copies. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | No entry is required. The removed block enforced no evidence, task, gate, or review step; the line stays unselected and each error is still reported. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` covers `.claude/hooks`; the branch adds no project. |
| **Requirement Test Inventory** | PASS | R-001 to R-049 verified in section 5. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | PASS | `CmdletBinding` on the new function. |
| **Parameter validation** | PASS | `Message` is mandatory; both parameters are typed. |
| **Avoid global state** | PASS | None added. |
| **Error handling** | PASS | No error is hidden; every ledger error is in the warning. |
| **Approved verbs** | PASS | `Write`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | Pester 6. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Decisions and warning text are asserted. The default-writer case reads the parameter default because the spec forbids a write to the real stream in a test. |
| **Organization** | PASS | `tests/scripts/claude-hooks/` and `tests/scripts/claude-runtime/`. |
| **File Naming** | PASS | All end in `.Tests.ps1`. |

---

## 5. Test Coverage Detail

### validate-orchestrator-output-owner-pass-down.ps1

| Test File | Cases in the final run | Status |
|---|---|---|
| validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1 | 31 | PASS |
| validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1 | 61 | PASS |
| owner-directive-ledger-warning-wording.Tests.ps1 | 29 | PASS |

**Coverage:** 94.81% (128 of 135 lines), read from `artifacts/pester/powershell-coverage.xml` of the final full run. Lines not covered: 172 to 176, 179, and 180, in the git branch seam that this change does not modify.

### Requirement Test Inventory

The reviewer matched every `TEST:` row (43 rows) against the two JUnit files of the final runs. Each named test exists, and none failed or was skipped. The reviewer read the assertions of the three changed test files against rows R-001 to R-016, R-018, R-027 to R-029, and R-031 to R-039. The `NO-TEST:` rows hold as follows.

| Row | Verification | Result |
|---|---|---|
| R-026 | The branch diff contains no change to the PreToolUse hook, a library module, or the two suites that AC-10 names. | PASS |
| R-030 | `fail-before.2027-01-01T06-38.md` records the repro failure with the former block message. | PASS |
| R-045 | Leak scan clean; no temporary-file call in the three test files; the writer is mocked or given a `StringWriter`. | PASS |
| R-046 | The reason holds: the platform result exists only in CI. | PASS |
| R-047 | The reason holds: coverage is measured by the gate run. | PASS |
| R-049 | The gate artifacts show exit 0 for each stage of the second pass. | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline Pester (CI, merge base) | 36115 passed, 0 failed | PASS |
| Final full Pester run | 36153 tests, 36130 passed, 0 failed, 617 s | PASS |
| Final full pytest run | 17550 tests, 17543 passed, 0 failed, 145 s; 98.01% line, 95.54% branch | PASS |
| New suite before the fix | 31 tests, 24 failed, expected | PASS |
| New suite after the fix | 31 passed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | repository settings, five changed files | 0 files changed | PASS |
| PSScriptAnalyzer | repository settings; repository-wide at the phase 3 gate | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| pytest full gate | launcher `pytest` suite | exit 0 | PASS |
| Generator drift | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

Each row is a local claim to be compared with CI at the head below. None is a CI result, because these checks were pending when the audit was written. No Python file changed; the Python row states the executor's full local run.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | 46b938902ce40de6b8d8a912574f835669da54d7 | final-qc-static.2027-01-01T08-00.md |
| poshqc / PowerShell QC | pass | 97.15% line repository; hook file 94.81%; 36130 passed, 0 failed | 46b938902ce40de6b8d8a912574f835669da54d7 | final-qc-pester.2027-01-01T08-00.md |
| poshqc / PowerShell hook suites (Linux) | pass | changed suites: 31, 61, and 29 passed on a case-sensitive Linux host | 46b938902ce40de6b8d8a912574f835669da54d7 | final-qc-pester.2027-01-01T08-00.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.01% line, 95.54% branch; 17543 passed, 0 failed | 46b938902ce40de6b8d8a912574f835669da54d7 | final-qc-pytest.2027-01-01T08-00.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI has not completed on the reviewed head. AC-19 and the no-drop part of AC-20 depend on it. Not blocking for this review; the S9 CI green gate remains required before merge.
- `main` is ahead of the merge base. Its changes outside `.dev/` touch no file of this branch.
- `git diff --check` reports trailing whitespace in baseline evidence files (empty field values). Not blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** Three tests that asserted the removed block were renamed and assert a null decision and the warning text.

---

## 9. Summary of Changes

- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` and its bundle copy: warning writer added, two block returns replaced by a warning, help corrected.
- `.agents/skills/owner-directives/SKILL.md` and three copies: non-blocking warning and recovery procedure.
- `scripts/harness-generation/sources/rules/orchestrator-state.md` and two generated copies: two-result description and enforcement bullet.
- `.agents/skills/execution-environment/SKILL.md` and three copies: pass-down bullet.
- Three Pester files: one updated, two new.
- Feature records: issue, spec, plans, research, and evidence.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**No remediation.** CI must be green at the pull request head before merge.

---

## Appendix A: Test Inventory

- `validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`: 31 cases, new
- `validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`: 61 cases, three renamed
- `owner-directive-ledger-warning-wording.Tests.ps1`: 29 cases, new

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 49c91879da73b0a3426f20b094fc602209864462..46b938902ce40de6b8d8a912574f835669da54d7
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# CI state
gh pr checks 1360
# Reviewer checks: byte comparison of copies, logical line counts, coverage XML and JUnit parsing,
# and the issue repro through the real hook functions with a ledger file in a scratch directory
# Read from executor evidence, not re-run: format, lint, leak scan, generator check, full Pester, full pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
