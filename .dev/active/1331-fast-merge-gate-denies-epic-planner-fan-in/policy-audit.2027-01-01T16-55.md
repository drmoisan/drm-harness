# Policy Compliance Audit: Planner fan-in route of the epic merge gate (Issue #1331)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full re-audit after remediation cycle 1
**Code Under Test:** merge base `49e2fdcf90266083dd0d7efd4d952909058ae284` of `main` and reviewed head `1d7f083ab1791e868259890d43c44d29dcb5d73c` (pull request #1363); 87 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 hook sources in 12 copies, 8 test files | 4398 tests (remediation gate); 36947 tests (last local full run) | 0 fail in both. CI on Windows: 37447 tests, 0 fail | 97.15% lines | 97.26% lines (CI), 97.16% lines (local full run) | 100% lines |

Python, TypeScript, C#, and Bash have no changed files. The other files are Markdown and JSON.

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed on the branch
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed on the branch
- PowerShell baseline coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md`
- PowerShell post-change coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/phase-gate.P1.2027-01-01T16-43.md` (per file) and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md` (repository)
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

Remediation cycle 1 corrected F1, F2, F3, A1, and A2. The reviewer confirmed this with the real gates of both runtimes. F4 is closed: every Windows PowerShell shard passes in CI at the reviewed head.

The audit result is not compliant because of one finding, N1. The planner route takes the branch of the target worktree from git's worktree list and never reads the branch that is checked out in the folder in which git will merge. In three states these differ, and the route then admits a merge into another branch. The merge base denied each of these commands in both runtimes. Each state is unusual, and one added check closes all three.

**Policy documents evaluated:**
- FAIL `.claude/rules/general-code-change.md` (an ambiguous state is not refused, N1)
- PARTIAL `.claude/rules/general-unit-test.md` (no row for the states of N1)
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`, confirmed by CI on Windows
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller asked for the whole branch diff and every language with changed files.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py` exited 0 at the reviewed head. All evidence is under `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row builds its own in-memory layout. |
| **Isolation** | PASS | Decision table, seam, gate wiring, parity, and wording have separate suites. |
| **Fast Execution** | PASS | All rows run in memory. |
| **Determinism** | PASS | The reader paths are composed as text, so the rows no longer depend on the host separator or on an existing drive. All rows pass on Windows and on Linux in CI. |
| **Readability & Maintainability** | PASS | Row ids state the stage and the condition. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` |
| **No Coverage Regression** | PASS | No changed line is uncovered. |
| **New Code Coverage** | PASS | Helper: 117 of 117 lines in both copies. |
| **Comprehensive Coverage** | PARTIAL | 212 decision rows run in both runtimes. None covers a target folder whose checked-out branch differs from the listed branch (N1). |
| **Positive Flows** | PASS | Rows with the prefix `ADMIT-`, `INCIDENT-ADMIT`, and `GATE-DRIVE-ROOT`. |
| **Negative Flows** | PASS | Rows with the prefixes `K1-` to `K8-`, `O2-` to `O5-`, and `T-`. |
| **Edge Cases** | PARTIAL | The inputs of F1 and F2 now have rows. N1 has none. |
| **Error Handling** | PASS | Empty files, directories, reader errors, and git failures have rows at the helper or gate level. |
| **Concurrency** | N/A | One synchronous decision. |
| **State Transitions** | PASS | `K2-` and `K4-` rows. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines -> Post-change: 97.16% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`enforce-epic-merge-gate-direct-planner.ps1`). Disposition: PASS. Evidence: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md`.

The reviewer read `artifacts/pester/powershell-coverage.xml` of the remediation gate. Its figures equal the recorded ones:

| File | Lines covered | Line coverage | Baseline |
|---|---|---|---|
| Helper, Claude and Codex | 117 of 117 each | 100% | new file |
| `enforce-epic-merge-gate-direct.ps1`, Claude and Codex | 219 of 219 each | 100% | 99.54% |
| `enforce-epic-merge-gate.ps1`, Claude | 150 of 152 | 98.68% | 98.68% |
| `enforce-epic-merge-gate.ps1`, Codex | 189 of 192 | 98.44% | 99.47% |

The Codex gate figure comes from a selection of 57 files. Lines 67, 166, and 469 are uncovered there, and none of them was changed. The last full run gave 99.48% for the same gate. This is not a regression on a changed line. The reviewer combined the coverage reports of the six CI shards at the reviewed head: 53865 of 55384 lines, 97.26%. The Codex gate has 191 of 192 lines there, and the other files equal the table.

Pester measures no branch coverage, so no branch threshold applies.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Rows compare the exact reason. |
| **Arrange-Act-Assert Pattern** | PASS | The new gate rows label the steps. |
| **Document Intent** | PASS | Each suite has a header. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | Git and checkpoint reads use the existing seams. |
| **Environment Stability** | PASS | Forward-slash and drive-rooted text paths. |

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
| **Read existing change plans** | PASS | The research record in `research/`. |
| **Document the plan** | PASS | `plan.2027-01-01T03-07.md` and `remediation-plan.2027-01-01T15-25.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One helper with one call site. |
| **Reusability** | PASS | It reuses the shape, allowlist, object-id, and git functions of the leg. |
| **Extensibility** | PASS | The reader parameter is optional. |
| **Separation of concerns** | PASS | Parsers and path rules are pure; reads and git arrive through seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The route is in its own file. |
| **At or below the 800-line hard limit** | PASS | Helper 386, leg 654, Claude gate 500, Codex gate 475 lines. No file reaches 700. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No exported interface changes. |
| **No circular dependencies** | PASS | The gate loads the leg first and then the helper. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs. |
| **Docs/docstrings** | PASS | Each helper function has comment-based help. |
| **Comment why, not what** | PASS | The header gives the reason for the shape and comparison rules. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | The reviewer compared all 20 changed PowerShell files with direct `Invoke-Formatter` output: no difference. |
| **2. Linting** | PASS | Direct `Invoke-ScriptAnalyzer` run over the same 20 files: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Remediation gate: 4398 tests, 0 failures, confirmed in its JUnit report. CI on Windows: 37447 tests, 0 failures. |
| **Full toolchain loop** | PASS | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/phase-gate.P1.2027-01-01T16-43.md`; the CI run passed. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and ledger entry 0017. |
| **Design choices explained** | PASS | `spec.md` and both executor-noted additions. |
| **Update supporting documents** | PASS | Both skills in all copies. |
| **Provide next steps** | PASS | `evidence/other/follow-up.2027-01-01T14-04.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check`: no drift, exit 0. |
| **Mirror parity** | PASS | The helper and the leg have one hash each over four copies; both gates equal their bundle copies. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | All five commits that change entry 0017 carry `reduction: 0017`. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | The hook folders are classified in `quality-tiers.yml`; the previous audit records T3. |
| **Requirement test inventory** | PASS | Each of the 212 fixture rows has a passed test in both runtimes in the JUnit report. The CI run now supplies the evidence for R-015. |
| **Suppressions** | PASS | None added. |
| **Fail on an ambiguous state** | FAIL | N1. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 differences and 0 findings. |
| **Advanced functions, typed parameters** | PASS | `CmdletBinding` on each function. |
| **Ordinal comparison, as the spec requires** | PASS | Order 3 compares the root and the branch by code unit. |
| **Error handling** | PASS | Empty and unreadable checkpoints deny. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`, mirrored layout** | PASS | `tests/scripts/claude-hooks/`, `codex-hooks/`, and `claude-runtime/`. |
| **Deterministic on each platform** | PASS | No row depends on the host; confirmed by CI on Windows. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| Planner route, Claude and Codex | 212 rows each | PASS |
| Gate wiring, Claude and Codex | Admission, K2, empty file, directory, and drive-root rows in each | PASS on Linux and Windows |
| Git seam | 2 cases for each runtime | PASS |
| Parity and wording | Helper parity suite; fan-in wording suite | PASS |

**Not covered:** the states of N1.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, remediation gate, local on Linux | 4398 tests, 0 failures, 57 files | PASS |
| Pester, last full local run, before the remediation | 36928 passed, 0 failed, 19 skipped | PASS |
| Pester, CI on Windows at the reviewed head | 37447 tests, 0 failures, six shards | PASS |
| Reviewer probes | Real gates of both runtimes, at the head and at the merge base | F1 to F3 and A1 closed; N1 found |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format | direct `Invoke-Formatter` comparison, 20 files | 0 differences | PASS |
| PowerShell analyzer | direct `Invoke-ScriptAnalyzer`, 20 files | 0 findings | PASS |
| Generated files | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Evidence locations | `validate_evidence_locations.py` | exit 0 | PASS |

---

## CI Cross-check

The outcome and figure columns state local evidence.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 1d7f083ab1791e868259890d43c44d29dcb5d73c | Reviewer's direct checks |
| poshqc / PowerShell QC | pass | 97.16% line, 0 failed | 1d7f083ab1791e868259890d43c44d29dcb5d73c | final-pester.2027-01-01T13-52.md and phase-gate.P1.2027-01-01T16-43.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | 1d7f083ab1791e868259890d43c44d29dcb5d73c | phase-gate.P1.2027-01-01T16-43.md |
| quality-checks7 / Python 3.13 static | pass | 0 findings | 1d7f083ab1791e868259890d43c44d29dcb5d73c | phase-gate.P1.2027-01-01T16-43.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.01% line, 95.54% branch (`Enforce Python coverage thresholds`) | 1d7f083ab1791e868259890d43c44d29dcb5d73c | final-pytest.2027-01-01T14-00.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 7627 passed, 0 failed | 1d7f083ab1791e868259890d43c44d29dcb5d73c | final-jest.2027-01-01T14-02.md |

Live state of the pull-request checks at the reviewed head:

CI run 53168185570 completed with the conclusion success at the reviewed head. No check is pending, and no check failed.

| Check | Live state | Comparison |
|---|---|---|
| poshqc / PowerShell QC static | pass | match |
| poshqc / PowerShell QC shards 1 to 6 | pass, 37447 tests, 0 failures | match; shard 1 failed in the previous review |
| poshqc / PowerShell QC | pass, 97.26% line | match; CI also holds the changes of the last merge of `main` |
| poshqc / PowerShell hook suites (Linux) | pass | match |
| quality-checks7 / Python 3.13 static | pass | match |
| quality-checks7 / Code Quality & Tests (3.13) | pass, 98.02% line, 95.56% branch | match |
| quality-checks7 / Code Quality & Tests (3.11) and (3.12) | pass | match |
| Extension and root TypeScript tests, Ubuntu and Windows | pass | match |
| shell-coverage / Shell Coverage (Bats + kcov) | pass | match |
| CI Required Gate | pass | match |

---

## 8. Gaps and Exceptions

### Identified Gaps
- N1, described in the code review and in the remediation inputs.

### Approved Exceptions
**None.** Residual risk 6 of `spec.md` states one of the three states of N1. The issue requires a denial when the condition is ambiguous, and the correction is small, so this audit does not accept it as an exception.

### Removed/Skipped Tests
**None.** `ADMIT-NO-C` and `ADMIT-C-RELATIVE` became denial rows, as item A1 required.

---

## 9. Summary of Changes

One new helper of 386 lines, one new call site in the leg, one reader in each gate and a corrected epic reader, two manifest entries, the fan-in procedure and the brief in both dialects, ledger entry 0017, one fixture, one test helper, and seven new suites.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

Coverage verdict: PowerShell coverage PASS. The blocking finding is N1.

### Policy-by-Policy Summary

- FAIL General code change policy (N1)
- PARTIAL General unit test policy (N1)
- PASS PowerShell policy
- PASS Quality tiers and tonality

### Recommendation

**One small correction is required before the merge.** See `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-inputs.2027-01-01T16-55.md`.

---

## Appendix A: Test Inventory

- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`
- `tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git diff 49e2fdcf90266083dd0d7efd4d952909058ae284..1d7f083ab1791e868259890d43c44d29dcb5d73c
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
python scripts/dev_tools/validate_evidence_locations.py --root .
gh pr checks 1363
# Direct Invoke-ScriptAnalyzer and Invoke-Formatter with scripts/powershell/PoshQC/settings/pssa.settings.psd1
# Both enforce-epic-merge-gate.ps1 gates, at the head and at the merge base, with scratch repositories
# Read from the artifacts, not re-run: the Pester, pytest, and Jest runs
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
