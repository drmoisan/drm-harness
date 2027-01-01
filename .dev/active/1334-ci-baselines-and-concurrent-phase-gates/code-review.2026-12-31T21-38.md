# Code Review: CI baselines and concurrent phase gates (Issue #1334)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`
**Base Branch:** `main`
**Head Branch:** `feature/ci-baselines-and-concurrent-phase-gates-1334`
**Review Type:** Initial review

---

## Executive Summary

The reviewer read the full source and text diff and the tests, checked the evidence against the coverage and test files, and probed the new script. The implementation follows the spec except for one reproduced defect in `check`.

**What changed:** CURRENT suites take their Phase 0 baseline from CI, and S9 compares CI with CI. `Invoke-PhaseGate.ps1` runs a gate's suites on a fixed commit in a reused shared clone and records a result that `check` judges.

**Top 3 risks:**
1. The exit-3 inline fallback leaves `check` failing, which stops the item (F1, blocking).
2. The benefit of the concurrent gate is not shown by the one measurement.
3. The no-drop comparison for pester and pytest now happens after the pull request opens.

**PR readiness recommendation:** **No-Go** until F1 is fixed. The fix is one line plus tests and mirrors.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F1: line 468, default `ListResult` of `Invoke-PhaseGate`; effect in `Invoke-PhaseGateCheck` | For an existing folder with no JSON file, `(Get-ChildItem ...).Name` emits `$null`. `check` treats it as a file name and exits 1 with `PHASE_GATE_NOT_CLEAN:  names no phase`. A `run` that exits 3 creates the folder and then removes its only file, so this state follows every first exit 3. | Emit one name per file, for example `Get-ChildItem ... \| ForEach-Object { $_.Name }`. Add a case for the default listing on an empty folder, and one for `check` after an exit 3 with no earlier result. | The spec says that `check` exits 0 with no results and that exit 3 means the gate runs inline. The gate then passes inline, but `check` blocks the next gate, the final QA loop, and the pre-review commit. Agents may not delete a result to clear it, and here none exists, so the item halts. | Reviewer probe with a failing clone: `run exit: 3`, `files left: 0`, `check exit: 1`. An absent folder gives exit 0. The suggested listing returns 0 names for the empty folder and 2 for the real one. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F2: `Invoke-PhaseGateInstall`, read of `dependencies.json` | If the run is killed while it writes this record, the invalid JSON makes every later run exit 3. Nothing resets the record, because only a failed checkout or clean removes the clone marker. | Treat an unreadable record as empty, so the dependencies are installed again. | The concurrent gate stays unavailable for the whole repository until someone deletes the file by hand. Gates still run inline. | Code inspection. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F3: `Invoke-PhaseGateInstall`, `poetry install --no-interaction` | The reused `.venv` keeps packages that a later lockfile no longer lists. | Use the Poetry form that removes unlisted packages. | A test that needs a removed package could pass in the gate checkout. The final QA loop runs in the item worktree and CI in a clean one, so the exposure is limited. | Code inspection; `git clean` keeps `.venv`. |
| Minor | `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` | F4: `Get-TestCadenceCadence`, CURRENT row | `resolve` reports `ci-merge-base` for every CURRENT suite, including `jest-extension` and Codex, `integration_only`, and fast-mode runs, which the contract keeps on a local baseline. | In a follow-up, let `resolve` report the local baseline for those cases. | The tool output and the contract disagree. AC-1 specifies this value and the contract text governs, but a reader of the tier evidence alone would skip a local baseline with no S9 comparison behind it. | `TestCadenceTier.psm1` line 304; `## Phase 0 Requirements` of the contract. |
| Minor | `.claude/skills/feature-review-workflow/SKILL.md` | F5: step 5 and step 8; also `.claude/agents/feature-review.md` and `powershell-qa-gate` | These texts still require FAIL for a drop against the `Phase 0 baseline`, while the new sentence says that a local figure below a CI figure is not a finding. | Refer to the new sentence where the older rule is stated. | A later reviewer or executor could apply the older rule and report a false drop. | Text search of the head. |
| Info | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F6: `Open-PhaseGateCheckoutLock`, `Invoke-PhaseGateRun` | The 60-minute limit includes waiting for other items' gates on the same repository. | Watch for timeouts when several items run together. | A gate can time out without a fault of its own. This fails closed and is specified. | Spec, `run` rules; one pester union took 575 s. |
| Info | `evidence/other/concurrent-gate-measurement.2026-12-31T20-07.md` | F7: comparison section | The gate was 6 s slower than its inline equivalent, with about 80 s of useful overlap under the normal single lock. | Give the figures to the owner with the pull request. | The spec asks for this if the gate is slower. | The cited file. |
| Info | `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md` | F8: `## Summary` | `Merge commit: pending (PR #1334)` gives the issue number as the pull request number. | Correct it when the pull request exists. | The ledger should identify the merge. | File inspection. |

No covered file is at or above 700 lines, so there is no file-size Warning. The F1 tests may take `Invoke-PhaseGate.Tests.ps1` (689 lines) past the advisory; the hard limit is 800.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- A result is written as `running` before any checkout work, so a killed run cannot be read as a pass.
- Input is validated before any write. The suite must be configured, and the commit must be a full SHA in HEAD's history.
- The launcher runs from the clone, so outputs are separate and its lane and worker rules still apply.

#### API and safety notes

- Processes start without a shell and with an argument list.
- `git clean` and the forced checkout act only on the clone under the state directory. The clone is not a registered worktree.

#### Error handling and logging

- Exit codes 0, 1, 2, 3, and 75 are distinct. F1 and F2 are the exceptions found.

### TypeScript implementation audit

- One data entry was added to `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS`. No type or behavior changed.

---

## Test Quality Audit

The 81 script cases check process starts, argument passing, time limits, and states precisely. The listing fake returns an empty array where the real listing returns `$null`, so the fake hid F1.

### Reviewed test and QA artifacts

- `Invoke-PhaseGate.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`, and the four changed test files
- `evidence/qa-gates/final-*`, `phase-gate.P1` to `P3`, `scope-and-coverage`, and `self-review`

### Quality assessment prompts

- **Determinism:** fake clock, sleep, and lock.
- **Isolation:** state is built per case.
- **Speed:** no case waits.
- **Diagnostics:** compound checks state their reason.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection; leak scan reports 0 failures. |
| No unsafe subprocess or command construction | PASS | `Invoke-PhaseGateProcess` passes an argument list. |
| Input validation at boundaries | PASS | `ConvertTo-PhaseGateRequest`. |
| Error handling remains explicit | FAIL | F1. |
| Configuration / path handling is safe | PASS | The clone path is the state directory plus a hash. |

---

## Verdict

No-Go. One Blocker (F1), four Minor, and three Info findings.
