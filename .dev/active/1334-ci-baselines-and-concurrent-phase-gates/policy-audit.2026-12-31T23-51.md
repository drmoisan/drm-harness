# Policy Audit: CI baselines and concurrent phase gates (Issue #1334)

- Timestamp: 2026-12-31T23-51
- Branch: feature/ci-baselines-and-concurrent-phase-gates-1334 (PR #1349, open)
- Reviewed head: cd4a76efb1d48428e859cd3cd09ff85451f2bc66
- Base: origin/main, merge base 4b22c27b750af71025c8acc0ffd8bb72f7852fc8
- Work mode: full-feature (AC sources: `spec.md` and `user-story.md`)
- Policies applied: `CLAUDE.md`, `AGENTS.md`, `.claude/rules/general-code-change.md`, `general-unit-test.md`, `quality-tiers.md`, `tonality.md`, `powershell.md`, `typescript.md`

## Executive Summary

This is the re-audit of the full branch diff after remediation cycle 2. The diff holds 115 paths: 66 added, 49 modified, none deleted. The branch reads the Phase 0 baseline of CURRENT-cadence suites from CI, adds `Invoke-PhaseGate.ps1` to run a phase gate's unit stage on a fixed commit in a separate checkout, and updates the contract, executor, orchestrate, and review text with their mirrors.

**Since the audit of 5402fb457,** the branch merged main, commit e319b8a93 fixed finding F10, and commit cd4a76efb refreshed the CI baselines and corrected the pull request number in ledger entry 0018. Outside the feature folder, the branch's own commits change only the four script copies, one new test file, and the ledger entry.

**F10 is fixed in the code; its CI proof is pending.** The reviewer re-ran the tests on the reviewed head: 189 of 191 lines of the script are covered (98.95%), against 173 of 190 before. New lines covered at 98.95% raise a repository figure of 97.15%, so the script can no longer lower it. The comparison at S9 must still confirm this.

No open finding prevents completion except the S9 checks. Verdict: PASS.

**Owner condition.** The owner approved the change provided that no test, coverage threshold, review, or CI check is dropped and a failed gate still blocks the pull request. Judgment: met, with these consequences for the owner to know.

- No test title, threshold, review step, or workflow is removed, and a failed gate result still makes `check` exit 1.
- The no-drop coverage comparison for pester and pytest is made at S9, after the pull request opens. F10 is an example: it was found by that comparison and stopped completion.
- A Pester coverage drop visible only on Linux is not compared with a baseline. The spec states this.

## Rejected Scope Narrowing

None. The caller asks for the full branch diff.

## Evidence Location Compliance

PASS. The diff holds no path under `artifacts/`, and `validate_evidence_locations.py --root` exited 0. All evidence is under the feature folder's `evidence/{baseline,other,qa-gates,regression-testing,remediation-baseline}/`.

## 1. General Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Location mirrors production | PASS | New tests are under `tests/scripts/claude-skills/test-execution-policy/` and `tests/scripts/claude-runtime/`. |
| Independence, isolation, determinism | PASS | Each case builds in-memory state with a fake process, clock, wait, and lock. The entry case restores the console error writer in `finally`. |
| No temporary files, processes, or network | PASS | The new file mocks the write, remove, and existence commands and replaces the process start. |
| Scenario completeness | PASS | The runner is tested for exit codes 0, 1, and 75, the limit with and without captured output, a wait that throws, and four environment cases. |
| Tests assert behavior | PASS | Every new case asserts a result, a call order, written text, or parsed text. |
| No production coverage exclusion | PASS | The diff changes no exclusion setting and no `.push-down-manifest.json`. |

### 1.1 Coverage Requirements

The root `CLAUDE.md` states no coverage threshold, so the defaults govern: lines 85%, and branches 75% where the tool measures them. The Pester coverage file on disk came from a later ledger-only run and showed no coverage of the changed script, so the reviewer re-ran the cycle's Pester selection, with the four `TestCadence` test files added.

| Language | Changed files | Verdict | Evidence |
|---|---|---|---|
| PowerShell | 2 production scripts (4 copies each), 6 test files | PASS | Total: CI run 53050181071 of the previous head, lines 97.13%, and `evidence/qa-gates/final-pester.2026-12-31T21-20.md`, lines 97.05%. New `Invoke-PhaseGate.ps1` at the reviewed head: 98.95% (189 of 191). Modified `TestCadenceTier.psm1`: 99.64% (280 of 281), equal to its baseline. Both from `artifacts/pester/powershell-coverage.xml`. |
| TypeScript | 1 source, 1 test | PASS | `extensions/drm-harness/coverage/lcov.info`: lines 97.73%, branches 95.26%. Modified `push-down-shared-layer.ts` 100%. No TypeScript path changed since that run. |
| Python | 0 | not applicable | CI baseline of the merge base: lines 98%, branches 95.49%. |
| C# | 0 | not applicable | No C# file changed. |

### 1.2 Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `evidence/baseline/jest-extension.2026-12-31T18-28.md` (97.73% lines, 95.26% branches)
- TypeScript post-change coverage artifact: `evidence/qa-gates/final-jest-extension.2026-12-31T21-30.md` (97.73% lines, 95.26% branches)
- PowerShell baseline coverage artifact: `evidence/baseline/ci-baseline.pester.2026-12-31T23-43.md` (97.15% lines, CI on Windows)
- PowerShell post-change coverage artifact: `evidence/qa-gates/remediation-gate.cycle2.2026-12-31T23-40.md` (changed script), `evidence/qa-gates/final-pester.2026-12-31T21-20.md` (97.05% lines, local on Linux)
- Per-language comparison summary: see `### 1.2.1 Per-Language Coverage Comparison`

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.15% lines (CI). Post-change: 97.05% lines (local, before cycle 2). Change: the platforms differ, so this is not judged as a drop; the CI drop to 97.13% was F10, its cause is removed, and S9 compares CI with CI. New/changed-code coverage: 98.95% and 99.64% lines. Disposition: PASS. Evidence: `evidence/qa-gates/remediation-gate.cycle2.2026-12-31T23-40.md`, `evidence/baseline/ci-baseline.pester.2026-12-31T23-43.md`, `evidence/qa-gates/ci-coverage-gate.pester.2026-12-31T23-20.md`.
- TypeScript: Baseline: 97.73% lines, 95.26% branches. Post-change: 97.73% lines, 95.26% branches. Change: no drop. New/changed-code coverage: 100% lines and branches. Disposition: PASS. Evidence: `evidence/baseline/jest-extension.2026-12-31T18-28.md`, `evidence/qa-gates/final-jest-extension.2026-12-31T21-30.md`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 14 | 34649 full; 925 in this review | 34631 pass, 0 fail, 18 skip; 925 pass, 0 fail | 97.15% lines | 97.05% lines | 98.95% lines |
| TypeScript | 2 | 7376 | 7375 pass, 0 fail, 1 skip | 97.73% lines, 95.26% branches | 97.73% lines, 95.26% branches | 100% lines |
| Python | 0 | N/A | N/A | N/A | N/A | N/A |
| C# | 0 | N/A | N/A | N/A | N/A | N/A |

## 2. General Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Design, reuse, separation of I/O | PASS | One optional parameter was added to the process runner. No caller passes it, and the script entry still passes only the argument list. |
| Error handling | PASS | Both write commands stop on an error, as the earlier .NET calls did. One minor gap remains (code review F2). |
| File size | PASS, with one Warning | `Invoke-PhaseGate.Tests.ps1` has 748 lines, above the 700-line advisory (code review F9). The script has 506 and the new test file 376. The size baseline is unchanged. |
| Process-reduction ledger | PASS | Entry 0018 lists every changed path outside the feature folder, checked by script. Its reductions carry `reduction: 0018`. The pull request number is now 1349. |
| Generated files and mirrors | PASS | Reviewer run of `Invoke-HarnessGeneration.ps1 -Check`: no drift. The four copies of each script have equal SHA-256. |
| Merge of main | PASS | The merge commit has no conflict resolution. The feature diff contains no path from the merged items. |
| Contract-skill budget | PASS | The contract skill is unchanged since the previous audit: 0 net lines. |
| Dependencies | PASS | None added. |
| Tier classification | PASS | `remediation-gate.cycle2` reports the quality-tiers check passed. |
| Modified workflow needs green run | not applicable | No workflow, action, or benchmark path changed. |
| Documentation surface check | not applicable | `docs/documentation-estate/docs-profile.json` is absent. |
| Tone | PASS | The added text is neutral. |

## 3. Language-Specific Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| PowerShell format, analysis | PASS | `remediation-gate.cycle2`: 0 files rewritten, 0 findings, leak scan 0 failures. |
| PowerShell functions | PASS | The new parameter is typed and described in the help. No suppression added. |
| TypeScript format, lint, types | PASS | `remediation-gate.cycle2`: exit 0 for all four commands. |

## 4. Language-Specific Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Pester conventions | PASS | Data-driven cases with rule identifiers and marked sections. |
| Test-purity hook | PASS | The hook denies the sleep command name in any Pester file, a mock included. The executor followed it: the name is absent from the file, the hook is unchanged, and the deviation is recorded. |
| Existing assertions | PASS | `Invoke-PhaseGate.Tests.ps1` did not change in cycle 2, and its 85 cases pass. |

## 5. Test Coverage Detail

Two lines of `Invoke-PhaseGate.ps1` are uncovered, as the gate evidence states:

- Line 55, the default process start. Running it would start a process.
- Line 480, the default wait. The hook permits neither running nor mocking its command.

Tests check the parsed text of both: one command, the correct target, and the received argument. The inputs allow three such lines.

## 6. Test Execution Metrics

| Suite | Result | Source |
|---|---|---|
| pester (reviewer run on the reviewed head, 13 files) | 925 pass, 0 fail, 0 skip; exit 0; 106 s | launcher run ending 23:50Z; JUnit file read |
| pester (cycle 2 gate, nine files) | 323 pass, 0 fail; 134 s | `remediation-gate.cycle2` |
| pytest and jest-extension (cycle 2 gate) | 45 pass; 53 pass; 0 fail | `remediation-gate.cycle2` |
| pester, pytest, jest-extension (full) | 34631, 17147, and 7375 pass; 0 fail | the three `final-*` artifacts, before cycles 1 and 2 |
| CI on the previous head b4d13fe62 | every check passed | run 53050181071 |

No full local suite has run on the reviewed head. CI runs the full suites on it, and S9 requires them to pass.

## 7. Code Quality Checks

Format, lint, and type results are read from `remediation-gate.cycle2`, which ran them over the whole repository on the tree of commit e319b8a93. Later commits change only Markdown. They were not re-run.

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| PowerShell format and analysis | pass | 0 findings | cd4a76efb | `remediation-gate.cycle2` |
| PowerShell tests | pass | lines at least 97.15% expected, not measured locally | cd4a76efb | Reviewer selection on the head; run 53050181071 on the previous head |
| TypeScript format, lint, types | pass | 0 findings | cd4a76efb | `remediation-gate.cycle2` |
| Extension tests | pass | lines 97.73%, branches 95.26% | cd4a76efb | `final-jest-extension` |
| Python format, lint, types | pass | 0 findings | cd4a76efb | `remediation-gate.cycle2` |
| `quality-checks7 / Code Quality & Tests (3.13)`, with `Enforce Python coverage thresholds` | pass | lines 98%, branches 95.49% | cd4a76efb | CI baseline of the merge base; no Python file changed |

CI run 53057512679 for this head was still running when this audit was written; no completed job had failed.

## 8. Gaps and Exceptions

| ID | Severity | Finding | Action |
|---|---|---|---|
| PA-NB-5 | Non-blocking | Required result 2 of the inputs says that the default seams are exercised with mocked commands. The default wait is not. The substance is met: the hook forbids that mock, required result 3 allows the uncovered line, and its text is checked (code review F11). | None. |
| PA-NB-6 | Non-blocking | `origin/main` moved to 3a23b49db after the baselines were refreshed. It merges without conflict. Its changes can affect the CI figure, because pull request CI tests the merge with main. | If `compare` exits 1 at S9, apply the advanced-main rule of the orchestrate skill. |
| PA-NB-7 | Non-blocking | The refreshed baseline files omit the elapsed seconds that the first ones record (code review F12). | Add them when the files are next written. |
| PA-NB-3 | Non-blocking | `Invoke-PhaseGate.Tests.ps1` is above the 700-line advisory (code review F9). | Split it when it next grows. |
| PA-NB-1 | Non-blocking | The concurrent gate took 810 s against 804 s inline. The benefit is not established. | Send the figures to the owner, as AC-17 requires. |

## 9. Summary of Changes

One cadence value, one new script, one push-down exception, contract and skill text with mirrors and bundles, two pack-manifest entries, ledger entry 0018, three new and four changed test files, and the feature folder.

## 10. Compliance Verdict

PASS. There is no blocking finding, so no remediation inputs were written. F10 is resolved in the code. AC-6 and AC-23 are pending CI and are not findings. If `compare` or CI fails at S9, that result is a new finding.

## Appendix A: Test Inventory

- New: `Invoke-PhaseGate.Tests.ps1`, `Invoke-PhaseGate.DefaultSeams.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`
- Changed: `Invoke-TestCadence.Tests.ps1`, `TestCadenceTier.Tests.ps1`, `runtime-tier-ledger.Tests.ps1`, `push-down-shared-layer.test.ts`

## Appendix B: Toolchain Commands Reference

- `git diff 4b22c27b7..HEAD` and `git diff 5402fb457..HEAD`, with `--stat`, `--numstat`, and `--name-status`; `git merge-tree --write-tree HEAD origin/main`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` (exit 0)
- `env PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>` (exit 0)
- `sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <13 files>` (exit 0)
- `gh pr view 1349`, `gh run view` for runs 53050181071, 53053650425, and 53057512679
- `sha256sum` of the script copies; reads of the JaCoCo, JUnit, and LCOV files
