# Policy Compliance Audit: CI tool install fails without PSGallery (Issue #1368)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full audit, second review (after the CI run on the pull request)
**Code Under Test:** merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` of `origin/main` and reviewed head `c4608c649995fadc1c808287c071698f17b98462` of `bug/ci-tool-install-fails-without-psgallery-1368` (pull request #1379); 37 changed files.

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

Format, lint, tests, and coverage evidence is clean, locally and in CI. The reviewer found no code defect and no blocking finding. The one blocking finding of the first review (`modified-workflow-needs-green-run`, `awaiting_ci`) is resolved by CI run 53250003215. No file outside the feature folder changed after the first review.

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

None. The caller requested the full skill contract for the whole branch. The statement that no code changed since the first review was checked with `git log` and does not narrow the scope. The stated format and analyze route selects a tool and does not narrow the scope.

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
| **1. Formatting** | PASS | CI job `poshqc / PowerShell QC static` (run 53250003215) formatted the repository and passed its clean-tree check. Locally, MCP `run_poshqc_format` returned ok on the four folders that hold every changed PowerShell file. |
| **2. Linting** | PASS | The same CI job printed `PSScriptAnalyzer passed: no findings` for the repository. Locally, MCP `run_poshqc_analyze` returned ok on the same folders; it prints no finding count. |
| **3. Type checking** | N/A | PowerShell and YAML. |
| **4. Testing** | PASS | Full Pester gate, 0 failures; contract checks: 116 pytest and 128 Jest tests passed. |
| **Full toolchain loop** | PASS | P3-T1 to P3-T3 ran with no failure and no rewrite; CI run 53250003215 passed every stage. |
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
| **modified-workflow-needs-green-run** | PASS | Predecessor-head condition. CI run 53250003215 (`pull_request`, head `bce1c8b9579149ea3406b7d27de48d70ef1e9d92`) concluded success, and its jobs `harness-self-test / powershell-reference` and `powershell-copy` ran the changed `harness-powershell.yml` with success. (1) The run head is an ancestor of the branch head and contains `ebc11abdf`, the latest commit that changes a path outside the feature folder. (2) `git log` from the run head to HEAD, excluding the feature folder, returns no commit. (3) The orchestrator S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE. Run 53251543902 on the current head succeeded with a docs-only change scope and skipped `harness-self-test`, so it is not the evidence for this rule. |
| **Mirror parity** | PASS | `cmp` of the root and bundle `PoshQC.psm1`. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is removed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest change. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; no project is added, and the recorded quality-tiers contract test passed. |
| **Requirement test inventory** | PASS | All rows checked; see the feature audit. |
| **Suppressions** | PASS | Four justified `PSAvoidOverwritingBuiltInCmdlets` attributes on test stubs only. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | Section 2.5. |
| **Global state** | PASS | Only `$global:LASTEXITCODE` is written, which is the subject of the defect. |
| **Error handling** | PASS | Each added catch keeps the error text, in a warning or in the thrown message. |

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
| Pester, full (local) | 39148 passed, 0 failed, 13 disabled, 374 s | PASS |
| Pester, CI merged line coverage | 55316 of 56840 lines (97.32%), run 53250003215 | PASS |
| pytest, contract selection | 116 passed | PASS |
| Jest, push-down selection | 128 passed | PASS |

The reviewer read these results from the existing artifacts and CI job logs and did not run a suite.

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

The reviewer checked each row against `gh run view` and the job logs. The run head `bce1c8b9579149ea3406b7d27de48d70ef1e9d92` differs from the branch head `c4608c649995fadc1c808287c071698f17b98462` only by files in the feature folder. The integration lane runs in CI only.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | no analyzer findings; clean tree after format; leak scan 1081 files, 0 failures | bce1c8b9579149ea3406b7d27de48d70ef1e9d92 | job 164904964060 |
| poshqc / PowerShell QC (shards 1 to 6 and aggregate) | pass | 97.32% merged line coverage | bce1c8b9579149ea3406b7d27de48d70ef1e9d92 | run 53250003215; aggregate job 164907076880 |
| poshqc / PowerShell QC integration lane | pass | 123 passed, 0 failed, 6 skipped | bce1c8b9579149ea3406b7d27de48d70ef1e9d92 | job 164904964096 |
| harness-self-test / powershell-reference | pass | 2 passed, 0 failed | bce1c8b9579149ea3406b7d27de48d70ef1e9d92 | job 164905358616 |
| harness-self-test / powershell-copy | pass | 2 passed, 0 failed | bce1c8b9579149ea3406b7d27de48d70ef1e9d92 | job 164905358657 |
| CI Required Gate | pass | docs-only change scope | c4608c649995fadc1c808287c071698f17b98462 | run 53251543902 |

The logs of these PowerShell jobs contain no `PSGallery not found` line and no warning from the new registration, trust, or install paths. The runners had PSGallery registered, so CI shows no regression and does not prove the fix for a runner without it.

---

## 8. Gaps and Exceptions

### Identified Gaps
- The missing-gallery path on a Windows runner is not verified; no run exercised it. The fail-before and pass-after unit runs are the proof of the fix. The pull request body states this.
- The pull request body still describes AC-17, AC-18, and the CI run as pending. This is non-blocking; update the body before merge.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** The diff adds two test files and changes no existing test.

---

## 9. Summary of Changes

`Install-PoshQCTool` (root and bundle copy) guards the registration, lets the post-install version check decide, and restores the entry exit code. The `harness-powershell.yml` install step registers PSGallery when absent, treats trust and install errors as warnings, verifies both versions, and then sets the exit code to 0.

---

## 10. Compliance Verdict

### Overall Status: PASS

No blocking finding. Coverage verdicts: PowerShell coverage PASS; no other coverage language has a changed file.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy

### Recommendation

**Go for merge after the S9 CI green gate on the final head. Review verdict: PASS.**

---

## Appendix A: Test Inventory

- `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1`: IG01 to IG08
- `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1`: WF01 to WF14

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git log, git diff, git ls-remote, git merge-base --is-ancestor
gh run list, gh run view 53250003215 and 53251543902, gh pr view 1379, gh pr checks 1379
gh api --allow-escape-sequences repos/drmoisan/drm-harness/actions/jobs/<job id>/logs
cmp <root PoshQC.psm1> <bundle PoshQC.psm1>
pwsh -NoProfile -Command "@(Get-Content -LiteralPath <path>).Count"
env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_evidence_locations --root <worktree>
# Read from the gate artifacts, not re-run
mcp run_poshqc_format, run_poshqc_analyze
the launcher Pester suite
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
