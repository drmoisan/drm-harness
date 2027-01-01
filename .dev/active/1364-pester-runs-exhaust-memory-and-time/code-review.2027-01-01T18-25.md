# Code Review: Pester runs exhaust memory and time (Issue #1364)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1364-pester-runs-exhaust-memory-and-time`
**Base Branch:** `main`
**Head Branch:** `bug/pester-runs-exhaust-memory-and-time-1364`
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The reviewer read the full code, test, and contract diff at head `ec9c8fd11`, the Pester 6.2.0 functions that the change calls, the review hook, the launcher entry, and the evidence, and repeated the coverage and test-count comparisons from the raw files.

**What changed:**
A scoped run measures coverage only with `-Coverage` and always deletes earlier merged coverage files. A run with coverage lists the tracer points once, each worker traces them, and the runner unites the hits. The files run in batches with one process each. A polling loop applies a duration limit, a progress limit, and a memory check.

**Correctness assessment:**
The merged report equals the union of the raw hits for all 55365 lines. No covered line of an unchanged file is lost. No path was found in which a run without coverage leaves a report that the review hook accepts as its result. The loop ends in every state.

**Top 3 risks:**
1. The 20-minute default ends a healthy full run on a machine with one worker (Minor).
2. The memory check cannot see the demand of batches that start in the same poll (Minor).
3. Coverage depends on five internal Pester functions. A missing one stops the run by name; a changed meaning would not be detected by that check.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `DurationLimitMinutes = 20`; `Get-PoshQCParallelWorkerCount` | The limit does not depend on the worker count. The full suite needs about 1,815 s of test time. A machine with two or three logical processors gets one worker, so a healthy full run there needs about 30 minutes and is always stopped. The log line names the limit but not the parameter that changes it. | In a follow-up, name `-DurationLimitMinutes` in the stop message, or scale the default with the worker count. | A user of a small machine or container would see exit code 1 on every full run. Not blocking: the spec fixes 20 minutes, the target machine needs 530 s, and the launcher accepts the parameter. | Sum of the 20 worker times in `shard.log`; source read. |
| Minor | `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | Start loop of `Invoke-PoshQCParallelSchedule` | The memory is read before each start, but all free workers are filled in one poll, before the new processes allocate memory. With 2.1 GB available, four batches start at once. | In a follow-up, start at most one further batch per poll when the available memory is near the reserve, or subtract an expected amount for each start. | The check protects later batches and not the first group. Not blocking: D7 defines this check, and the measured run kept 12,986 MB available. | Reviewer probe with a constant 2.1 GB: four starts before the first wait. |
| Minor | `scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1` | `Stop-PoshQCParallelProcess` | The stop ends the process tree that exists at that moment. A process whose own parent has already exited belongs to another parent and survives. | State this limit in the function help. | AC-17 speaks of the worker and its child processes, and these are ended. The remaining process does not delay the next run, because every wait has a limit. | Reviewer probe: a tree of a shell and two children was ended completely; a detached grandchild survived. |
| Info | `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | `InitializeCoverage` call | The limits are checked only after the preparation, so the preparation itself is counted but cannot be interrupted. | None required. | It runs in the runner, reads files only, and took 16 to 33 s. | PL10; `pester` and `scoped-measurements` artifacts. |
| Info | `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` | Help of `Invoke-PoshQCParallelTest`, description | One help line is much longer than the lines around it. | Re-wrap it when the file is next edited. | Readability only. | Diff read. |
| Info | `tests/scripts/dev-tools/new-claude-worktree-session.Tests.ps1` | Title of the `worktree add` case | The title contains a placeholder that Pester fills from a variable left by an earlier file, so the reported name depends on the batch. | Escape the placeholder in a later change. | The defect is older than this branch; the executor recorded it. | Comparison of the two JUnit reports. |

No Blocker or Major findings. No covered file reaches the 700-line advisory tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- A batch is the existing shard slice, so the completeness check proves each file ran once without new code.
- The report rejects a hits row that names no measured command and a missing hits file, so a damaged result cannot lower or raise coverage without an error.
- The key of a command is its path, line, and column. All 99763 points of the population have distinct keys.
- The tracer stop and the hits file are in `finally`, which covers the process exit that Pester performs after a failed test.
- The wait for an exited process is bounded. The earlier wait had no limit and could be held open by a process that a test left behind.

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

- The seven new Pester suites and the changed parts of `PoshQC.ParallelRunner.Tests.ps1` and `PoshQC.ParallelScoped.Tests.ps1`.
- `artifacts/pester/pester-junit.xml`: 37012 tests, 0 failures, 19 skipped as before.
- `evidence/regression-testing/fail-before.2027-01-01T16-52.md`: CS01 fails on the unchanged runner for the expected reason.

### Quality assessment prompts

- **Determinism:** simulated time advances one second for each poll.
- **Isolation:** no case replaces the tracer of the run that executes it.
- **Strength of changed assertions:** PR01, PR02, and PR06 are equal in strength to their earlier form. The other changes add seams only.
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

The implementation matches the specification, and no remediation cycle is required by this review. The Minor findings are suitable for a follow-up. CI on the pull request head remains the confirmation.
