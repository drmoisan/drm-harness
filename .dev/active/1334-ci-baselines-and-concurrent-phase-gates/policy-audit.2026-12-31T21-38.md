# Policy Audit: CI baselines and concurrent phase gates (Issue #1334)

- Timestamp: 2026-12-31T21-38
- Branch: feature/ci-baselines-and-concurrent-phase-gates-1334
- Reviewed head: 3bf0d87799abab572c0cccf1bdce3fc0a7a1b04d (no pull request exists)
- Base: origin/main, merge base 9aec8aca0c049a696bccdf256633b5d6cb268453
- Work mode: full-feature (AC sources: `spec.md` and `user-story.md`)
- Policies applied: `CLAUDE.md`, `AGENTS.md`, `.claude/rules/general-code-change.md`, `general-unit-test.md`, `quality-tiers.md`, `tonality.md`, `powershell.md`, `typescript.md`

## Executive Summary

The branch reads the Phase 0 baseline of CURRENT-cadence suites from CI, adds `Invoke-PhaseGate.ps1` to run a phase gate's unit stage on a fixed commit in a separate checkout, and updates the contract, executor, orchestrate, and review text with their mirrors. The diff holds 91 paths. The script is the only new production logic.

Local gates pass at the governing thresholds. One blocking defect was found and reproduced: after a run exits 3 with no earlier result, `Invoke-PhaseGate.ps1 check` exits 1 instead of 0, so the documented inline fallback stops the item before review.

Verdict: REMEDIATION_REQUIRED (one autonomous, contained finding; light path).

**Owner condition.** The owner approved the change provided that no test, coverage threshold, review, or CI check is dropped and a failed gate still blocks the pull request. Judgment: met, with two consequences the owner should know.

- No test title, threshold, review step, or workflow is removed. A failed, timed-out, killed, or unreadable gate result makes `check` exit 1, and the orchestrate text runs `check` before the pre-review commit, which precedes the pull request.
- The no-drop coverage comparison for pester and pytest moves from the local final gate to S9. A coverage drop that stays above the thresholds is now found after the pull request opens. It blocks completion, not the opening of the pull request.
- A Pester coverage drop visible only on Linux is no longer compared with a baseline. The spec and ledger entry 0018 state this.

The blocking defect does not weaken a gate. It fails in the closed direction.

## Rejected Scope Narrowing

None. The caller states that the scope is the entire diff.

## Evidence Location Compliance

PASS. The diff holds no path under `artifacts/` and `validate_evidence_locations.py --root` exited 0. All evidence is under the feature folder's `evidence/{baseline,other,qa-gates}/`.

## 1. General Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Location mirrors production | PASS | New tests are under `tests/scripts/claude-skills/test-execution-policy/` and `tests/scripts/claude-runtime/`. |
| Independence, isolation, determinism | PASS | Each phase-gate case builds in-memory state with a fake clock, sleep, process, and lock. |
| No temporary files, processes, or network | PASS | Two cases read repository files through the default seams; none writes. |
| Scenario completeness | FAIL | No case runs `check` after an exit 3 that had no earlier result, and none runs the default listing on an existing, empty folder. `IPG-RUN-CHECKOUT-UNAVAILABLE` always seeds an earlier failed result, so its final `check` exits 1 for another reason. This gap hid the blocking defect (PA-B-1). |
| No production coverage exclusion | PASS | The diff changes no exclusion setting and no `.push-down-manifest.json`. |

### 1.1 Coverage Requirements

The root `CLAUDE.md` states no coverage threshold, so the defaults govern: lines 85%, and branches 75% where the tool measures them. The reviewer re-read the totals from the coverage files.

| Language | Changed files | Verdict | Evidence |
|---|---|---|---|
| PowerShell | 2 production scripts (4 copies each), 5 test files | PASS | `artifacts/pester/powershell-coverage.xml`: lines 97.05% (52231 of 53819). New `Invoke-PhaseGate.ps1` 91.05% (173 of 190). Modified `TestCadenceTier.psm1` 99.64% (280 of 281), equal to its baseline. |
| TypeScript | 1 source, 1 test | PASS | `extensions/drm-harness/coverage/lcov.info`: lines 97.73%, branches 95.26%. Modified `push-down-shared-layer.ts` 100% (168 of 168). |
| Python | 0 | not applicable | The suite still ran: lines 98.00%, branches 95.50%. |
| C# | 0 | not applicable | No C# file changed. |

### 1.2 Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `evidence/baseline/jest-extension.2026-12-31T18-28.md` (97.73% lines, 95.26% branches)
- TypeScript post-change coverage artifact: `evidence/qa-gates/final-jest-extension.2026-12-31T21-30.md` (97.73% lines, 95.26% branches)
- PowerShell baseline coverage artifact: `evidence/baseline/ci-baseline.pester.2026-12-31T17-27.md` (97.15% lines, CI on Windows)
- PowerShell post-change coverage artifact: `evidence/qa-gates/final-pester.2026-12-31T21-20.md` (97.05% lines, local on Linux)
- Per-language comparison summary: see `### 1.2.1 Per-Language Coverage Comparison`

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines (CI). Post-change: 97.05% lines (local). Change: the two platforms differ, so this is not judged as a drop; both changed files meet the threshold, the modified file equals its baseline, and S9 compares CI with CI. New/changed-code coverage: 91.05% and 99.64% lines. Disposition: PASS. Evidence: `evidence/baseline/ci-baseline.pester.2026-12-31T17-27.md`, `evidence/qa-gates/final-pester.2026-12-31T21-20.md`.
- TypeScript: Baseline: 97.73% lines, 95.26% branches. Post-change: 97.73% lines, 95.26% branches. Change: no drop. New/changed-code coverage: 100% lines and branches. Disposition: PASS. Evidence: `evidence/baseline/jest-extension.2026-12-31T18-28.md`, `evidence/qa-gates/final-jest-extension.2026-12-31T21-30.md`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 13 | 34649 | 34631 pass, 0 fail, 18 skip | 97.15% lines | 97.05% lines | 91.05% lines |
| TypeScript | 2 | 7376 | 7375 pass, 0 fail, 1 skip | 97.73% lines, 95.26% branches | 97.73% lines, 95.26% branches | 100% lines |
| Python | 0 | N/A | N/A | N/A | N/A | N/A |
| C# | 0 | N/A | N/A | N/A | N/A | N/A |

**Baseline commit.** The Phase 0 baselines describe e263b616, the merge base before main was merged at 9a57dfba2. `scope-and-coverage` states this. The comparison for the current base is made at S9.

**Unchanged files that read lower.** Six unchanged files read lower locally than in CI, by up to 54.5 points (`scripts/dev-tools/Measure-HookProcessCost.ps1`, 86.36 to 31.82). The cause is not established. No file is changed by the branch, so the changed-file rule does not apply, and S9 will show whether CI records a drop.

## 2. General Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Design, reuse, separation of I/O | PASS | The script reuses the launcher and lock helpers, and I/O sits behind parameters. |
| Error handling | FAIL | The empty-folder case is reported as a nameless blocker, contrary to the exit-code table in `spec.md` (PA-B-1). Other failure paths are explicit. |
| File size | PASS | Largest covered files: `Invoke-PhaseGate.Tests.ps1` 689 lines, `Invoke-PhaseGate.ps1` 500. None reaches 700. The size baseline is unchanged. |
| Process-reduction ledger | PASS | Entry 0018 and its README row exist. The five commits that make a reduction carry `reduction: 0018` and change the entry in the same commit. |
| Generated files and mirrors | PASS | Reviewer run of `Invoke-HarnessGeneration.ps1 -Check`: no drift. The four copies of each script have equal SHA-256. |
| Contract-skill budget | PASS | Reviewer count: 0 net lines and 247 net words per copy, limits 2 and 250. Neither hunk touches the preflight section. |
| Dependencies | PASS | None added. |
| Tier classification | PASS | `quality-tiers.yml` exists; the final static run reports 41 of 41 projects classified. |
| Modified workflow needs green run | not applicable | No workflow, action, or benchmark path changed. |
| Documentation surface check | not applicable | `docs/documentation-estate/docs-profile.json` is absent. |
| Tone | PASS | The added text is neutral. |

## 3. Language-Specific Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| PowerShell format, analysis | PASS | `final-static-powershell`: 0 files rewritten, 0 findings. |
| PowerShell functions | PASS | `CmdletBinding`, typed parameters, help, and approved verbs throughout. No suppression added. |
| TypeScript format, lint, types | PASS | `final-static-typescript`: 0 findings, 0 errors. |

## 4. Language-Specific Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Pester conventions | PASS | Data-driven cases with rule identifiers and marked sections. |
| Jest conventions | PASS | One expected count changed from 7 to 8 for the added exception. |
| Changed assertions | PASS | The CURRENT row changes with its rule. `RTL-BLOCK-ORDER` now reads the revert chain, and a new case proves that an unrecorded change still fails. |

## 5. Test Coverage Detail

The 17 uncovered lines of `Invoke-PhaseGate.ps1` are the default process seam (11), five other default seam bodies, and the script entry. The real gate runs in P2-T3 and P2-T4 used them. The default listing on line 468 counts as covered, although only its absent-folder outcome is tested; the defect is on that line.

## 6. Test Execution Metrics

| Suite | Result | Source |
|---|---|---|
| pester (full) | 34631 pass, 0 fail, 18 skip; 964 s | `final-pester`; JUnit file re-read in review |
| pytest (full) | 17147 pass, 0 fail, 6 skip; 221 s | `final-pytest` |
| jest-extension (full) | 7375 pass, 0 fail, 1 skip; 36 s | `final-jest-extension` |

Commit 42f94d32b added two test cases after the P3 gate. It changes only `Invoke-PhaseGate.Tests.ps1`. The full pester pass ran on that commit, and later commits change only the feature folder, so the final evidence covers the reviewed code.

## 7. Code Quality Checks

Format, lint, and type results are read from the three `final-static-*` artifacts (exit 0) and were not re-run.

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| PowerShell format and analysis | pass | 0 findings | 3bf0d8779 | `final-static-powershell` |
| PowerShell tests | pass | 34631 pass, lines 97.05% | 3bf0d8779 | `final-pester` |
| TypeScript format, lint, types | pass | 0 findings | 3bf0d8779 | `final-static-typescript` |
| Extension tests | pass | 7375 pass, lines 97.73%, branches 95.26% | 3bf0d8779 | `final-jest-extension` |
| Python format, lint, types | pass | 0 findings | 3bf0d8779 | `final-static-python` |
| `quality-checks7 / Code Quality & Tests (3.13)`, with `Enforce Python coverage thresholds` | pass | lines 98.00%, branches 95.50% | 3bf0d8779 | `final-pytest` |

The outcomes come from local evidence. No CI run exists for this head; S9 supplies it.

## 8. Gaps and Exceptions

| ID | Severity | Finding | Action |
|---|---|---|---|
| PA-B-1 | Blocking | `check` exits 1 for an existing, empty results folder, which every first exit-3 run leaves behind (code review F1). | Light remediation. |
| PA-NB-1 | Non-blocking | Phase P2 measured the concurrent gate at 810 s against 804 s inline, with about 80 s of useful overlap under the normal single lock. The benefit is not established. | Send the figures to the owner, as AC-17 requires. |
| PA-NB-2 | Non-blocking | Under directive OD-1, the executor set `XDG_STATE_HOME` to a worktree path for task checks and final suites, which gave this worktree its own test lock. No configuration changed and the results are not affected, but timings were taken under load. | None for this item. |

## 9. Summary of Changes

One cadence value, one new script, one push-down exception, contract and skill text with mirrors and bundles, two pack-manifest entries, ledger entry 0018, two new and four changed test files, and the feature folder.

## 10. Compliance Verdict

REMEDIATION_REQUIRED. Blocking findings: 1 (PA-B-1). AC-6 and AC-23 are pending CI and are not findings.

## Appendix A: Test Inventory

- New: `Invoke-PhaseGate.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`
- Changed: `Invoke-TestCadence.Tests.ps1`, `TestCadenceTier.Tests.ps1`, `runtime-tier-ledger.Tests.ps1`, `push-down-shared-layer.test.ts`

## Appendix B: Toolchain Commands Reference

- `git diff 9aec8aca0..HEAD`, with `--stat`, `--numstat`, and per-commit `git log --stat`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` (exit 0)
- `env PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>` (exit 0)
- Reviewer probes that dot-source `Invoke-PhaseGate.ps1` and call `Invoke-PhaseGate` with a scratch item root
- `sha256sum` of the script copies
- Reads of the JaCoCo, JUnit, and LCOV files
