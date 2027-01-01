# Policy Compliance Audit: UX visual evidence and design tools (Issue #1329)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9` of the base branch `epic/ux-gated-workflow-integration` and reviewed head `5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 27 files (6 production, 6 bundle copies, 15 test) | 37148 tests in the full run; 588 in the remediation gate | 37129 pass, 0 fail, 19 skipped; 588 pass, 0 fail | 97.18% lines | 97.18% lines | 97.31% lines |

Python, TypeScript, C#, and Bash have no changed source files. The preview templates are text files with the suffix `.template`. The remaining changes are JSON, YAML, and Markdown.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/baseline/pester.2027-01-01T09-43.md`
- PowerShell post-change coverage artifact: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/remediation-gate.F1-F3.2027-01-01T13-07.md` for the two files of the remediation, and the comparison summary below for the rest
- Per-language comparison summary: section 1.2.1 and `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`

---

## Executive Summary

The audit covers the full branch diff of 111 files and is the reaudit of remediation cycle 1. The branch adds the library `.claude/lib/ux-evidence/`, its tests, fixtures, bundle copies, and manifest entries. Format, lint, tests, coverage, file size, mirror parity, and evidence locations comply.

F1, F2, and F3 of the prior review are fixed for their recorded reproductions. Two blocking findings remain in the same guards: F4 (an identifier that is an empty list passes the target comparison) and F5 (an observation without any tool call closes a write as failed). The reviewer reproduced both. Details are in `code-review.2027-01-01T13-13.md`. The review verdict is `REMEDIATION_REQUIRED` on the full path.

The review artifacts follow the bundled template files of the extension.

**Policy documents evaluated:**
- PARTIAL `.claude/rules/general-code-change.md` (F4, F5)
- PARTIAL `.claude/rules/general-unit-test.md` (negative cases of F4 and F5)
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash rules: no changed source files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller required the full contract and did not narrow the scope.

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
| **No Coverage Regression** | PASS | 53978 of 55543 lines before; 54546 of 56126 after. |
| **New Files Meet Thresholds** | PASS | Lowest new file 92.00% against 85%. |
| **Positive Flows** | PASS | Each exported function has a success case. |
| **Negative Flows** | PARTIAL | The cases for F1 to F3 exist now. No case uses an identifier that is not text (F4), and none records `failed` from an observation without a tool call (F5). |
| **Edge Cases** | PASS | PNG, viewport, path, and read-back boundaries. |
| **Error Handling** | PASS | Each documented code has a case. |
| **Concurrency** | PASS | Second-session lock cases and a refused append. |
| **State Transitions** | PASS | Every journal state is used. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.18% lines. Change: +0.00% lines. New/changed-code coverage: 97.31%. Disposition: PASS. Evidence: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`.

New/changed-code coverage is 578 of 594 lines over the six new files: 567 of 583 in the final full run, and 11 added lines in the remediation, all covered. The repository figure comes from that full run, because the gate of the remediation is a selection run. Pester measures no branch figure, so no branch threshold applies.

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
| **Pre-submission Review** | PASS | This document, the review of 2027-01-01T12-24, and `evidence/qa-gates/self-review.2027-01-01T12-14.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md`, `spec.md`, `user-story.md`. |
| **Read existing change plans** | PASS | `upstream-contract.2027-01-01T09-30.md` verifies the wave-0 contracts. |
| **Document the plan** | PASS | `plan.2026-12-30T20-19.md` with preflight clearance. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | Plain functions. |
| **Reusability** | PASS | Wave-0 helpers are reused. The F1 and F2 fixes reuse `Test-UxPenpotScope`. |
| **Extensibility** | PASS | Named parameters with defaults. |
| **Separation of concerns** | PASS | Decisions are separate from file access and process start. |
| **Fail fast and explicitly** | PARTIAL | F4 and F5: an observation with an unusable identifier, or without a tool call, is accepted. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Four modules and two entry scripts. |
| **At or below the 800-line hard limit** | PASS | Largest production file 484 lines; largest test file 483 lines; `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | PASS | Explicit export lists. |
| **No circular dependencies** | PASS | Adapter, journal, observation, capture, common. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Names match the specification. |
| **Docs/docstrings** | PASS | Comment-based help on each function. |
| **Comment why, not what** | PASS | Comments state reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `remediation-gate.F1-F3.2027-01-01T13-07.md`: 1197 files, 0 changed. |
| **2. Linting** | PASS | Same artifact: 1189 files, 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `pester.2027-01-01T12-12.md` and the remediation gate: 0 failures. |
| **Full toolchain loop** | PASS | One clean final pass, then one clean remediation gate at `c4ae27bc5`. The one later commit changes only the feature folder. |
| **Explicit reporting** | PASS | Command and exit code in each artifact. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and `local-final-qc.2027-01-01T12-12.md`. |
| **Design choices explained** | PASS | `spec.md`, Contract Changes. |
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
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; four justified suppressions. |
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

Per-file line coverage of the new PowerShell files. The adapter and the journal come from the remediation gate; the other four files are unchanged since the final full run:

| File | Lines covered | Line coverage | Verdict |
|---|---|---|---|
| `Invoke-UxEvidenceCapture.ps1` | 34 of 34 | 100.00% | PASS |
| `Invoke-UxPenpotAdapter.ps1` | 100 of 100 | 100.00% | PASS |
| `UxChromeResolution.psm1` | 44 of 46 | 95.65% | PASS |
| `UxEvidenceCapture.psm1` | 148 of 150 | 98.67% | PASS |
| `UxPenpotJournal.psm1` | 138 of 150 | 92.00% | PASS |
| `UxPenpotObservation.psm1` | 114 of 114 | 100.00% | PASS |

### Requirement Test Inventory

The reviewer compared rows R-001 to R-120 and PF-001 to PF-027 with the test files. Each named test exists and asserts its requirement. The `NO-TEST:` reasons of R-084, R-089, and R-090 hold: neither `package.json` is in the diff, the upstream-contract evidence exists, and the figures are in the table above. The remediation adds cases and removes none. The inventory has no row for the behavior in F4 and F5.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 36645 passed, 0 failed, 19 skipped, 581 s | PASS |
| Final full Pester run | 37129 passed, 0 failed, 19 skipped, 620 s | PASS |
| Remediation gate, Pester selection | 588 passed, 0 failed | PASS |
| Final pytest run | 17814 passed, 0 failed, 7 skipped | PASS |
| Final extension Jest run | 7795 passed, 0 failed, 1 skipped | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | PoshQC format | 1197 files, 0 changed | PASS |
| PSScriptAnalyzer | repository settings | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contracts | pytest and extension Jest | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Quality tiers | `check_quality_tiers` | OK | PASS |

These results were read from the gate artifacts and not re-run, except the tier check, the mirror comparison, and the evidence-location check, which the reviewer ran.

---

## CI Cross-check

CI is `integration_only` for this child, so no CI run exists for this head. Every row is a local claim to compare with the integration branch CI after the merge. The full test figures were measured at `ad09b6c63`. The remediation gate covers the later production change, and the orchestrator repeats the full suites on this head. The repeated result was not available to this review. No Python file changed, so the Python total (`Enforce Python coverage thresholds`) has no local claim.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | 5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47 | remediation-gate.F1-F3.2027-01-01T13-07.md |
| poshqc / PowerShell QC | pass | 97.18% line repository; 37129 passed, 0 failed | 5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47 | pester.2027-01-01T12-12.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 17814 passed, 0 failed | 5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47 | pytest.2027-01-01T12-12.md |
| drm-harness Extension Tests | pass | 7795 passed, 0 failed | 5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47 | jest-extension.2027-01-01T12-12.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- **Blocking F4:** `Test-UxPenpotScope` accepts an identifier that is an empty list.
- **Blocking F5:** `record -State failed` accepts an observation without a tool call.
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
- `.dev/active/1329-ux-visual-evidence-and-design-tools/`: spec, story, plan, and evidence.

---

## 10. Compliance Verdict

### Overall Status: PARTIALLY COMPLIANT

Coverage verdicts: PowerShell PASS. The PARTIAL results all come from F4 and F5.

### Policy-by-Policy Summary

- PARTIAL General code change policy (F4, F5)
- PARTIAL General unit test policy (negative cases)
- PASS PowerShell code change and unit test policy

### Recommendation

**Remediation required** before the merge, on the full path, because the prior cycle was light. See `remediation-inputs.2027-01-01T13-13.md`.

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
git diff --name-only ad09b6c63..HEAD
git diff 3ac73225f..HEAD -- .claude tests
# Mirror parity
diff -r .claude/lib/ux-evidence extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence
# Evidence locations
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
# Reviewer reproductions, in a scratch directory with synthetic observations
pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -Action <action> ...
# Read from executor evidence, not re-run
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
