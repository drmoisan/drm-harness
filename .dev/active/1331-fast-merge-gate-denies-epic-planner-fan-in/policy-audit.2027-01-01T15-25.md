# Policy Compliance Audit: Planner fan-in route of the epic merge gate (Issue #1331)

---

**Audit Date:** 2027-01-01
**Audit Type:** First full independent review
**Code Under Test:** merge base `49e2fdcf90266083dd0d7efd4d952909058ae284` of `main` and reviewed head `0c4ec6f795ced3be6dfc45f729a33f8a4dc79434` (pull request #1363); 68 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 hook sources in 12 copies, 8 test files | 36947 tests (local full run) | Local: 36928 pass, 0 fail, 19 skipped. CI on Windows: 4 fail | 97.15% lines | 97.25% lines (CI), 97.16% lines (local) | 100% lines |

Python, TypeScript, C#, and Bash have no changed files. The other files are Markdown and JSON.

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed on the branch
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed on the branch
- PowerShell baseline coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md`
- PowerShell post-change coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds one helper to the direct-merge leg of the epic merge gate, in byte-identical Claude and Codex copies with their bundle copies. The helper admits the epic planner's fan-in merge of a prepared child. The branch also changes the fan-in procedure of the `epic-plan` skill.

The audit result is not compliant. Three kinds of input are admitted although the planner condition does not hold or cannot be read (findings F1, F2, and F3), and four new tests fail on Windows in CI (finding F4). The merge base denied every one of these inputs. Coverage, formatting, analysis, mirrors, ledger, and file sizes comply.

**Policy documents evaluated:**
- FAIL `.claude/rules/general-code-change.md` (full test pass, F4; explicit failure on invalid state, F3)
- FAIL `.claude/rules/general-unit-test.md` (same result in each environment, F4)
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- FAIL `.claude/rules/powershell.md` (deterministic test requirements, F4)
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller asked for the whole branch diff and every language with changed files. The request to keep local test runs narrow matches the evidence model of the review workflow.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root .` exited 0 at the reviewed head. All evidence is under `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row builds its own in-memory layout. |
| **Isolation** | PASS | Decision table, seam, gate wiring, parity, and wording have separate suites. |
| **Fast Execution** | PASS | CI reports between 46 ms and 92 ms for a gate row. The full local Pester run took 604 s. |
| **Determinism** | FAIL | Four rows of the Claude gate suite pass on Linux and fail on Windows (F4). |
| **Readability & Maintainability** | PASS | Row ids state the stage and the condition and match the plan inventory. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` |
| **No Coverage Regression** | PASS | No changed file is below its baseline. |
| **New Code Coverage** | PASS | Helper: 113 of 113 lines in both copies. |
| **Comprehensive Coverage** | FAIL | 192 decision rows run in both runtimes, but none covers the inputs of F1, F2, and F3. |
| **Positive Flows** | PASS | Rows with the prefix `ADMIT-` and `INCIDENT-ADMIT`. |
| **Negative Flows** | PASS | Rows with the prefixes `K1-` to `K8-`, `O2-` to `O5-`, and `T-`. |
| **Edge Cases** | PARTIAL | Recorded values are tested with invisible characters. The `-C` path is not (F1). Typographic quotes and the PowerShell stop-parsing token are not tested (F2). |
| **Error Handling** | PARTIAL | Reader errors deny. A zero-length checkpoint file reads as absent in the real readers (F3); the `K1-BLANK` row passes an empty string, which those readers never return for such a file. |
| **Concurrency** | N/A | One synchronous decision. |
| **State Transitions** | PASS | `K2-` and `K4-` rows. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines -> Post-change: 97.16% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`enforce-epic-merge-gate-direct-planner.ps1`). Disposition: PASS. Evidence: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md`.

The reviewer also combined the coverage reports of the six CI shards of .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-inUN at the reviewed head: 53855 of 55376 lines, 97.25%. The per-file values are equal to the local final run:

| File | Lines covered | Line coverage | Baseline |
|---|---|---|---|
| Helper, Claude and Codex | 113 of 113 each | 100% | new file |
| `enforce-epic-merge-gate-direct.ps1`, Claude and Codex | 218 of 219 each | 99.54% | 99.54% |
| `enforce-epic-merge-gate.ps1`, Claude | 150 of 152 | 98.68% | 98.68% |
| `enforce-epic-merge-gate.ps1`, Codex | 191 of 192 | 99.48% | 99.47% |

Pester measures no branch coverage, so no branch threshold applies.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | The CI failure of F4 states its cause in the message. |
| **Arrange-Act-Assert Pattern** | PASS | Longer cases separate the steps. |
| **Document Intent** | PASS | Each suite has a header. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | Git and checkpoint reads use the existing seams. |
| **Environment Stability** | FAIL | The synthetic root `/synthetic-worktrees/main` and `Join-Path` give a path without a drive on Windows (F4). |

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
| **Document the plan** | PASS | `plan.2027-01-01T03-07.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One helper with one call site. |
| **Reusability** | PASS | It reuses the shape, allowlist, object-id, and git functions of the leg. |
| **Extensibility** | PASS | The new reader parameter is optional; without it the earlier denial remains. |
| **Separation of concerns** | PASS | Parsers and path rules are pure; reads and git arrive through seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The route is in its own file. |
| **At or below the 800-line hard limit** | PASS | Largest changed file: the leg, 654 lines. No file reaches 700. `config/file-size-baseline.json` is unchanged. |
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
| **2. Linting** | PASS | Direct `Invoke-ScriptAnalyzer` run over the same 20 files: 0 findings. This covers the files below dot folders that the local PoshQC run skips on Linux. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | FAIL | .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-inUN, `poshqc / PowerShell QC shard 1`: 7920 passed, 4 failed (F4). |
| **Full toolchain loop** | FAIL | It passed on Linux only. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and ledger entry 0017. |
| **Design choices explained** | PASS | `spec.md` and the executor-noted addition. |
| **Update supporting documents** | PASS | Both skills in all copies. |
| **Provide next steps** | PASS | `evidence/other/follow-up.2027-01-01T14-04.md`. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check`: no drift, exit 0. |
| **Mirror parity** | PASS | The helper and the leg have one hash each over four copies; both gates equal their bundle copies. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | Entry 0017 lists the helper and its tests, and the four commits that change a recorded region carry `reduction: 0017`. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `.claude/hooks` and `.codex/hooks` are classified T3; no property test is required. |
| **Requirement test inventory** | FAIL | The rows exist and assert their requirement, but the tests of R-073, R-074, and R-075 fail on Windows (F4). |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 differences and 0 findings. |
| **Advanced functions, typed parameters** | PASS | `CmdletBinding` on each function. |
| **Ordinal comparison, as the spec requires** | FAIL | The target worktree is selected with `-ceq`, a culture comparison, and the helper does not check it again (F1). |
| **Error handling** | PARTIAL | Errors deny. An empty checkpoint file is not recognized (F3). |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`, mirrored layout** | PASS | `tests/scripts/claude-hooks/`, `codex-hooks/`, and `claude-runtime/`. |
| **Deterministic on each platform** | FAIL | F4. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| Planner route, Claude and Codex | 192 rows each | PASS |
| Gate wiring, Claude | 4 rows | FAIL on Windows |
| Gate wiring, Codex | Gate rows with injected readers | PASS |
| Git seam | 2 cases for each runtime | PASS |
| Parity and wording | Helper parity suite; fan-in wording suite | PASS |

**Not covered:** the inputs of F1, F2, and F3.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full, local on Linux, before the last merge of `main` | 36928 passed, 0 failed, 19 skipped, 604 s | PASS |
| Pester sync check after that merge, local | 6409 tests, 0 failures | PASS |
| Pester, CI on Windows at the reviewed head | Shard 1: 4 failed; shards 2 to 6: passed | FAIL |
| Pester hook suites, CI on Linux | passed | PASS |
| pytest, CI | 98.02% lines, 95.56% branches | PASS |
| Reviewer probes | Real gates of both runtimes against scratch repositories; see the code review | F1, F2, F3 confirmed |

A narrow local Pester run of the reviewer waited for the machine test lock (launcher exit 75) each time up to the writing of this audit. This audit uses the CI shard reports instead.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format | direct `Invoke-Formatter` comparison, 20 files | 0 differences | PASS |
| PowerShell analyzer | direct `Invoke-ScriptAnalyzer`, 20 files | 0 findings | PASS |
| Generated files | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Evidence locations | `validate_evidence_locations.py --root .` | exit 0 | PASS |

---

## CI Cross-check

The outcome and figure columns state local evidence. The live state of .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-inUN was read after every job had finished; no check is pending.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | Reviewer's direct checks |
| poshqc / PowerShell QC | pass | 97.16% line, 0 failed | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | final-pester.2027-01-01T13-52.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | final-pester.2027-01-01T13-52.md and sync-check.2027-01-01T15-03.md |
| quality-checks7 / Python 3.13 static | pass | 0 findings | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | sync-check.2027-01-01T15-03.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.01% line, 95.54% branch (`Enforce Python coverage thresholds`) | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | final-pytest.2027-01-01T14-00.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 7627 passed, 0 failed | 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434 | final-jest.2027-01-01T14-02.md |

Comparison with the live checks:

| Check | Live state | Comparison |
|---|---|---|
| poshqc / PowerShell QC static | pass, 0 findings | match |
| poshqc / PowerShell QC shard 1 | fail, 4 tests | no local equivalent on Windows (F4) |
| poshqc / PowerShell QC shards 2 to 6 | pass | match |
| poshqc / PowerShell QC | fail | **mismatch**, caused by shard 1 (F4) |
| poshqc / PowerShell hook suites (Linux) | pass | match |
| quality-checks7 / Python 3.13 static | pass | match |
| quality-checks7 / Code Quality & Tests (3.13) | pass, 98.02% line, 95.56% branch | match; the small increase comes from the merge of `main` |
| quality-checks7 / Code Quality & Tests (3.11) and (3.12) | pass | match |
| Extension and root TypeScript tests | pass | match |
| shell-coverage / Shell Coverage (Bats + kcov) | pass | match |
| CI Required Gate | fail | caused by PowerShell QC |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1, F2, F3, and F4, described in the code review and in the remediation inputs.
- The residual case of a listed worktree folder that is replaced by a link (Minor row of the code review).

### Approved Exceptions
**None.** `spec.md` lists the zero-length checkpoint file as a residual risk. The issue's safety requirement states that an unreadable condition must deny, so this audit does not accept it as an exception.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

One new helper of 375 lines, one new call site in the leg, one reader in each gate, two manifest entries, the fan-in procedure and the brief in both dialects, ledger entry 0017, one fixture, one test helper, and seven new suites.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

Coverage verdict: PowerShell coverage PASS. The blocking findings are F1, F2, F3, and F4.

### Policy-by-Policy Summary

- FAIL General code change policy
- FAIL General unit test policy
- FAIL PowerShell policy
- PASS Quality tiers and tonality

### Recommendation

**Remediation is required before the merge.** See `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-inputs.2027-01-01T15-25.md`.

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
git diff 49e2fdcf90266083dd0d7efd4d952909058ae284..0c4ec6f795ced3be6dfc45f729a33f8a4dc79434
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
python scripts/dev_tools/validate_evidence_locations.py --root .
gh pr checks 1363
gh run download 53155998237
# Direct Invoke-ScriptAnalyzer and Invoke-Formatter with scripts/powershell/PoshQC/settings/pssa.settings.psd1
# Read from the artifacts, not re-run: the full Pester, pytest, and Jest runs
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
