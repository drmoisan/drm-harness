# Policy Audit: CI baselines and concurrent phase gates (Issue #1334)

- Timestamp: 2026-12-31T22-34
- Branch: feature/ci-baselines-and-concurrent-phase-gates-1334
- Reviewed head: 5402fb4578df9c65754369b2c81daa9b9be63fd8 (no pull request exists)
- Base: origin/main, merge base 9aec8aca0c049a696bccdf256633b5d6cb268453
- Work mode: full-feature (AC sources: `spec.md` and `user-story.md`)
- Policies applied: `CLAUDE.md`, `AGENTS.md`, `.claude/rules/general-code-change.md`, `general-unit-test.md`, `quality-tiers.md`, `tonality.md`, `powershell.md`, `typescript.md`

## Executive Summary

This is the re-audit of the full branch diff after light remediation cycle 1. The diff holds 98 paths: 49 added, 49 modified, none deleted. The branch reads the Phase 0 baseline of CURRENT-cadence suites from CI, adds `Invoke-PhaseGate.ps1` to run a phase gate's unit stage on a fixed commit in a separate checkout, and updates the contract, executor, orchestrate, and review text with their mirrors.

**Earlier finding F1 is resolved.** Commit 5402fb457 changes the default `ListResult` of `Invoke-PhaseGate`, its three copies, and the test file. The reviewer confirmed the result independently on a real folder: a run with a failing clone exits 3 and leaves an empty folder, and `check` then exits 0. With the earlier listing, the same probe exits 1. A wrongly named file and a failed result still make `check` exit 1.

No open finding prevents the pull request. The minor findings of the first review remain open, and one file-size Warning is new.

Verdict: PASS.

**Owner condition.** The owner approved the change provided that no test, coverage threshold, review, or CI check is dropped and a failed gate still blocks the pull request. Judgment: met, with these consequences for the owner to know.

- No test title, threshold, review step, or workflow is removed. A failed, timed-out, killed, or unreadable gate result makes `check` exit 1, and the orchestrate text runs `check` before the pre-review commit, which precedes the pull request.
- The no-drop coverage comparison for pester and pytest moves from the local final gate to S9. A coverage drop that stays above the thresholds is found after the pull request opens. It blocks completion, not the opening of the pull request.
- A Pester coverage drop visible only on Linux is no longer compared with a baseline. The spec states this.

## Rejected Scope Narrowing

None. The caller states that the scope is the entire diff and that nothing narrows it.

## Evidence Location Compliance

PASS. The diff holds no path under `artifacts/` and `validate_evidence_locations.py --root` exited 0. All evidence is under the feature folder's `evidence/{baseline,other,qa-gates,regression-testing}/`.

## 1. General Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Location mirrors production | PASS | New tests are under `tests/scripts/claude-skills/test-execution-policy/` and `tests/scripts/claude-runtime/`. |
| Independence, isolation, determinism | PASS | Each phase-gate case builds in-memory state with a fake clock, sleep, process, and lock. |
| No temporary files, processes, or network | PASS | Two cases read repository files through the default seams, and the new cases mock the file commands; none writes. |
| Scenario completeness | PASS | Four `IPG-DEFAULT-LISTING` cases run the default listing over an empty folder, two clean results, and a wrongly named file, and run `check` after an exit 3 with no earlier result. Two of them failed before the fix. |
| No production coverage exclusion | PASS | The diff changes no exclusion setting and no `.push-down-manifest.json`. |

### 1.1 Coverage Requirements

The root `CLAUDE.md` states no coverage threshold, so the defaults govern: lines 85%, and branches 75% where the tool measures them. The Python and TypeScript totals were re-read from their coverage files. The Pester coverage file now holds the reviewer's re-run of the cycle 1 selection on the reviewed head, so it supplies only the figure of the changed script; the Pester total comes from the final-QC artifact.

| Language | Changed files | Verdict | Evidence |
|---|---|---|---|
| PowerShell | 2 production scripts (4 copies each), 5 test files | PASS | Total: `evidence/qa-gates/final-pester.2026-12-31T21-20.md`, lines 97.05% (52231 of 53819). New `Invoke-PhaseGate.ps1` at the reviewed head: 91.05% (173 of 190), read from `artifacts/pester/powershell-coverage.xml`; line 468, the fixed line, is covered. Modified `TestCadenceTier.psm1`, unchanged since the full run: 99.64% (280 of 281), equal to its baseline. |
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

- PowerShell: Baseline: 97.15% lines (CI). Post-change: 97.05% lines (local). Change: the two platforms differ, so this is not judged as a drop; both changed files meet the threshold, the modified file equals its baseline, and S9 compares CI with CI. New/changed-code coverage: 91.05% (at the reviewed head) and 99.64% lines. Disposition: PASS. Evidence: `evidence/other/task-check.cycle1.P0-T1.2026-12-31T22-31.md`, `evidence/baseline/ci-baseline.pester.2026-12-31T17-27.md`, `evidence/qa-gates/final-pester.2026-12-31T21-20.md`.
- TypeScript: Baseline: 97.73% lines, 95.26% branches. Post-change: 97.73% lines, 95.26% branches. Change: no drop. New/changed-code coverage: 100% lines and branches. Disposition: PASS. Evidence: `evidence/baseline/jest-extension.2026-12-31T18-28.md`, `evidence/qa-gates/final-jest-extension.2026-12-31T21-30.md`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 13 | 34649 full; 282 in cycle 1 | 34631 pass, 0 fail, 18 skip; 282 pass, 0 fail | 97.15% lines | 97.05% lines | 91.05% lines |
| TypeScript | 2 | 7376 | 7375 pass, 0 fail, 1 skip | 97.73% lines, 95.26% branches | 97.73% lines, 95.26% branches | 100% lines |
| Python | 0 | N/A | N/A | N/A | N/A | N/A |
| C# | 0 | N/A | N/A | N/A | N/A | N/A |

**Baseline commit.** The Phase 0 baselines describe e263b616, the merge base before main was merged at 9a57dfba2. `scope-and-coverage` states this. The comparison for the current base is made at S9.

**Unchanged files that read lower.** Six unchanged files read lower locally than in CI, by up to 54.5 points (`scripts/dev-tools/Measure-HookProcessCost.ps1`, 86.36 to 31.82). The cause is not established. No file is changed by the branch, so the changed-file rule does not apply, and S9 will show whether CI records a drop.

## 2. General Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Design, reuse, separation of I/O | PASS | The script reuses the launcher and lock helpers, and I/O sits behind parameters. |
| Error handling | PASS | `check` now exits 0 with no results, as the exit-code table in `spec.md` states. Failure paths are explicit. One minor gap remains (code review F2). |
| File size | PASS, with one Warning | `Invoke-PhaseGate.Tests.ps1` has 748 lines, above the 700-line advisory and below the 800-line limit (code review F9). `Invoke-PhaseGate.ps1` has 500. The size baseline is unchanged. |
| Process-reduction ledger | PASS | Entry 0018 and its README row exist. The five commits that make a reduction carry `reduction: 0018` and change the entry in the same commit. The cycle 1 fix makes no reduction. |
| Generated files and mirrors | PASS | Reviewer run of `Invoke-HarnessGeneration.ps1 -Check`: no drift. The four copies of each script have equal SHA-256, re-computed at the reviewed head. |
| Contract-skill budget | PASS | Reviewer count on the `.claude` copy: 0 net lines and 247 net words, limits 2 and 250; `scope-and-coverage` gives the same for all four copies. Neither hunk touches the preflight section. |
| Dependencies | PASS | None added. |
| Tier classification | PASS | `quality-tiers.yml` exists; the final static run reports 41 of 41 projects classified. |
| Modified workflow needs green run | not applicable | No workflow, action, or benchmark path changed. |
| Documentation surface check | not applicable | `docs/documentation-estate/docs-profile.json` is absent. |
| Tone | PASS | The added text is neutral. |

## 3. Language-Specific Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| PowerShell format, analysis | PASS | `final-static-powershell`, and again after the fix in `task-check.cycle1.P0-T1`: 0 files rewritten, 0 findings. |
| PowerShell functions | PASS | `CmdletBinding`, typed parameters, help, and approved verbs throughout. No suppression added. |
| TypeScript format, lint, types | PASS | `final-static-typescript`: 0 findings, 0 errors. |

## 4. Language-Specific Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Pester conventions | PASS | Data-driven cases with rule identifiers and marked sections. |
| Jest conventions | PASS | One expected count changed from 7 to 8 for the added exception. |
| Changed assertions | PASS | The CURRENT row changes with its rule. `RTL-BLOCK-ORDER` now reads the revert chain, and a new case proves that an unrecorded change still fails. |

## 5. Test Coverage Detail

The 17 uncovered lines of `Invoke-PhaseGate.ps1` are the default process seam (11), five other default seam bodies, and the script entry. The real gate runs in P2-T3 and P2-T4 used them. The default listing on line 468 is covered, and the new cases test its absent-folder, empty-folder, and populated outcomes.

## 6. Test Execution Metrics

| Suite | Result | Source |
|---|---|---|
| pester (full) | 34631 pass, 0 fail, 18 skip; 964 s; commit 42f94d32b | `final-pester` |
| pester (cycle 1 selection, six files) | 282 pass, 0 fail, 0 skip; 155 s | `task-check.cycle1.P0-T1`; JUnit file re-read in review |
| pester (reviewer re-run of that selection on the reviewed head) | 282 pass, 0 fail, 0 skip; exit 0; 110 s | launcher run at 22:39Z; the coverage file written by cycle 1 was older than the fix commit |
| Fail-before run of the new cases | 83 pass, 2 fail, as expected | `f1-default-listing.fail-before` |
| pytest (full) | 17147 pass, 0 fail, 6 skip; 221 s | `final-pytest` |
| jest-extension (full) | 7375 pass, 0 fail, 1 skip; 36 s | `final-jest-extension` |

**Currency of the full runs.** The full suites ran before the fix. Since then the only paths changed outside the feature folder are the four script copies (one line each) and `Invoke-PhaseGate.Tests.ps1`. A light cycle runs task checks only, under the remediation-gate rule of the `atomic-plan-contract` skill, and cycle 1 ran the affected Pester, pytest (45 pass), and Jest (53 pass) selections. No full local suite has run on the reviewed head. CI runs the full suites on the pull request head, and S9 requires them to pass.

## 7. Code Quality Checks

Format, lint, and type results are read from the three `final-static-*` artifacts (exit 0) and from the cycle 1 task check, which repeated the PowerShell steps over the whole repository. They were not re-run.

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| PowerShell format and analysis | pass | 0 findings | 5402fb457 | `task-check.cycle1.P0-T1` |
| PowerShell tests | pass | 34631 pass, lines 97.05% | 5402fb457 | `final-pester` at 42f94d32b; cycle 1 selection at the head |
| TypeScript format, lint, types | pass | 0 findings | 5402fb457 | `final-static-typescript` |
| Extension tests | pass | 7375 pass, lines 97.73%, branches 95.26% | 5402fb457 | `final-jest-extension` |
| Python format, lint, types | pass | 0 findings | 5402fb457 | `final-static-python` |
| `quality-checks7 / Code Quality & Tests (3.13)`, with `Enforce Python coverage thresholds` | pass | lines 98.00%, branches 95.50% | 5402fb457 | `final-pytest` |

The outcomes come from local evidence. The full-suite figures were measured before the fix, as section 6 states; the four new Pester cases raise the expected CI count. No CI run exists for this head; S9 supplies it.

## 8. Gaps and Exceptions

| ID | Severity | Finding | Action |
|---|---|---|---|
| PA-NB-3 | Non-blocking | `Invoke-PhaseGate.Tests.ps1` is above the 700-line advisory (code review F9). | Split it when it next grows. |
| PA-NB-4 | Non-blocking | No full local suite has run on the reviewed head (section 6). | None; CI covers it at S9. |
| PA-NB-1 | Non-blocking | Phase P2 measured the concurrent gate at 810 s against 804 s inline, with about 80 s of useful overlap under the normal single lock. The benefit is not established. | Send the figures to the owner, as AC-17 requires. |
| PA-NB-2 | Non-blocking | Under directive OD-1, the executor set `XDG_STATE_HOME` to a worktree path for task checks and final suites, which gave this worktree its own test lock. No configuration changed and the results are not affected, but timings were taken under load. | None for this item. |

## 9. Summary of Changes

One cadence value, one new script, one push-down exception, contract and skill text with mirrors and bundles, two pack-manifest entries, ledger entry 0018, two new and four changed test files, and the feature folder.

## 10. Compliance Verdict

PASS. No finding prevents the pull request, so no remediation inputs were written. The one finding of the first review, PA-B-1 (F1), is resolved. AC-6 and AC-23 are pending CI and are not findings.

## Appendix A: Test Inventory

- New: `Invoke-PhaseGate.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`
- Changed: `Invoke-TestCadence.Tests.ps1`, `TestCadenceTier.Tests.ps1`, `runtime-tier-ledger.Tests.ps1`, `push-down-shared-layer.test.ts`

## Appendix B: Toolchain Commands Reference

- `git diff 9aec8aca0..HEAD`, with `--stat`, `--numstat`, and per-commit `git log --stat`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` (exit 0)
- `env PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>` (exit 0)
- `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check` in the item worktree (exit 0; P1 and P2 passed)
- Reviewer probes that dot-source `Invoke-PhaseGate.ps1` and call `Invoke-PhaseGate` with a scratch item root: absent folder 0, run with a failing clone 3, empty folder 0, wrongly named file 1, failed result 1; control with the earlier listing on an empty folder 1
- `sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six files of the cycle 1 selection>` (exit 0)
- `sha256sum` of the script copies
- Reads of the JaCoCo, JUnit, and LCOV files
