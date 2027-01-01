# Code Review: Pester runs exhaust memory and time (Issue #1364)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1364-pester-runs-exhaust-memory-and-time`
**Base Branch:** `main`
**Head Branch:** `bug/pester-runs-exhaust-memory-and-time-1364`
**Review Type:** Second review, full branch diff

---

## Executive Summary

The reviewer reviewed the full branch diff against `main` (`c4c80d2b8`) at head `cb052939b`. The change since the first review at `ec9c8fd11` was read line by line and exercised in a simulation. Results for unchanged files were carried over from the first review.

**What changed:**
A scoped run measures coverage only with `-Coverage` and always deletes earlier merged coverage files. A run with coverage lists the tracer points once, each worker traces them, and the runner unites the hits. The files run in batches with one process each. A polling loop applies a duration limit, a progress limit, and a memory check. Since the first review, the memory check counts each running batch that started less than 30 seconds ago as 1 GB, and the stop message names the parameter of the limit.

**Correctness assessment:**
The new rule cannot cause a deadlock or an endless wait: a start is postponed only while another batch runs, the count of a batch ends after 30 seconds, and both limits are checked in each poll. Two of the three Minor findings of the first review are fixed.

**Top 3 risks:**
1. The 20-minute default still ends a healthy full run on a machine with one worker. The message and the documentation now name the parameter to raise.
2. A batch that needs more than 1 GB, or more than 30 seconds to reach its full size, is counted too low. In the measured full run four workers and the runner used 4,228 MB in total.
3. Coverage depends on five internal Pester functions. A missing one stops the run by name; a changed meaning would not be detected by that check.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | `Stop-PoshQCParallelProcess` | The stop ends the process tree that exists at that moment. A process whose own parent has already exited belongs to another parent and survives. | State this limit in the function help. | AC-17 speaks of the worker and its child processes, and these are ended. The remaining process does not delay the next run, because every wait has a limit. | Open from the first review; the function is unchanged. Probe of that review: a tree of a shell and two children was ended completely; a detached grandchild survived. |
| Info | `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | Help of `Invoke-PoshQCParallelSchedule`, line 94 | The new sentence was added without wrapping, so one help line has 150 characters. "Counts as 1 GB of the available memory" can also be read as an addition. | Wrap the line and write "is subtracted from the available memory as 1 GB", as `spec.md` D7 does. | Readability only. | Diff read. |
| Info | `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | Start loop | A new batch counts as 1 GB for its full 30 seconds, also after it has allocated that memory, so its demand can be counted twice for a short time. | None required. | The error is on the safe side and is limited to 30 seconds after the latest start. | Source read; SR06; reviewer simulation of 400 runs. |
| Info | `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `InitializeCoverage` call | The limits are checked only after the preparation, so the preparation itself is counted but cannot be interrupted. | None required. | It runs in the runner, reads files only, and took 16 to 33 s. | PL10; `pester` and `scoped-measurements` artifacts. |
| Info | `tests/scripts/dev-tools/new-claude-worktree-session.Tests.ps1` | Title of the `worktree add` case | The title contains a placeholder that Pester fills from a variable left by an earlier file, so the reported name depends on the batch. | Escape the placeholder in a later change. | The defect is older than this branch; the executor recorded it. | Comparison of the two JUnit reports. |

No Blocker or Major findings. No covered file reaches the 700-line advisory tier.

### Findings of the first review

| Finding | State at this head | Evidence |
|---|---|---|
| Duration limit does not depend on the worker count; message names no parameter (Minor) | Fixed by the recommended message; the default is kept, as the spec requires | SL05, PL05, `README.md`, parameter help |
| All free workers start in one poll (Minor) | Fixed | SR04, SR06 to SR08, `spec.md` D7, `README.md` |
| A detached grandchild process survives the stop (Minor) | Open, not blocking | Row above |
| One overlong help line in `PoshQC.Parallel.psm1` (Info) | Fixed | Diff read |

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- A batch is the existing shard slice, so the completeness check proves each file ran once without new code.
- The report rejects a hits row that names no measured command and a missing hits file, so a damaged result cannot lower or raise coverage without an error.
- The key of a command is its path, line, and column. All 99763 points of the population have distinct keys.
- The tracer stop and the hits file are in `finally`, which covers the process exit that Pester performs after a failed test.
- The wait for an exited process is bounded. The earlier wait had no limit and could be held open by a process that a test left behind.
- The memory rule reuses the running list, so a finished batch stops counting at once without further bookkeeping.

#### API and safety notes

- `Invoke-PoshQCTest` keeps its default. The two trace parameters are accepted only as a pair.
- `WorkerCount` in the result keeps its meaning. `Shards` now has one record per started batch.
- Worker arguments use the existing quoting function.

#### Error handling and logging

- A failed stop is logged and the other workers are still stopped.
- A stopped batch has no exit code, and the run returns 1.

### Python implementation audit

- Two entries are added to a typed tuple in one test file. No production code and no suppression.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- The sync check at the head: its merged JUnit report with 9841 tests in 190 suites, 0 failures, 7 skipped, and the coverage report of the same run.
- `evidence/qa-gates/review-pester-selection.2027-01-01T18-55.md`: reviewer run of the branch selection with coverage, 617 tests, 0 failures.
- `evidence/regression-testing/fail-before-post-review.2027-01-01T18-45.md`.
- The seven new Pester suites and the changed parts of `PoshQC.ParallelRunner.Tests.ps1` and `PoshQC.ParallelScoped.Tests.ps1`.
- First review: the JUnit report of the full run with 37012 tests, 0 failures, 19 skipped as before.
- `evidence/regression-testing/fail-before.2027-01-01T16-52.md`: CS01 fails on the unchanged runner for the expected reason.

### Quality assessment prompts

- **Determinism:** simulated time advances one second for each poll.
- **Isolation:** no case replaces the tracer of the run that executes it.
- **Strength of changed assertions:** PR01, PR02, and PR06 are equal in strength to their earlier form. SL05 still compares the complete message, and PL05 is stricter. SR04 keeps the 2 GB boundary and adds the value one byte below it. SR07, SR08, and the 3 GB case guard against counting too much. The other changes add seams only.
- **Diagnostics:** most assertions compare complete text or order.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | Existing quoting for each new argument. |
| Input validation at boundaries | PASS | Limits, points paths, hits rows. |
| Error handling remains explicit | PASS | No silent fallback that reports success. |
| Configuration / path handling is safe | PASS | Only two fixed files below the workspace root are deleted. |

---

## Research Log

No external research was required. The installed Pester 6.2.0 source was read.

---

## Verdict

The implementation matches the specification, and no remediation cycle is required by this review. The remaining Minor finding is suitable for a follow-up. CI on the pull request head remains the confirmation.
