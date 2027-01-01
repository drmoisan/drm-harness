# Policy Compliance Audit: Preimplementation gate fires on other repositories (Issue #1292)

---

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `7f04459d66987d1e48fb9f80eb36f66c4259aced` of `main` and reviewed head `1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393` (PR #1362); 24 files in the diff are outside `.dev/`, summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 18 files (6 production, 6 bundle copies, 6 test) | 36476 tests | 36453 pass, 0 fail, 23 not run | 97.23% lines | 97.15% lines | 95.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are two JSON pack manifests, four copies of one Markdown brief, and feature records.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/baseline/ci-baseline.pester.2027-01-01T08-46.md`
- PowerShell post-change coverage artifact: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/qa-gates/final-qc-pester.2027-01-01T10-39.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds an allow exit for `git -C <path> add|commit` commands aimed at another repository, and stops the staging pattern from matching `git commit-tree` and `git commit-graph`. Both gate surfaces and both bundles carry the change. No policy requirement is FAIL or PARTIAL.

The additional fail-closed requirement was assessed adversarially. The reviewer evaluated 46 command forms with the real predicate and real git reads. One residual class was confirmed: when the host exposes this repository under a second path that git does not resolve (confirmed with a Linux bind mount), the predicate returns true. It is a Minor, non-blocking finding in the code review, because it needs a host-level alias and the gate is a documented policy-level control. No command text form was found that runs a second command in this repository.

CI on the reviewed head had not completed when this audit was written. No result is claimed for a pending check.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (`.claude/hooks` and `.codex/hooks` are tier T3; the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller required the full workflow for the branch and added one requirement.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/`. A scan of the added lines for home-directory paths returned no match.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row registers its own mocks; the rows that change shared state (F12, G16) restore it in `finally`. |
| **Isolation** | PASS | One condition or decision path per row. |
| **Fast Execution** | PASS | No process start, wait, or disk write. |
| **Determinism** | PASS | The listing, common-directory, and checkpoint seams are mocked; no clock or random value is read. |
| **Readability & Maintainability** | PASS | Row identifiers equal those of the plan inventory; file help defines the placeholders. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/ci-baseline.pester.2027-01-01T08-46.md`, CI run 53113133626 at the merge base. |
| **No Coverage Regression** | PASS | No changed line of a modified file is missed. The baseline source is `ci-merge-base`, so the repository figure is compared CI against CI at S9. |
| **Changed Files Meet Thresholds** | PASS | Four modified files, 96.74% to 100%, against 85%. |
| **New Code Coverage** | PASS | New sibling 95.00% (38 of 40 lines) on each surface. Lines 43 and 44 are the body of the git wrapper. |
| **Positive Flows** | PASS | F1, F2, F27, F29, F30, F32, F35, A1, G1, G2, G3, G13. |
| **Negative Flows** | PASS | One or more rows for each of the five conditions, with exact listing and common-directory call counts. |
| **Edge Cases** | PASS | Case variants, trailing slash, prunable root, sibling prefix, two selectors, shell-divergent text. |
| **Error Handling** | PASS | F12 to F15, S2 to S4, G10, G11, G16, G17. |
| **Concurrency** | N/A | One synchronous process. |
| **State Transitions** | PASS | The helper flag is covered by H2 and H3. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.15% lines. Change: -0.08% lines. New/changed-code coverage: 95.00%. Disposition: PASS. Evidence: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/qa-gates/coverage-comparison.2027-01-01T10-42.md`.

The baseline is a CI figure and the post-change figure is a local one. Under the baseline rule of the review workflow, a local figure below the CI figure is not a finding, and the drop is judged CI against CI at S9. Pester measures line and command coverage only, so no branch figure applies. The bundle copies are byte-identical to the measured files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | `-Because` carries the resolved command text. |
| **Arrange-Act-Assert Pattern** | PASS | Followed; short rows use one shared act-and-assert helper. |
| **Document Intent** | PASS | File help states scope, seams, and which rows fail before the fix. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. The git wrapper is never run. |
| **Use Mocks/Stubs** | PASS | Only the wrapper and read seams are replaced; git is not mocked directly. |
| **Environment Stability** | PASS | Synthetic POSIX paths; `Invoke-PoshQCLeakScan` reports 0 failures. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document and `evidence/qa-gates/self-review.2027-01-01T10-45.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md`. |
| **Read existing change plans** | PASS | The executed plan supersedes `plan.2026-12-30T19-34.md` and names it. |
| **Document the plan** | PASS | `plan.2027-01-01T02-27.md`, no unchecked task. The addition required by the execution delegation is recorded in `evidence/other/executor-noted-addition.2027-01-01T09-07.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One predicate with five ordered conditions and one exit line in each gate. |
| **Reusability** | PASS | The existing target, operand, porcelain, and containment functions are reused. |
| **Extensibility** | PASS | `-SessionRoot` is optional with a default. |
| **Separation of concerns** | PASS | Conditions 1 to 3 are text only; the git call is behind one wrapper and one seam. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The predicate has its own sibling file. |
| **At or below the 800-line hard limit** | PASS | Logical lines of hook files: 504, 449, 162 (Claude) and 500, 498, 162 (Codex); tests 109 to 401. No file reaches the 700-line advisory tier. |
| **Public vs internal** | PASS | No existing signature changed. |
| **No circular dependencies** | PASS | The sibling dot-sources nothing. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Test-OrchestrationGateForeignRepositoryCommand` and two `Get`/`Invoke` helpers. |
| **Docs/docstrings** | PASS | Comment help on each function; the outdated comment on pattern index 0 is corrected. |
| **Comment why, not what** | PASS | The segment-pattern comment states the reason for each restriction. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static.powershell.2027-01-01T10-28.md`: no file changed. |
| **2. Linting** | PASS | Same artifact: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | `final-qc-pester` full run, 0 failures; `final-qc-contracts`, 72 passed. No Python file changed, so no full pytest run was required. |
| **Full toolchain loop** | PASS | One clean pass without a restart. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with a descriptive subject. |
| **Design choices explained** | PASS | `spec.md`, sections Root Cause Analysis and Proposed Fix. |
| **Update supporting documents** | PASS | The `execution-environment` brief, four byte-identical copies. |
| **Provide next steps** | PASS | `spec.md`, Rollout & Follow-up. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer check: the new sibling has one SHA256 value in four locations; both gates and both `-epic-scope.ps1` files equal their bundle copies. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | No entry is required. The change corrects two false denials: commands aimed at another repository, and a command that changes neither index nor worktree. No evidence, plan task, or review step for this repository is removed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | `quality-tiers.yml` covers both hook folders (T3); the branch adds no project. |
| **Requirement Test Inventory** | PASS | R-001 to R-071 verified in section 5. |
| **Fail-closed requirement of the caller** | PASS | Section 5, adversarial assessment; one Minor residual is recorded in the code review. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression in production code. |
| **Advanced functions** | PASS | `CmdletBinding` on the three new functions. |
| **Parameter validation** | PASS | Typed mandatory parameters. |
| **Avoid global state** | PASS | None added. The listing seam is called directly so that the recorded listing-failure state is not changed. |
| **Design seams** | PASS | Wrapper `Invoke-OrchestrationGateForeignGitExe -GitArgs`, one array parameter. |
| **Error handling** | PASS | Each failure returns false or null with a debug line, and the gate keeps its earlier decision. |
| **Approved verbs** | PASS | `Invoke`, `Get`, `Test`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v5 or later** | PASS | Pester 6. |
| **Use PoshQC Configuration** | PASS | All runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Gate decisions and deny reasons are asserted; call counts are asserted only where the spec limits process starts. |
| **Organization** | PASS | `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`. |
| **File Naming** | PASS | All end in `.Tests.ps1`; the shared helper is a `.Helpers.ps1` file. |

---

## 5. Test Coverage Detail

### Changed production files

| File | Line coverage | Lines not covered | Status |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` (new) | 95.00% (38 of 40) | 43, 44 | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1` (new) | 95.00% (38 of 40) | 43, 44 | PASS |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.74% (178 of 184) | 154, 475, 499 to 501, 504; none changed | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100% (189 of 189) | none | PASS |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | 98.03% (149 of 152) | 142 to 144; none changed | PASS |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | 98.14% (158 of 161) | 125 to 127; none changed | PASS |

Read by the reviewer from `artifacts/pester/powershell-coverage.xml` of the final full run.

### Requirement Test Inventory

The plan holds 71 rows: 67 `TEST:` rows and 4 `NO-TEST:` rows. The reviewer found every F, S, H, A, G, and C row in the JUnit report of the final run on both surfaces, with equal case counts and no failure or skip, and read the assertions of the Claude suites. The Codex predicate suite differs from the Claude one in 12 lines. The parity and existing-suite rows passed in the same report; the pytest rows are evidenced by `final-qc-contracts.2027-01-01T10-41.md`.

| Row | Verification | Result |
|---|---|---|
| R-039 | The reason holds: the body is one git call and S1 asserts its arguments. The reviewer ran the real wrapper in a scratch probe. | PASS |
| R-052 | The generator `--check` exit code 0 is recorded. | PASS |
| R-064 | Coverage is measured by the gate run; figures above. | PASS |
| R-065 | `fail-before.2027-01-01T09-48.md` records twelve expected failures, six on each surface. | PASS |

### Adversarial assessment of the fail-closed requirement

The reviewer loaded the real Claude gate functions, used the worktree as session root, and evaluated the predicate against real scratch repositories and the real worktree listing. The Codex sibling is byte-identical.

| Class | Forms evaluated | Result |
|---|---|---|
| Another spelling of this repository | symlink; directory whose `.git` file points at this git directory; doubled slashes; `/proc/self/cwd`; main checkout; sibling worktree | not foreign, decision unchanged |
| Hidden second command, POSIX reading | comment that hides a line feed; ANSI-C quote; backslash quote; process substitution; here-string; background; pipe | not foreign |
| Hidden second command, PowerShell reading | here-string; block comment; backtick in double quotes; trailing backslash at a line end | not foreign |
| Unusual separators | vertical tab, U+0085, U+2028, full-width semicolon; doubled double quotes | foreign, and correct: bash made one git call and the PowerShell parser read one statement for each |
| Command word and option forms | `git.exe`, quoted `git`, upper case, attached `-C`, `time`, `!`, leading comment | not foreign |
| Foreign repository with `core.worktree` set to this worktree | `add` of a tracked file | foreign; the command writes only the other repository's index, so this repository's index, references, and worktree are not changed |
| Session file read by a foreign command | `commit -F`, `--pathspec-from-file` | foreign; read only |
| Bind mount of the session repository at a second path | `add` through the mount | **foreign**, although it is the same repository; Minor finding in the code review |
| Changed staging pattern | 15 forms, including `commit-tree` chained, piped, wrapped, and with a substitution that stages a file | the only commands no longer matched continue `add` or `commit` with a hyphen; every form that also stages or commits is still classified |

`git commit-tree` followed by `git update-ref` is the residual that the spec, the sibling help, and the brief document.

A planned end-to-end comparison of the base gate and the branch gate was refused by the session's own preimplementation gate and was not run another way. The base decision for these commands therefore rests on the source, on `fail-before.2027-01-01T09-48.md`, and on the deny rows that pass before the fix.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline Pester (CI, merge base) | 36193 passed, 0 failed | PASS |
| Final full Pester run | 36476 tests, 36453 passed, 0 failed, 589 s | PASS |
| Final pytest contract selection | 72 passed, 0 failed | PASS |
| New gate suites before the fix | 70 tests, 12 failed, expected | PASS |
| Cases named for issue #1292 after the fix | 297, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | repository settings, 18 changed files and repository-wide | 0 files changed | PASS |
| PSScriptAnalyzer | repository settings, 18 changed files and repository-wide | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| pytest contract selection | launcher `pytest` suite, six files | exit 0 | PASS |
| Generator drift | `Invoke-HarnessGeneration.ps1 -Check` and the Codex variant generator `--check` | no drift | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |

---

## CI Cross-check

Each row is a local claim to be compared with CI at the head below. None is a CI result, because these checks were pending when the audit was written. No Python file changed; the Python row states the contract selection only, and the repository-wide Python figure is taken from CI.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files reformatted | 1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393 | final-qc-static.powershell.2027-01-01T10-28.md |
| poshqc / PowerShell QC | pass | 97.15% line repository; new sibling 95.00%; 36453 passed, 0 failed | 1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393 | final-qc-pester.2027-01-01T10-39.md |
| poshqc / PowerShell hook suites (Linux) | pass | 297 cases named for #1292, 0 failed, on a Linux host | 1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393 | final-qc-pester.2027-01-01T10-39.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 72 contract tests passed, 0 failed; no Python file changed | 1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393 | final-qc-contracts.2027-01-01T10-41.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI has not completed on the reviewed head. Not blocking for this review; the S9 CI green gate remains required before merge.
- A second host path for this repository that git does not resolve is accepted as foreign (Minor, code review).
- The common-directory comparison on Windows is not verified for a substituted drive or a junction. An 8.3 spelling contains a tilde and is rejected by condition 3.
- The final Pester evidence records 36472 tests and 19 skipped; the JUnit report holds 36476 and 23. The passed and failed counts agree. Not blocking.
- `git diff --check` reports trailing whitespace in baseline evidence files (empty field values). Not blocking.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

- `enforce-orchestration-preimplementation-gate-foreign.ps1`: new, four byte-identical copies.
- `enforce-orchestration-preimplementation-gate.ps1`, Claude and Codex, and bundle copies: pattern boundary, one exit line, one comment.
- `enforce-orchestration-preimplementation-gate-epic-scope.ps1`, Claude and Codex, and bundle copies: one guarded dot-source.
- Two `pack-manifests/core.json` files: one entry each.
- `execution-environment` brief: four copies.
- Test helper `EpicStateIsolation.Baseline.Helpers.ps1` and five new Pester suites.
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

- `enforce-orchestration-preimplementation-gate-foreign.Tests.ps1`: new, Claude and Codex
- `enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1`: new, Claude
- `enforce-orchestration-preimplementation-gate-foreign-repository.Tests.ps1`: new, Codex
- `enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1`: new
- `EpicStateIsolation.Baseline.Helpers.ps1`: two mocks and one flag added

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 7f04459d66987d1e48fb9f80eb36f66c4259aced..1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# CI state
gh pr checks 1362
# Reviewer checks: SHA256 and byte comparison of copies, logical line counts, coverage XML and JUnit parsing,
# predicate probe against scratch repositories, shell-reading probe with a stub git function in bash and
# the PowerShell parser, and a bind-mount probe of a scratch clone in a user namespace
# Read from executor evidence, not re-run: format, lint, leak scan, generator checks, full Pester, contract pytest
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
