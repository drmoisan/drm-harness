# Policy Compliance Audit: Planner fan-in route of the epic merge gate (Issue #1331)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full re-audit after remediation cycle 3 and a merge of `main`
**Code Under Test:** merge base `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1` of `main` and reviewed head `a13f4ce3b5b7382f2e29ef081e4c90aa0d374598` (pull request #1363); 117 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 3 hook sources in 12 copies, 8 test files | 2203 tests (gate of cycle 3) and 5620 tests (sync selection D, after the merge of `main`); 36947 tests (last local full run) | 0 fail in each. CI on Windows: pending at this head | 97.15% lines | 97.16% lines (local full run); CI pending | 100% lines |

Python, TypeScript, C#, and Bash have no changed files. The other files are Markdown and JSON.

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed on the branch
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed on the branch
- PowerShell baseline coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md`
- PowerShell post-change coverage artifact: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/phase-gate.P1.2027-01-01T18-30.md` (per file) and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md` (repository)
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

Remediation cycle 3 closed N2 and the additions A3, A4, and A5. The reviewer repeated each earlier finding with the real gates of both runtimes. Every one is now denied at the stage that `spec.md` names. The merge of `main` is the exact automatic merge of its two parents, so both sides are intact.

The audit found no blocking finding. The reviewer ran 49 single-command probes and one complete fan-in sequence against the Claude and Codex gates. The gates admit only a merge that the exact planner record, the pushed ref, and the git change list support. A complete fan-in of two children that follows the `epic-plan` skill is admitted in both runtimes, and git completes it.

CI had not finished. One Windows shard failed in its tool installation step, before any test started. It must be run again. AC-1, AC-20, and AC-27 stay pending until CI passes on this head.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`, with the Windows CI result pending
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
| **Determinism** | PASS | The reader paths are composed as text, so the rows no longer depend on the host separator or on an existing drive. All rows pass locally on Linux; the Windows result is pending at this head. |
| **Readability & Maintainability** | PASS | Row ids state the stage and the condition. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` |
| **No Coverage Regression** | PASS | No changed line is uncovered. |
| **New Code Coverage** | PASS | Helper: 165 of 165 lines in both copies. |
| **Comprehensive Coverage** | PASS | 303 decision rows run in both runtimes. They include invisible characters in property names, repeated names, near matches, and malformed list elements. |
| **Positive Flows** | PASS | Rows with the prefix `ADMIT-`, `INCIDENT-ADMIT`, and `GATE-DRIVE-ROOT`. |
| **Negative Flows** | PASS | Rows with the prefixes `K1-` to `K8-`, `O2-` to `O5-`, and `T-`. |
| **Edge Cases** | PASS | The inputs of F1, F2, N1, N2, and A3 to A5 have rows. |
| **Error Handling** | PASS | Empty files, directories, reader errors, and git failures have rows at the helper or gate level. |
| **Concurrency** | N/A | One synchronous decision. |
| **State Transitions** | PASS | `K2-` and `K4-` rows. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines -> Post-change: 97.16% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`enforce-epic-merge-gate-direct-planner.ps1`). Disposition: PASS. Evidence: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/final-pester.2027-01-01T13-52.md`.

The reviewer read the coverage reports of the local runs. `artifacts/pester/powershell-coverage.xml` holds the last selection run (sync selection D) and gives the helper and the Claude gate. The leg comes from the gate run of cycle 3. The Codex gate comes from the last run that held its own suites, and the file has not changed since then:

| File | Lines covered | Line coverage | Baseline |
|---|---|---|---|
| Helper, Claude and Codex | 165 of 165 each | 100% | new file |
| `enforce-epic-merge-gate-direct.ps1`, Claude and Codex | 219 of 219 each | 100% | 99.54% |
| `enforce-epic-merge-gate.ps1`, Claude | 150 of 152 | 98.68% | 98.68% |
| `enforce-epic-merge-gate.ps1`, Codex | 189 of 192 | 98.44% | 99.47% |

The Codex gate figure comes from a selection of 57 files. The previous audit identified the three uncovered lines as unchanged, and cycles 2 and 3 did not change this file. The last full run gave 99.48% for the same gate. This is not a regression on a changed line. The repository figure comes from the last local full run. The CI figure of this head was not available when this audit was written.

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
| **Document the plan** | PASS | `plan.2027-01-01T03-07.md`, the remediation plans of cycles 1 and 3, and the light tasks in `remediation-inputs.2027-01-01T16-55.md`. |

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
| **At or below the 800-line hard limit** | PASS | Helper 498, leg 654, Claude gate 500, Codex gate 475 lines. No file reaches 700. `config/file-size-baseline.json` is unchanged. |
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
| **4. Testing** | PASS | Gate of cycle 3: 2203 tests, 0 failures. Sync selection D after the merge of `main`: 5620 tests, 0 failures, confirmed in its JUnit report. CI on Windows: pending. |
| **Full toolchain loop** | PASS | `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/phase-gate.P1.2027-01-01T18-30.md` and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/qa-gates/sync-check.2027-01-01T18-40.md`; the CI run is in progress. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and ledger entry 0017. |
| **Design choices explained** | PASS | `spec.md` and the three executor-noted additions. |
| **Update supporting documents** | PASS | Both skills in all copies. |
| **Provide next steps** | PASS | Three follow-up files in `evidence/other/`. The follow-up issue itself is still to be filed. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check`: no drift, exit 0. |
| **Mirror parity** | PASS | The helper and the leg have one hash each over four copies; both gates equal their bundle copies. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | Each commit that changes entry 0017 carries `reduction: 0017`, except one merge of `main`. Cycles 2 and 3 did not change the entry, and the ledger suites pass. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | The hook folders are classified in `quality-tiers.yml`; the previous audit records T3. |
| **Requirement test inventory** | PASS | Each of the 303 fixture rows has a passed test in both runtimes in the JUnit report. Every test id that the inventories of the remediation plans name exists there. |
| **Suppressions** | PASS | None added. |
| **Merge of `main`** | PASS | `git merge-tree` of the two parents gives the same tree as merge commit `633a30fdc`. Only one evidence file follows it. |
| **Deny when the condition does not hold** | PASS | Probes in the code review. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 differences and 0 findings. |
| **Advanced functions, typed parameters** | PASS | `CmdletBinding` on each function. |
| **Ordinal comparison, as the spec requires** | PASS | Values and property names are compared by code unit, through `Test-EpicMergeGateDirectPlannerText` and `Get-EpicMergeGateDirectPlannerProperty`. Culture comparison is used only to add a denial. |
| **Error handling** | PASS | Empty and unreadable checkpoints deny. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`, mirrored layout** | PASS | `tests/scripts/claude-hooks/`, `codex-hooks/`, and `claude-runtime/`. |
| **Deterministic on each platform** | PASS | No row depends on the host; the Windows CI result is pending. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| Planner route, Claude and Codex | 303 rows each | PASS |
| Gate wiring, Claude and Codex | Admission, K2, K4, empty file, directory, and drive-root rows in each | PASS on Linux; Windows pending |
| Git seam | 3 cases for each runtime | PASS |
| Parity and wording | Helper parity suite; fan-in wording suite | PASS |

**Not covered:** git output for a criss-cross history at stage K7 is covered by rows only, not by a real repository.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, sync check after the merge of `main`, local on Linux | 5620 tests, 0 failures (sync selection D) | PASS |
| Pester, last full local run, before the remediation | 36928 passed, 0 failed, 19 skipped | PASS |
| Pester, CI on Windows at the reviewed head | shard 2 failed in its setup step; five shards in progress | PENDING |
| Reviewer probes | Real gates of both runtimes, at the head and at the merge base | F1 to F3, N1, N2, A1, and A3 to A5 closed; no new admitted input outside the condition |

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
| poshqc / PowerShell QC static | pass | 0 findings | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | Reviewer's direct checks |
| poshqc / PowerShell QC | pass | 97.16% line, 0 failed | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | final-pester.2027-01-01T13-52.md, phase-gate.P1.2027-01-01T18-30.md, and sync-check.2027-01-01T18-40.md |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | sync-check.2027-01-01T18-40.md |
| quality-checks7 / Python 3.13 static | pass | 0 findings | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | sync-check.2027-01-01T18-40.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.01% line, 95.54% branch (`Enforce Python coverage thresholds`) | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | final-pytest.2027-01-01T14-00.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 7627 passed, 0 failed | a13f4ce3b5b7382f2e29ef081e4c90aa0d374598 | final-jest.2027-01-01T14-02.md |

The Python, Jest, and full Pester figures come from runs before the last merge of `main`. CI measures the merged tree.

Live state of the pull-request checks at the reviewed head, read while CI run 53182208976 was in progress. A pending check has no comparison yet, and the orchestrator compares it at the join.

| Check | Live state | Comparison |
|---|---|---|
| poshqc / PowerShell QC shard 2 | fail | No test ran. The step that installs the PowerShell tools reported `PSGallery not found; registering.` and a NuGet argument error, and then exited with 1. The job has no test report. This is a runner setup failure and not a result about the branch. The shard must be run again |
| poshqc / PowerShell QC shards 1, 3, 4, 5, and 6 | pending | pending |
| poshqc / PowerShell QC | not reported yet (waits for the shards) | pending |
| poshqc / PowerShell QC static | pass | match |
| poshqc / PowerShell hook suites (Linux) | pending | pending |
| quality-checks7 / Python 3.13 static | pass | match |
| quality-checks7 / Python 3.13 coverage shards 1 and 2 | pending | pending |
| quality-checks7 / Code Quality & Tests (3.13) | not reported yet (waits for the coverage shards) | pending |
| quality-checks7 / Code Quality & Tests (3.11) | pass | no local claim |
| quality-checks7 / Code Quality & Tests (3.12) | pending | pending |
| Extension and root TypeScript tests, Ubuntu and Windows | pass | match |
| shell-coverage / Shell Coverage (Bats + kcov) | pending | no local claim |
| Security scan, npm audit, build, documentation, rename guard, harness self-test | pass | no local claim |
| CI Required Gate | not reported yet | pending |

---

## 8. Gaps and Exceptions

### Identified Gaps
- No blocking gap. The non-blocking items are in the findings table of the code review.
- CI is not complete at this head, and shard 2 must be run again.

### Approved Exceptions
**None.** Residual risk 1 of `spec.md` states that the planner writes its own record.

### Removed/Skipped Tests
**None.** `ADMIT-NO-C` and `ADMIT-C-RELATIVE` became denial rows, as item A1 required. Cycle 3 made three rows stricter: `O5-NUMBER`, `O5-INVISIBLE`, and the row for the terminal value in another case.

---

## 9. Summary of Changes

One new helper of 498 lines, one new call site in the leg, one reader in each gate and a corrected epic reader, two manifest entries, the fan-in procedure and the brief in both dialects, ledger entry 0017, one fixture, one test helper, and seven new suites.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT, CI PENDING

Coverage verdict: PowerShell coverage PASS. There is no blocking finding.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy
- PASS Quality tiers and tonality

### Recommendation

**Ready to merge after CI passes on this head.** Run Windows shard 2 again. Then check AC-1, AC-20, and AC-27.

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
git diff c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1..a13f4ce3b5b7382f2e29ef081e4c90aa0d374598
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
