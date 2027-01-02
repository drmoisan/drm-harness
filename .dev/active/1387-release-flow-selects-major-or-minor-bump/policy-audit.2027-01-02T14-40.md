# Policy Compliance Audit: Release flow selects major or minor bump (Issue #1387)

---

**Audit Date:** 2027-01-02
**Audit Type:** Initial review, full branch diff
**Code Under Test:** merge base `0a82ff97b439391dd4c2aa725b8866e88d01c9db` of `origin/main` and reviewed head `6019fcd3593ac9e95b94cb29f16ab05a84ce8420`; 35 changed files, 9 of them outside the feature folder and its promoted record. No pull request exists yet.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 2 scripts, 4 test files | 39680 tests | 39667 pass, 0 fail, 13 skipped | 97.33% lines | 97.25% lines | 100.00% lines (5 of 5 lines with changed executable content) |

Python, TypeScript, C#, and Bash have no changed files. The other three files are `.vscode/tasks.json`, `README.md`, and `extensions/drm-harness/PUBLISHING.md`.

- PowerShell baseline coverage artifact: `.dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/baseline/ci-baseline.2027-01-02T14-06.md`
- PowerShell post-change coverage artifact: `.dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/qa-gates/pester.2027-01-02T14-33.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds an optional `-BumpLevel` (`patch`, `minor`, `major`; default `patch`) to `Invoke-FullRelease.ps1` and `Invoke-FullReleaseFlow.ps1`, offers it in two VS Code tasks, and documents the level and a recovery rule.

No blocking finding is open. All seven acceptance criteria are met. The code review lists one minor and three informational findings, none of which needs a correction before the merge.

This review read the full diff, the raw coverage and JUnit reports, the release scripts that run after the bump, and the publish workflows. It did not run a test suite, because the recorded reports are newer than the last change outside the feature folder. It ran no release script.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and GitHub Actions: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary file is in the branch diff, and the worktree was clean before this review.

---

## Rejected Scope Narrowing

None. The caller requested a review of the whole branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` exited 0 for the worktree.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case resets its call lists and mocks in `BeforeEach`. |
| **Isolation** | PASS | Each case checks one function, entry point, task, or document rule. |
| **Fast Execution** | PASS | Mocked seams and file reads only. |
| **Determinism** | PASS | The branch timestamp is checked by format, not by value. No wait or random value. |
| **Readability & Maintainability** | PASS | Case names state the level and the expected result. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run 53279076955, whose head is the merge base. |
| **No Coverage Regression** | PASS | `Invoke-FullRelease.ps1` 91.35% before and after; `Invoke-FullReleaseFlow.ps1` 94.37% before and after. The repository comparison is CI with CI at S9. |
| **Changed Files Meet Thresholds** | PASS | 91.35% (95 of 104) and 94.37% (134 of 142), read from the raw report; threshold 85%. |
| **New Code Coverage** | PASS | Both npm version calls, the child call, and both entry-point calls are covered. Line 56 of the flow script (the existing `RepoRoot` default) gained only a comma and has no recorded hit, before or after. |
| **Comprehensive Coverage** | PASS | 53 new cases in three suites. |
| **Positive Flows** | PASS | `patch`, `minor`, `major`, and an omitted level. |
| **Negative Flows** | PASS | `Major`, `MAJOR`, `premajor`, and the empty string, on both scripts and both functions. |
| **Edge Cases** | PASS | 2.0.6 to 3.0.0 with the real pin and version functions. |
| **Error Handling** | PASS | Refusals assert the validation error id and zero seam calls. |
| **Concurrency** | N/A | The scripts are sequential. |
| **State Transitions** | N/A | No stateful component. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.33% lines -> Post-change: 97.25% lines. Change: -0.08% lines. New/changed-code coverage: 100.00% of the lines with changed executable content. Disposition: PASS. Evidence: `.dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/baseline/ci-baseline.2027-01-02T14-06.md` and `.dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/qa-gates/pester.2027-01-02T14-33.md`. The baseline is a CI figure and the post-change figure is local, on Linux, so the difference is not a regression finding.

Raw reports read by this review: `artifacts/pester/powershell-coverage.xml` (55384 covered, 1567 missed lines) and `artifacts/pester/pester-junit.xml` (39680 tests, 0 failures, 13 skipped; the three new suites have 19, 19, and 15 cases, all passed). Both are newer than `8ebda1c38`, the last commit outside the feature folder.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Exact argument-list comparisons; the entry-point assertion carries a reason. |
| **Arrange-Act-Assert Pattern** | PASS | The cases keep this order. |
| **Document Intent** | PASS | Suite comments and case names. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | All git, gh, npm, and child-script seams are mocked. |
| **Use Mocks/Stubs** | PASS | The script files are called only with the token `no`. |
| **Environment Stability** | PASS | No temporary file. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md`, `spec.md`, and `user-story.md`. |
| **Read existing change plans** | PASS | Research file in the feature folder. |
| **Document the plan** | PASS | `plan.2027-01-02T08-44.md`; all tasks are checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One validated parameter; no new function. |
| **Reusability** | PASS | The flow passes the level to the existing script. |
| **Extensibility** | PASS | The parameter is optional and last, so existing callers keep working. |
| **Separation of concerns** | PASS | External calls stay behind the existing seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | New cases are in separate level suites. |
| **At or below the 800-line hard limit** | PASS | Scripts 377 and 468 lines; tests 203, 138, 124, and 439. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No new function. |
| **No circular dependencies** | PASS | No import was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `BumpLevel`, `ReleaseBumpLevel`. |
| **Docs/docstrings** | PASS | Help states the level, the default, an example, and the recovery rule. |
| **Comment why, not what** | PASS | The comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `.dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/qa-gates/powershell-static.2027-01-02T14-33.md`: 0 files rewritten. |
| **2. Linting** | PASS | Same artifact: 0 findings. No changed file is below a dot folder, so the Linux scan covers every changed PowerShell file. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester and full pytest, 0 failures. |
| **Full toolchain loop** | PASS | `phase-gate.P1.2027-01-02T14-15.md` and the final artifacts. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code; the restarts are explained. |

### 2.6 Summary and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **Design choices explained** | PASS | `spec.md` and the research file. |
| **Update supporting documents** | PASS | `README.md` and `PUBLISHING.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | None of the nine files has a bundle copy. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | The branch removes no gate, test, or evidence. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | `scripts/dev-tools` is T4; no new project. |
| **Requirement test inventory** | PASS | All 27 rows hold. For each `TEST:` row the named test exists and asserts the requirement; the two `NO-TEST:` reasons hold. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings. |
| **Parameter validation** | PASS | Case-sensitive `ValidateSet` on both scripts and both functions. |
| **Error handling** | PASS | Binding error before any call; exit code 1, not 2, in both `binding-exit-code` artifacts. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/dev-tools/` and `tests/scripts/workflows/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Status |
|---|---|---|
| `scripts/dev-tools/Invoke-FullRelease.ps1` | 91.35% (95 of 104) | PASS |
| `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | 94.37% (134 of 142) | PASS |

The uncovered lines exist in the base version also: the bodies of the executable seams, error branches, and the `RepoRoot` default.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full, local | 39667 passed, 0 failed, 13 skipped | PASS |
| pytest, full, local | 17696 passed, 0 failed, 7 skipped | PASS |
| Fail-before run of the script suites | 38 new or changed cases failed, 17 passed | PASS |
| Fail-before run of the contract suite | 13 failed, 2 passed as expected | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format, analyzer, leak scan | PoshQC runs | 0 findings, 0 failures | PASS |
| Secrets and host paths in the diff | search of added lines | 0 matches | PASS |

---

## CI Cross-check

No CI run exists for the reviewed head. The outcomes below come from local evidence and are to be compared at S9.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 6019fcd3593ac9e95b94cb29f16ab05a84ce8420 | powershell-static.2027-01-02T14-33.md |
| poshqc / PowerShell QC | pass | 97.25% line, 0 failed | 6019fcd3593ac9e95b94cb29f16ab05a84ce8420 | pester.2027-01-02T14-33.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 0 failed; no Python file changed | 6019fcd3593ac9e95b94cb29f16ab05a84ce8420 | pytest.2027-01-02T14-33.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- No CI run exists yet. The S9 CI green gate has to pass on the final head.
- The real `npm version major` was not run. The tests prove the arguments, and the later steps with a mocked version change.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** One existing assertion changed: the default child arguments now include `-BumpLevel patch`.

---

## 9. Summary of Changes

`-BumpLevel` on two scripts and their guarded functions; a pick list used by two tasks; a `### Full release flow` section in two documents; removal of publish options that no longer exist from `PUBLISHING.md`; three new test suites.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

Coverage verdicts: PowerShell coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy

### Recommendation

**Ready for a pull request. Merge after the S9 CI green gate passes on the final head.**

---

## Appendix A: Test Inventory

- `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1`: 19 cases (new)
- `tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1`: 19 cases (new)
- `tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1`: 15 cases (new)
- `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1`: one assertion changed

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by this review
git diff 0a82ff97b...HEAD
git ls-remote origin main refs/tags/v3.0.0 refs/tags/v3.1.0 refs/tags/mcp-server-v3.0.0 refs/tags/mcp-server-v3.1.0
poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Read from artifacts, not repeated
Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root .
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
