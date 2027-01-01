# Code Review: CI baselines and concurrent phase gates (Issue #1334)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`
**Base Branch:** `main`
**Head Branch:** `feature/ci-baselines-and-concurrent-phase-gates-1334`
**Review Type:** Re-review after light remediation cycle 1 (head 5402fb457)

---

## Executive Summary

The review covers the full branch diff. The reviewer read the script, the `.claude` contract, agent, and skill text, the TypeScript change, the changed existing tests, and the cycle 1 fix with its tests, and probed the script on a real folder. The mirrors were judged by hash, the generator check, and the parity tests. The ledger body and the wording test are unchanged since the first review, which read them in full. F1, the only blocking finding of the first review, is resolved. The implementation follows the spec.

**What changed:** CURRENT suites take their Phase 0 baseline from CI, and S9 compares CI with CI. `Invoke-PhaseGate.ps1` runs a gate's suites on a fixed commit in a reused shared clone and records a result that `check` judges. Since the first review, one line of that script changed, and four test cases were added.

**Top 3 risks:**
1. The benefit of the concurrent gate is not shown by the one measurement.
2. The no-drop comparison for pester and pytest happens after the pull request opens.
3. A damaged dependency record disables the concurrent gate until someone deletes the file by hand (F2). Gates then run inline.

**PR readiness recommendation:** **Go.**

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1` | F9: whole file, 748 lines | The file is above the 700-line advisory tier. | Split it by `Describe` block when it next grows. | 52 lines remain before the 800-line limit. | Logical line count at the reviewed head. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F2: `Invoke-PhaseGateInstall`, read of `dependencies.json` | If the run is killed while it writes this record, the invalid JSON makes every later run exit 3. Nothing resets the record, because only a failed checkout or clean removes the clone marker. | Treat an unreadable record as empty, so the dependencies are installed again. | The concurrent gate stays unavailable for the whole repository until someone deletes the file by hand. Gates still run inline. | Code inspection. |
| Minor | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F3: `Invoke-PhaseGateInstall`, `poetry install --no-interaction` | The reused `.venv` keeps packages that a later lockfile no longer lists. | Use the Poetry form that removes unlisted packages. | A test that needs a removed package could pass in the gate checkout. The final QA loop runs in the item worktree and CI in a clean one, so the exposure is limited. | Code inspection; `git clean` keeps `.venv`. |
| Minor | `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` | F4: `Get-TestCadenceCadence`, CURRENT row | `resolve` reports `ci-merge-base` for every CURRENT suite, including `jest-extension` and Codex, `integration_only`, and fast-mode runs, which the contract keeps on a local baseline. | In a follow-up, let `resolve` report the local baseline for those cases. | The tool output and the contract disagree. AC-1 specifies this value and the contract text governs, but a reader of the tier evidence alone would skip a local baseline with no S9 comparison behind it. | `TestCadenceTier.psm1` line 304; `## Phase 0 Requirements` of the contract. |
| Minor | `.claude/skills/feature-review-workflow/SKILL.md` | F5: step 5 and step 8; also `.claude/agents/feature-review.md` and `powershell-qa-gate` | These texts still require FAIL for a drop against the `Phase 0 baseline`, while the new sentence says that a local figure below a CI figure is not a finding. | Refer to the new sentence where the older rule is stated. | A later reviewer or executor could apply the older rule and report a false drop. | Text search of the head. |
| Info | `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` | F6: `Open-PhaseGateCheckoutLock`, `Invoke-PhaseGateRun` | The 60-minute limit includes waiting for other items' gates on the same repository. | Watch for timeouts when several items run together. | A gate can time out without a fault of its own. This fails closed and is specified. | Spec, `run` rules; one pester union took 575 s. |
| Info | `evidence/other/concurrent-gate-measurement.2026-12-31T20-07.md` | F7: comparison section | The gate was 6 s slower than its inline equivalent, with about 80 s of useful overlap under the normal single lock. | Give the figures to the owner with the pull request. | The spec asks for this if the gate is slower. | The cited file. |
| Info | `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md` | F8: `## Summary` | `Merge commit: pending (PR #1334)` gives the issue number as the pull request number. | Correct it when the pull request exists. | The ledger should identify the merge. | File inspection. |

F2 to F8 carry over from the first review; the code and text they name are unchanged. None needs a change before the pull request.

### Resolved since the first review

- **F1**, default `ListResult` of `Invoke-PhaseGate`: the listing now pipes the files to `ForEach-Object { $_.Name }`, so an empty folder gives no name. Reviewer probe: a run with a failing clone exits 3 and leaves no file, and `check` then exits 0; the earlier listing gives exit 1 on an empty folder. A wrongly named file and a failed result still give exit 1.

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

- Exit codes 0, 1, 2, 3, and 75 are distinct. F2 is the exception found.

### TypeScript implementation audit

- One data entry was added to `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS`. No type or behavior changed.

---

## Test Quality Audit

The 85 script cases check process starts, argument passing, time limits, and states precisely. The new `IPG-DEFAULT-LISTING` cases run `check` with the fake and the default listing over the same files and require the same exit code and text, so the difference that hid F1 now fails a test. They mock `Test-Path` and `Get-ChildItem` and create no file.

### Reviewed test and QA artifacts

- `Invoke-PhaseGate.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`, and the four changed test files
- `evidence/qa-gates/final-*`, `phase-gate.P1` to `P3`, `scope-and-coverage`, and `self-review`
- `evidence/regression-testing/f1-default-listing.*` and `evidence/other/task-check.cycle1.P0-T1.*`; the JUnit file confirms 282 tests with no failure and the four new cases passed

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
| Error handling remains explicit | PASS | Each exit code has a message or a recorded status; F2 is minor. |
| Configuration / path handling is safe | PASS | The clone path is the state directory plus a hash. |

---

## Verdict

Go. No Blocker, one Warning, four Minor, and three Info findings.
