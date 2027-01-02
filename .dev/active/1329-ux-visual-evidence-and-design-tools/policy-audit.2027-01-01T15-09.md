# Policy Compliance Audit: UX visual evidence and design tools (Issue #1329)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9` of the base branch `epic/ux-gated-workflow-integration` and reviewed head `525b60bc96d7e44300231151b6488751ae4d0027`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 27 files (6 production, 6 bundle copies, 15 test) | 37148 tests in the full run; 687 in the remediation gate | 37129 pass, 0 fail, 19 skipped; 687 pass, 0 fail | 97.18% lines | 97.18% lines | 97.35% lines |

Python, TypeScript, C#, and Bash have no changed source files. The preview templates are text files with the suffix `.template`. The remaining changes are JSON, YAML, and Markdown.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/baseline/pester.2027-01-01T09-43.md`
- PowerShell post-change coverage artifact: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/remediation-gate.F4-F5.2027-01-01T15-05.md` for the three files of the remediation, and the comparison summary below for the rest
- Per-language comparison summary: section 1.2.1 and `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`

---

## Executive Summary

The audit covers the full branch diff of 131 files and is the reaudit of remediation cycle 2. The branch adds the library `.claude/lib/ux-evidence/`, its tests, fixtures, bundle copies, and manifest entries. Format, lint, tests, coverage, file size, mirror parity, and evidence locations comply.

F4 and F5 of the prior review are closed. The reviewer repeated the recorded reproductions: each gives the required code, appends nothing, and keeps the write open. No blocking finding remains. Two new notes that do not block are in `code-review.2027-01-01T15-09.md`. The review verdict is `PASS`.

The review artifacts keep the structure of the prior review set, which follows the bundled template files of the extension.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash rules: no changed source files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller required the full contract and the full branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root .` reported no violation. All evidence is under `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | State is rebuilt in `BeforeEach`; the suites run in parallel shards. |
| **Isolation** | PASS | One behavior per case. |
| **Fast Execution** | PASS | No browser start and no wait. |
| **Determinism** | PASS | Clock, process, paths, and environment are injected. |
| **Readability & Maintainability** | PASS | Case names state input and expected result. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester.2027-01-01T09-43.md`. |
| **No Coverage Regression** | PASS | 53978 of 55543 lines before; 54546 of 56126 after. No drop in the three files that cycle 2 changed. |
| **New Files Meet Thresholds** | PASS | Lowest new file 92.05% against 85%. |
| **Positive Flows** | PASS | Each exported function has a success case. |
| **Negative Flows** | PASS | Cases for F4 (12 in the scope function, three adapter actions, both forms of `resume`) and F5 exist. 45 cases pair each classification with each journal action. |
| **Edge Cases** | PASS | PNG, viewport, path, and read-back boundaries; malformed field types. |
| **Error Handling** | PASS | Each documented code has a case. |
| **Concurrency** | PASS | Second-session lock cases and a refused append. |
| **State Transitions** | PASS | Every journal state is used. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.18% lines. Change: +0.00% lines. New/changed-code coverage: 97.35%. Disposition: PASS. Evidence: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`.

New/changed-code coverage is 587 of 603 lines over the six new files: three files from the gate of cycle 2, and three files that did not change since the final full run. The repository figure comes from that full run, because the gate of the remediation is a selection run. Pester measures no branch figure, so no branch threshold applies.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Exact comparisons of codes, states, and paths. |
| **Arrange-Act-Assert Pattern** | PASS | Used in the multi-step cases. |
| **Document Intent** | PASS | Header comment in each test file. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No network, process, or temporary file. |
| **Use Mocks/Stubs** | PASS | Byte, process, directory, and journal seams. |
| **Environment Stability** | PASS | No environment variable is set. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document, the two earlier reviews, and `evidence/qa-gates/self-review.2027-01-01T15-05.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md`, `spec.md`, `user-story.md`. |
| **Read existing change plans** | PASS | `upstream-contract.2027-01-01T09-30.md` verifies the wave-0 contracts. |
| **Document the plan** | PASS | `plan.2026-12-30T20-19.md` with preflight clearance, and `remediation-plan.2027-01-01T13-13.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | Plain functions. |
| **Reusability** | PASS | Wave-0 helpers are reused. The fixes reuse `Test-UxPenpotScope`, `Test-UxNonEmptyString`, and `Test-UxPattern`. |
| **Extensibility** | PASS | Named parameters with defaults. |
| **Separation of concerns** | PASS | Decisions are separate from file access and process start. |
| **Fail fast and explicitly** | PASS | An observation with an unusable identifier, without a tool call, or without an outcome is refused with a code. N9 in the code review is a minor residual case. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Four modules and two entry scripts. |
| **At or below the 800-line hard limit** | PASS | Largest production file 484 lines. Largest test file 511 lines, above the 500-line guidance, which gives no finding. `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | PASS | Explicit export lists. |
| **No circular dependencies** | PASS | Adapter, journal, observation, capture, common. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Names match the specification. |
| **Docs/docstrings** | PASS | Comment-based help on each function; the changed rules are stated in it. |
| **Comment why, not what** | PASS | Comments state reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `remediation-gate.F4-F5.2027-01-01T15-05.md`: 1197 files, 0 would change. |
| **2. Linting** | PASS | Same artifact: 1189 files, 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `pester.2027-01-01T12-12.md` and the remediation gate: 0 failures. |
| **Full toolchain loop** | PASS | One clean final pass, then one clean remediation gate at `ef99aeb51`. The later commits change only the feature folder. |
| **Explicit reporting** | PASS | Command and exit code in each artifact. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and `local-final-qc.2027-01-01T12-12.md`. |
| **Design choices explained** | PASS | `spec.md`, Contract Changes, resume procedure, and adapter entry. |
| **Update supporting documents** | PASS | Runbook and preview guidance. |
| **Provide next steps** | PASS | Pending criteria are listed. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Recursive diff of the library and its bundle copy: no difference. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist. |
| **Exclusion policy** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `.claude/lib/ux-evidence` is T3; the tier check reports 43 entries and 43 projects. |
| **Requirement Test Inventory** | PASS | See section 5. |
| **Dependencies** | PASS | Neither `package.json` is in the diff. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files changed. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; each suppression has a justification, and cycle 2 adds none. |
| **Advanced functions** | PASS | `CmdletBinding` throughout. |
| **Parameter validation** | PASS | Validated sets and ranges; required parameters by action. |
| **Avoid global state** | PASS | Script-scope values are constants. |
| **ShouldProcess** | PASS | File and directory changes are guarded; `Add-UxPenpotJournalLine` is called behind the guard of its caller. |
| **Approved verbs** | PASS | Analyzer result. |
| **Large-path routing** | PASS | Six production files on the orchestrated path. |

### Section 3D: JSON Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Valid and formatted** | PASS | Prettier reports no change; the suites parse the files. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6** | PASS | Run through the launcher. |
| **Use PoshQC Configuration** | PASS | Launcher `pester` suite. |
| **Mock the wrapper, not the executable** | PASS | `Invoke-UxChromeExe` and `-ProcessStarter`. |
| **Organization** | PASS | The test folder mirrors the library. |
| **File Naming** | PASS | `*.Tests.ps1`; two dot-sourced helpers. |

---

## 5. Test Coverage Detail

Per-file line coverage of the new PowerShell files. The adapter, the journal, and the observation module come from the gate of cycle 2; the other three files did not change since the final full run. The reviewer confirmed all six figures in the coverage XML of that gate:

| File | Lines covered | Line coverage | Verdict |
|---|---|---|---|
| `Invoke-UxEvidenceCapture.ps1` | 34 of 34 | 100.00% | PASS |
| `Invoke-UxPenpotAdapter.ps1` | 102 of 102 | 100.00% | PASS |
| `UxChromeResolution.psm1` | 44 of 46 | 95.65% | PASS |
| `UxEvidenceCapture.psm1` | 148 of 150 | 98.67% | PASS |
| `UxPenpotJournal.psm1` | 139 of 151 | 92.05% | PASS |
| `UxPenpotObservation.psm1` | 120 of 120 | 100.00% | PASS |

### Requirement Test Inventory

Rows R-001 to R-120 and PF-001 to PF-027 of the feature plan were verified in the prior review, and cycle 2 removed no named test. The reviewer compared rows R-001 to R-018 and PF-001 to PF-003 of the remediation plan with the test files. Each `TEST:` row has the named test with a matching assertion. The `NO-TEST:` reason of R-007 holds: the adapter entry section names the code and its reason, and the criteria text is unchanged. Two parametrized tests were renamed and extended, and no assertion was removed.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 36645 passed, 0 failed, 19 skipped, 581 s | PASS |
| Final full Pester run | 37129 passed, 0 failed, 19 skipped, 620 s | PASS |
| Remediation gate of cycle 2, Pester selection | 687 passed, 0 failed | PASS |
| Remediation gate of cycle 2, pytest and Jest selections | 58 and 24 passed, 0 failed | PASS |
| Final pytest run | 17814 passed, 0 failed, 7 skipped | PASS |
| Final extension Jest run | 7795 passed, 0 failed, 1 skipped | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | PoshQC format | 1197 files, 0 would change | PASS |
| PSScriptAnalyzer | repository settings | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contracts | pytest and extension Jest | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Quality tiers | `check_quality_tiers` | OK | PASS |

These results were read from the gate artifacts and not re-run, except the tier check, the mirror comparison, and the evidence-location check, which the reviewer ran.

---

## CI Cross-check

CI is `integration_only` for this child, so no CI run exists for this head. Every row is a local claim to compare with the integration branch CI after the merge. The full test figures were measured at `ad09b6c63`. The gates of both remediation cycles cover every production file that changed later. The orchestrator repeats the full suites on this head, and that result was not available to this review. No Python file changed, so the Python total (`Enforce Python coverage thresholds`) has no local claim.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | 525b60bc96d7e44300231151b6488751ae4d0027 | remediation-gate.F4-F5.2027-01-01T15-05.md |
| poshqc / PowerShell QC | pass | 97.18% line repository; 37129 passed, 0 failed | 525b60bc96d7e44300231151b6488751ae4d0027 | pester.2027-01-01T12-12.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 17814 passed, 0 failed | 525b60bc96d7e44300231151b6488751ae4d0027 | pytest.2027-01-01T12-12.md |
| drm-harness Extension Tests | pass | 7795 passed, 0 failed | 525b60bc96d7e44300231151b6488751ae4d0027 | jest-extension.2027-01-01T12-12.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- No blocking gap. F4 and F5 are closed.
- Not blocking: notes N1 to N6, N9, and N10 in the code review.
- Not blocking: a full-suite result for this exact head is being produced by the orchestrator and is not part of this audit.
- Not blocking: the live Penpot check has not been run; the prerequisite is `owner_authentication`, as decisions D6 and D10 allow.
- Not blocking: seven acceptance criteria wait for integration CI.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The 19 skipped tests are those of the baseline.

---

## 9. Summary of Changes

- `.claude/lib/ux-evidence/`: six PowerShell files, one runbook, five template and guidance files; byte-identical bundle copies.
- `pack-manifests/core.json`: 12 entries. `quality-tiers.yml`: one T3 entry.
- `tests/scripts/claude-lib/ux-evidence/` and `tests/fixtures/ux-penpot/`: 15 test files and 21 fixtures.
- `.dev/active/1329-ux-visual-evidence-and-design-tools/`: spec, story, plans, reviews, and evidence.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

Coverage verdicts: PowerShell PASS. No section has a FAIL result.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**Ready for merge** into the integration branch, after the repeated full suites pass on this head. No remediation inputs are needed.

---

## Appendix A: Test Inventory

- Capture: `UxChromeResolution`, `UxEvidenceCapture`, `UxEvidenceCapture.Viewport`, `UxEvidenceCapture.Process`, `UxEvidenceCapture.Contract`, `Invoke-UxEvidenceCapture`
- Penpot: `UxPenpotFixtures`, `UxPenpotObservation`, `UxPenpotJournal`, `Invoke-UxPenpotAdapter`, `UxPenpotRunbook`
- Templates and packaging: `UxPreviewTemplates`, `UxEvidence.Manifest`

Each name ends in `.Tests.ps1` under `tests/scripts/claude-lib/ux-evidence/`.

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git diff --stat ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9..HEAD
git diff 8154fcd7e..HEAD -- .claude tests
# Mirror parity
diff -r .claude/lib/ux-evidence extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence
# Evidence locations and tiers
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers
# Reviewer reproductions, in a scratch directory with synthetic observations
pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -Action <action> ...
# Read from executor evidence, not re-run
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
