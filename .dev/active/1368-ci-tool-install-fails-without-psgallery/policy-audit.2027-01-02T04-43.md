# Policy Compliance Audit: CI tool install fails without PSGallery (Issue #1368)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full audit, initial review
**Code Under Test:** merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` of `origin/main` and reviewed head `69268597486a01efa37abf88c97fe80b803ed18f` of `bug/ci-tool-install-fails-without-psgallery-1368` (no pull request yet); 32 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 1 production module and its bundle copy; 2 new test files | 39161 tests | 39148 pass, 0 fail, 13 disabled | 97.24% lines | 97.24% lines | 100.00% of the changed executable lines |

Python, TypeScript, Bash, and C# have no changed files. The other changed files are one workflow YAML file and Markdown and JSON files below the feature folder.

- PowerShell baseline coverage artifact: `.dev/active/1368-ci-tool-install-fails-without-psgallery/evidence/baseline/pester-local.2027-01-02T04-10.md`
- PowerShell post-change coverage artifact: `.dev/active/1368-ci-tool-install-fails-without-psgallery/evidence/qa-gates/final-qc.pester.2027-01-02T04-38.md`
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch makes `Install-PoshQCTool` and the inline install step of `harness-powershell.yml` succeed on a runner that starts without a registered PSGallery, when the required modules are present after the install, and fail by module name when they are not.

Format, lint, tests, and coverage evidence is clean. The reviewer found no code defect. One finding blocks: the branch changes a workflow file and no workflow run exists for the head (`modified-workflow-needs-green-run`, remediability `awaiting_ci`).

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/ci-workflows.md` for the content of the changed step
- N/A Python, TypeScript, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full skill contract for the whole branch. The caller's statement of the format and analyze route (PoshQC MCP tools) selects a tool and does not narrow the review scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` on the worktree exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own seams or mocks. |
| **Isolation** | PASS | One behavior per case (IG01 to IG08, WF01 to WF14). |
| **Fast Execution** | PASS | No process, network call, or wait in either new file. |
| **Determinism** | PASS | `$global:LASTEXITCODE` is saved and restored in each case; no clock or random value. |
| **Readability & Maintainability** | PASS | Descriptive case names and file help blocks. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Local fallback baseline; reason `CI_BASELINE_UNAVAILABLE`. |
| **No Coverage Regression** | PASS | Repository 97.24% to 97.24%; `PoshQC.psm1` 88.52% to 89.55%. |
| **Changed Files Meet Thresholds** | PASS | `PoshQC.psm1`: 60 of 67 lines (89.55%). |
| **New Code Coverage** | PASS | No new production file; every changed executable line is hit. |
| **Comprehensive Coverage** | PASS | Success, failure, and warning paths of both rules. |
| **Positive Flows** | PASS | IG01 to IG05, WF02, WF03, WF13. |
| **Negative Flows** | PASS | IG06 to IG08, WF08 to WF11, WF14. |
| **Edge Cases** | PASS | Unset and non-zero entry exit code; exact pinned, older, newer, and next-major versions. |
| **Error Handling** | PASS | Thrown registration, trust change, and install. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.24% lines -> Post-change: 97.24% lines. Change: +0.00% lines. New/changed-code coverage: 100.00% of changed executable lines. Disposition: PASS. Evidence: `.dev/active/1368-ci-tool-install-fails-without-psgallery/evidence/baseline/pester-local.2027-01-02T04-10.md` and `.dev/active/1368-ci-tool-install-fails-without-psgallery/evidence/qa-gates/final-qc.pester.2027-01-02T04-38.md`. Branch coverage does not apply to PowerShell.

The reviewer read `artifacts/pester/powershell-coverage.xml` (55272 of 56840 lines; `scripts/powershell/PoshQC/PoshQC.psm1` 60 of 67, missed lines 20 to 25 and 155) and `artifacts/pester/pester-junit.xml` (39161 tests, 0 failures, 0 errors). These match the recorded figures. The bundle copy of the module is byte-identical to the measured root copy (`cmp`); the coverage population configuration is unchanged by this branch. The workflow step text is YAML and has no line coverage; WF01 to WF14 execute it.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | `-Because` text and expected-message assertions. |
| **Arrange-Act-Assert Pattern** | PASS | The cases keep this order. |
| **Document Intent** | PASS | Each suite has a description block. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | PowerShellGet commands and `Get-Module` are stubbed or mocked. |
| **Use Mocks/Stubs** | PASS | Seams for the module; function stubs and mocks for the step. |
| **Environment Stability** | PASS | No temporary file and no environment variable written. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | Research file in the feature folder. |
| **Document the plan** | PASS | `plan.2027-01-01T14-28.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | No retry or extra existence check; the version check decides. |
| **Reusability** | PASS | The existing version predicate is reused. |
| **Extensibility** | PASS | Signature and seams are unchanged. |
| **Separation of concerns** | PASS | Effects stay behind the existing seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The edit stays within `Install-PoshQCTool`. |
| **At or below the 800-line hard limit** | PASS | Logical lines: 192, 192, 161, 204. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No export change. |
| **No circular dependencies** | PASS | No import change. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `$entryExitCode`, `$installError`. |
| **Docs/docstrings** | PASS | The function help remains accurate. |
| **Comment why, not what** | PASS | Both added comments give the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | MCP `run_poshqc_format` returned ok on the four folders that hold every changed PowerShell file; tree unchanged. The merge-base repository-wide run reported 0 rewritten files. |
| **2. Linting** | PASS | MCP `run_poshqc_analyze` returned ok on the same folders; no finding count is printed. The merge-base repository-wide run reported 0 findings. |
| **3. Type checking** | N/A | PowerShell and YAML. |
| **4. Testing** | PASS | Full Pester gate, 0 failures; contract checks: 116 pytest and 128 Jest tests passed. |
| **Full toolchain loop** | PASS | P3-T1 to P3-T3 ran with no failure and no rewrite. |
| **Explicit reporting** | PASS | Each gate has an artifact with command and exit code. |

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **A missing module always fails** | PASS | IG06 to IG08, WF08 to WF11, WF14. |
| **An install error with the module present is reported** | PASS | IG05, WF06, WF07. |
| **Design choices explained** | PASS | `spec.md`. |
| **Update supporting documents** | PASS | No statement became false. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **modified-workflow-needs-green-run** | FAIL | Blocking, `awaiting_ci`. `.github/workflows/harness-powershell.yml` is modified. The head is pushed, no pull request exists, and `gh run list` for the branch returned no run. |
| **Mirror parity** | PASS | `cmp` of the root and bundle `PoshQC.psm1`. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is removed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest change. |
| **Tier classification** | PASS | No project or module is added; the recorded quality-tiers contract test passed. |
| **Requirement test inventory** | PASS | All rows checked; see the feature audit. |
| **Suppressions** | PASS | Four justified `PSAvoidOverwritingBuiltInCmdlets` attributes on test stubs only. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | Section 2.5. |
| **Global state** | PASS | Only `$global:LASTEXITCODE` is written, which is the subject of the defect. |
| **Error handling** | PASS | Each catch logs a warning with the error text, except the unchanged earlier catches. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/powershell/PoshQC/` and `tests/scripts/workflows/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Status |
|---|---|---|
| `scripts/powershell/PoshQC/PoshQC.psm1` (modified) | 89.55% (60 of 67) | PASS |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` (modified) | Byte-identical to the root copy | PASS |

**Not covered:** lines 20 to 25 (default seam script blocks) and line 155 (outside the edited function). The baseline missed the same statements.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 39148 passed, 0 failed, 13 disabled, 374 s | PASS |
| pytest, contract selection | 116 passed | PASS |
| Jest, push-down selection | 128 passed | PASS |

The reviewer read these results from the existing artifacts and did not run a suite.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format | MCP `run_poshqc_format` | ok; tree unchanged | PASS |
| PowerShell analyze | MCP `run_poshqc_analyze` | ok; no count printed | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Evidence locations | `validate_evidence_locations.py` | exit 0 | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run of the head exists. The head column is the branch head from `git log`; the commits after the fix commit `ebc11abdf` change only the feature folder.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | ok flag; no count printed | 69268597486a01efa37abf88c97fe80b803ed18f | final-qc.powershell-static.2027-01-02T04-31.md |
| poshqc / PowerShell QC | pass | 97.24% line, 0 failed (integration and golden lanes excluded) | 69268597486a01efa37abf88c97fe80b803ed18f | final-qc.pester.2027-01-02T04-38.md |
| Contract selection (pytest and push-down Jest) | pass | 116 and 128 passed | 69268597486a01efa37abf88c97fe80b803ed18f | final-qc.contract-checks.2027-01-02T04-31.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- No workflow run for the head (the blocking finding above).
- The missing-gallery path on a Windows runner is not verifiable locally, and an ordinary green run does not exercise it. The spec and plan state this; the pull request must state it.
- The repository-wide format and analyze were not repeated at final QC; CI job `poshqc / PowerShell QC static` is that check.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The diff adds two test files and changes no existing test.

---

## 9. Summary of Changes

`Install-PoshQCTool` (root and bundle copy) guards the registration, lets the post-install version check decide, and restores the entry exit code. The `harness-powershell.yml` install step registers PSGallery when absent, treats trust and install errors as warnings, verifies both versions, and then sets the exit code to 0.

---

## 10. Compliance Verdict

### Overall Status: PENDING CI

One blocking finding, `awaiting_ci`. Coverage verdicts: PowerShell coverage PASS; no other coverage language has a changed file.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy

### Recommendation

**Open the pull request and wait for its CI run. No code change is required by this review. Review verdict: AWAITING_CI.**

---

## Appendix A: Test Inventory

- `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1`: IG01 to IG08
- `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1`: WF01 to WF14

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git log, git diff, git ls-remote
gh run list --repo drmoisan/drm-harness --branch bug/ci-tool-install-fails-without-psgallery-1368
cmp <root PoshQC.psm1> <bundle PoshQC.psm1>
pwsh -NoProfile -File <scratchpad line-count script>
env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_evidence_locations --root <worktree>
# Read from the gate artifacts, not re-run
mcp run_poshqc_format, run_poshqc_analyze
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
