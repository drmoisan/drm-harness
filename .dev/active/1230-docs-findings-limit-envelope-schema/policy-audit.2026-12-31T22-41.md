# Policy Compliance Audit: docs FINDINGS_LIMIT marker severity (#1230)

**Audit Date:** 2026-12-31
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` of `main` and reviewed head `67e25c48b54a4a2193847880eadeccbdf01078b9`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 4 files (1 production, 1 bundle mirror, 2 test) | 34479 executed and passed; 13 added | PASS: 34479 pass, 0 fail, 18 skipped | 97.07% lines repo-wide; 100.00% changed file | 97.07% lines repo-wide; 100.00% changed file | 100.00% (5 of 5 changed executable lines) |

All other changed files are Markdown and JSON records in the feature folder. No Python, TypeScript, C#, or Bash file changed.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `evidence/baseline/pester-gate.2026-12-31T20-46.md`
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml`, recorded in `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md`
- Per-language comparison summary: section 1.2.1 and `evidence/qa-gates/coverage-comparison.2026-12-31T22-35.md`

Evidence paths that start with `evidence/` are relative to `.dev/active/1230-docs-findings-limit-envelope-schema/`.

---

## Executive Summary

The branch complies with the policies evaluated. There are no blocking findings. `Get-DocsOrderedFinding` now gives its truncation marker severity `error` only when a dropped finding is `error`, and `warning` otherwise. The bundle mirror is byte-identical, and 13 test cases were added without removing or changing an existing test line.

The review read the full branch diff, the callers of the changed function, and the execution evidence. It parsed `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/pester-junit.xml` directly and reproduced the recorded figures. Both reports were written at 22:34 UTC, after the last edit of the changed files (21:41 UTC), and the worktree was clean at the reviewed head, so no suite was re-run.

**Policy documents evaluated:**
- PASS: `.claude/rules/general-code-change.md`
- PASS: `.claude/rules/general-unit-test.md`
- PASS: `.claude/rules/quality-tiers.md` (`.claude/lib/docs` is classified T3; property and mutation tests are not required)
- PASS: `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- N/A: Python
- PASS: `.claude/rules/powershell.md`
- N/A: Bash
- N/A: JSON (the only JSON files are evidence records; the envelope schema is unchanged)

**Temporary artifacts cleanup:**
- PASS: no temporary script is in the branch diff.
- N/A: no ongoing tooling script was added.

---

## Rejected Scope Narrowing

None. The caller supplied the full merge-base-to-head range and did not narrow it.

## Evidence Location Compliance

PASS. `validate_evidence_locations.py --root` exited 0, and the branch diff holds no file under `artifacts/`. All evidence is under the feature folder's `evidence/<kind>/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each new test builds its own in-memory findings. The module import added to `DocsSchemaContract.Tests.ps1` is removed by the existing `AfterAll`, which already names `DocsFinding`. |
| **Isolation** | PASS | Each `It` block targets one behavior of the bound or of one envelope. |
| **Fast Execution** | PASS | In the final gate each new unit test took at most 0.036 s, and the two schema tests took 0.620 s and 0.563 s. |
| **Determinism** | PASS | No clock, randomness, network, or file write. |
| **Readability & Maintainability** | PASS | Descriptive names; arrange comments state which position is dropped. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | 97.07% lines (52057 of 53629) repo-wide; 100.00% (88 of 88) for the changed file. Artifact: `evidence/baseline/pester-gate.2026-12-31T20-46.md` |
| **No Coverage Regression** | PASS | 97.07% (52062 of 53632) repo-wide; 100.00% (91 of 91) for the changed file. Artifact: `evidence/qa-gates/coverage-comparison.2026-12-31T22-35.md` |
| **Changed Files Meet Thresholds** | PASS | 100.00% against the 85% line threshold. Pester measures no branch coverage, so no branch threshold applies. |
| **New Code Coverage** | PASS | 5 of 5 changed executable lines. Lines 175 to 177 of the module each show covered instructions and none missed. |
| **Comprehensive Coverage** | PASS | Both marker severities are executed and asserted. |
| **Positive Flows** | PASS | Warning-only and info dropped sets; exit-0 result of 101 warnings. |
| **Negative Flows** | PASS | `Limit` 0 and 10001 are rejected with an asserted error identifier. |
| **Edge Cases** | PASS | Error at positions Limit and Limit + 1; exactly Limit findings; double bound. |
| **Error Handling** | PASS | Parameter validation is unchanged and asserted; no new error path exists. |
| **Concurrency** | N/A | Pure function. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: +0.004 points. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `evidence/baseline/pester-gate.2026-12-31T20-46.md`, `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md`, `evidence/qa-gates/coverage-comparison.2026-12-31T22-35.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The schema test renders each returned code and pointer; the text recorded in `evidence/regression-testing/fail-before.2026-12-31T21-33.md` identified the defect directly. |
| **Arrange-Act-Assert Pattern** | PASS | Used by every new test; the parameter-validation test combines act and assert because it asserts a throw. |
| **Document Intent** | PASS | Names state the condition and the expected severity. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | The new tests use in-memory findings plus the committed schemas and examples that the suite already loaded. |
| **Use Mocks/Stubs** | N/A | None needed. |
| **Environment Stability** | PASS | No temporary file, global variable, or environment change. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This audit, with the code review and feature audit of the same timestamp. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | Issue #1230 and `spec.md`. |
| **Read existing change plans** | PASS | `plan.2026-12-30T18-59.md` and the research record. |
| **Document the plan** | PASS | All plan tasks are checked; commits carry task identifiers. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One local variable and one condition in one function. |
| **Reusability** | PASS | Reuses `Test-DocsFindingHasError`, so the marker and its consumers apply the same error test. |
| **Extensibility** | PASS | Signature, limits, and exports are unchanged. |
| **Separation of concerns** | PASS | The function remains pure. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | No file added outside the feature folder. |
| **At or below the 800-line hard limit** | PASS | Logical lines: `DocsFinding.psm1` 289 (both copies), `DocsFinding.Tests.ps1` 356, `DocsSchemaContract.Tests.ps1` 355. No file reaches 700. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No export changed. |
| **No circular dependencies** | PASS | No production import added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `$markerSeverity`. |
| **Docs/docstrings** | PASS | `.DESCRIPTION` states the conditional severity. |
| **Comment why, not what** | PASS | The added comment gives the reason for the condition. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `Invoke-Formatter` compared with file text; 0 of 4 files differ. `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md` |
| **2. Linting** | PASS | `Invoke-ScriptAnalyzer`; 0 findings. `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md` |
| **3. Type checking** | N/A | Not applicable to PowerShell. |
| **4. Testing** | PASS | Full `pester` suite through the launcher; exit 0. `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| **Contract tests** | PASS | Push-down contracts: 34 passed. `evidence/qa-gates/final-qc-push-down-contracts.2026-12-31T22-35.md` |
| **Full toolchain loop** | PASS | One clean pass; integration tests run in CI. |
| **Explicit reporting** | PASS | Each step has an artifact with command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | PR #1348 body and commit messages. |
| **Design choices explained** | PASS | Rejected alternatives are recorded in `spec.md` and the PR body. |
| **Update supporting documents** | PASS | Function help updated. No documentation page states the marker severity. |
| **Provide next steps** | PASS | CI completion, then merge through the normal gates. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 differences. `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md` |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings at Error, Warning, and Information. `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md` |
| **Fix all findings** | PASS | None existed; no suppression was added. |
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` are unchanged. |
| **Parameter validation** | PASS | `ValidateRange(1, 10000)` is unchanged and now tested. |
| **Avoid global state** | PASS | Local variable only. |
| **Error handling** | PASS | Unchanged; no catch block added. |
| **Approved verbs** | PASS | No production function added; the test helper is `Get-TestWarningFinding`. |
| **Step 3: Type check** | N/A | Not applicable to PowerShell. |
| **Rerun loop if needed** | PASS | One iteration. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `It`, `-TestCases`, and `Should` assertions. |
| **Use PoshQC Configuration** | PASS | `Invoke-PoshQCParallelTest` through the launcher. |
| **Focused Unit Tests** | PASS | One behavior per test. |
| **Test Behavior Over Implementation** | PASS | Only exported functions are called. |
| **Mocking Used Sparingly** | PASS | No mock. |
| **Organization** | PASS | `tests/scripts/claude-lib/docs/` is the existing mirror of `.claude/lib/docs/`. |
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Logical Grouping** | PASS | New cases sit in the matching `Describe` blocks. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### Get-DocsOrderedFinding and New-DocsCommandResult (13 added test cases)

| Test Name | Scenario Type | Status |
|---|---|---|
| appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info | Positive | PASS |
| appends a warning FINDINGS_LIMIT marker when only a kept finding is error | Edge case (position Limit) | PASS |
| appends an error FINDINGS_LIMIT marker when the only error is dropped | Edge case (position Limit + 1) | PASS |
| appends no FINDINGS_LIMIT marker for exactly Limit findings | Edge case | PASS |
| rejects a Limit outside 1 to 10000: 0 | Negative | PASS |
| rejects a Limit outside 1 to 10000: 10001 | Negative | PASS |
| preserves Test-DocsFindingHasError across the bound: no error | Invariant | PASS |
| preserves Test-DocsFindingHasError across the bound: errors only kept | Invariant | PASS |
| preserves Test-DocsFindingHasError across the bound: only error dropped | Invariant | PASS |
| yields no error finding when an already bounded warning-only set is bounded again | Edge case (double bound) | PASS |
| bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker | Regression | PASS |
| accepts the exit-0 envelope of 101 warning findings | Regression (schema) | PASS |
| bounds an exit-1 result of 150 findings with a dropped error to an error marker | Edge case (schema) | PASS |

**Coverage:** 100% of `DocsFinding.psm1` (91 of 91 lines). **Not covered:** none.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Tests executed | 34479 passed, 18 skipped | PASS |
| Tests Failed | 0 | PASS |
| Execution Time | 762 s for the full gate | PASS |
| Test File Size | 356 and 355 logical lines | PASS |
| Code Coverage | 97.07% lines repo-wide; 100.00% changed file | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-Formatter` with the repository PSSA settings, check form | 0 differences | PASS |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with the repository PSSA settings | 0 findings | PASS |
| Pester Tests | `run-test-suite.sh pester` | 34479 passed, 0 failed | PASS |
| Mirror identity | `cmp` of the two `DocsFinding.psm1` copies (this review) | identical | PASS |

**Notes:** the baseline gate recorded one failure caused by the host lacking a command named `python`. The final gate ran with the worktree virtual environment on PATH, and that test passed. The change concerns the environment only.

---

## CI Cross-check

This review runs concurrently with CI. The outcomes below are claims from local evidence. When PR #1348 was read during the review, its head equaled the reviewed head, and the PowerShell and Python jobs were still queued.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 format differences, 0 findings | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md` |
| poshqc / PowerShell QC shard 1 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC shard 2 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC shard 3 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC shard 4 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC shard 5 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC shard 6 | pass | 0 failures | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| poshqc / PowerShell QC | pass | 97.07% lines | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 34 push-down contract tests passed; no Python total is claimed because no Python file changed | 67e25c48b54a4a2193847880eadeccbdf01078b9 | `evidence/qa-gates/final-qc-push-down-contracts.2026-12-31T22-35.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

None that affects compliance. `DocsCompleteIntegration.Tests.ps1` is an integration-lane file and was not run locally; the CI PowerShell shards supply that evidence (`evidence/other/integration-lane-deviation.2026-12-31T21-54.md`).

### Checks that do not apply

- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head.
- `modified-workflow-needs-green-run`: no workflow, benchmark, or action path changed.
- Process-reduction ledger: the diff reduces no gate, evidence, or review step.
- Vendored coverage exemptions: no exclusion entry and no `.push-down-manifest.json` change is in the diff.

### Approved Exceptions

None.

### Removed/Skipped Tests

None. The diff of the two test files removes no line.

---

## 9. Summary of Changes

The truncation marker severity now reflects the dropped findings, which makes exit-0 envelopes with more than 100 non-error findings valid against their schema.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

No FAIL or PARTIAL result was recorded.

### Policy-by-Policy Summary

- General Code Change Policy: PASS
- PowerShell Code Change Policy: PASS
- General Unit Test Policy: PASS
- PowerShell Unit Test Policy: PASS

### Metrics Summary

- 34479 tests passed, 0 failed
- 97.07% repo-wide and 100.00% changed-file line coverage
- All local quality checks passed

### Recommendation

**Ready for merge, subject to the CI green gate at the reviewed head.**

---

## Appendix A: Test Inventory

1. Get-DocsOrderedFinding > appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info
2. Get-DocsOrderedFinding > appends a warning FINDINGS_LIMIT marker when only a kept finding is error
3. Get-DocsOrderedFinding > appends an error FINDINGS_LIMIT marker when the only error is dropped
4. Get-DocsOrderedFinding > appends no FINDINGS_LIMIT marker for exactly Limit findings
5. Get-DocsOrderedFinding > rejects a Limit outside 1 to 10000: 0
6. Get-DocsOrderedFinding > rejects a Limit outside 1 to 10000: 10001
7. Get-DocsOrderedFinding > preserves Test-DocsFindingHasError across the bound: no error
8. Get-DocsOrderedFinding > preserves Test-DocsFindingHasError across the bound: errors only kept
9. Get-DocsOrderedFinding > preserves Test-DocsFindingHasError across the bound: only error dropped
10. Get-DocsOrderedFinding > yields no error finding when an already bounded warning-only set is bounded again
11. New-DocsCommandResult and ConvertTo-DocsEnvelopeText > bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker
12. Bounded command envelopes > accepts the exit-0 envelope of 101 warning findings
13. Bounded command envelopes > bounds an exit-1 result of 150 findings with a dropped error to an error marker

---

## Appendix B: Toolchain Commands Reference

```bash
# Tests with coverage (executor run, evidence inspected)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
# Push-down contracts (executor run, evidence inspected)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py
# Run by this review
git diff 9aec8aca0..67e25c48b
cmp .claude/lib/docs/DocsFinding.psm1 extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1
python3 scripts/dev_tools/validate_evidence_locations.py --root .
gh pr view 1348 --json headRefOid,statusCheckRollup
```

```powershell
# Formatting and linting (executor run, evidence inspected)
Invoke-Formatter -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 -Severity Error,Warning,Information
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2026-12-31
**Policy Version:** Current (as of audit date)
