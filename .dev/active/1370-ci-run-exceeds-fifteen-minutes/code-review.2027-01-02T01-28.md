# Code Review: CI run exceeds fifteen minutes (#1370)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
**Base Branch:** `origin/main` (merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec`)
**Head Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370` (`d249a4473275ba045ff22e5e2f3b379a41806f07`)
**Review Type:** Re-audit after the CI runs, full branch diff

---

## Executive Summary

The branch changes 85 files. Both PowerShell test jobs use the concurrent runner, which gains an outer shard, a batch-size parameter, and a list file that the child processes read. Every CI job gets a 15-minute limit.

The code, the workflows, and the tests are unchanged since the last review, and no blocking defect is known. Two full CI runs succeeded in 12.9 and 12.4 minutes, so F2 is resolved.

**Top 3 risks:**
1. The test step of shard 1 took 556 seconds in one run, and the run limit is 720 seconds. A slow runner can stop this shard. The spec accepts this, and the failure is clear.
2. One test file sets the time of shard 1 (513 and 444 seconds).
3. After a failed test, no merged JUnit file exists for that job; the child logs hold the details. The spec accepts this.

**PR readiness recommendation:** **Go.** Push the final head and merge only after its CI run succeeds.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `.github/workflows/_poshqc.yml` | Jobs `shard` (1) and `static` | W1. AC14 is not met: shard 1 took 9.9 and 8.7 minutes, and static took 8.6 and 9.0 minutes. Not blocking. | Keep AC14 open. Measure again after #1307 merges. | The spec says that a missed target is reported and stays open. The slow file is out of scope, and the branch does not edit the static steps. | Job times of runs 53226154563 and 53227625574 |
| Warning | Pull request #1373 | Description, `GitHub Auto-close` | W2. The merge closes #1370 while AC14 is open. #1307 covers the slow test file but not the static job, so nothing tracks that part. The description also still says that the 15-minute target is not proven. Not blocking. | Open a follow-up issue for AC14 that includes the static job, link it in the description, and add the two measured runs. | An open criterion needs an owner after the issue closes. | Pull request description; text of #1307 |
| Info | `.dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/qa-gates/ci-full-runs.2027-01-02T01-24.md` | AC14 | The text names #1307 as the condition for AC14. That is necessary but not sufficient, because the static job also exceeds the target on slow runners. | State this in the follow-up issue. | Accuracy of the record. | Static step times of 25 runs |
| Info | `config/poshqc-shard-weights.json` | Whole file | Test files that #1298 added have no weight and use the median. | Refresh after #1307. | The README states this behavior; only the time is affected. | Last review |

No covered file reaches the 700-line tier.

### Findings of the earlier reviews

| Finding | Status | Evidence |
|---|---|---|
| F1 | Resolved | Second review. |
| M1 | Resolved | Second review. |
| F2 | Resolved | Runs 53226154563 and 53227625574 succeeded and contain `0f78c3bee`, the latest commit outside the feature folder. |

---

## Implementation Audit

### Runner

- All invalid combinations throw before the first seam is called, including an explicit index of 0.
- The manifest is written before the registry key, the list file, and the first child.
- The list file is written once, after the folder of batch 1 exists. Its path is quoted in the child command.
- The registry key is created with one call, so a mock of `Test-Path` cannot affect it. It does nothing outside Windows.
- A full run has the same child command as before, and it writes no list file (PS02 and PS07).
- `Get-PoshQCParallelShardArgument`, whose parameter was replaced, is internal and has one caller.

### Workflows

- The matrix, job names, check names, and existing artifact names are unchanged.
- Both steps end with the runner's exit code. The log artifacts do not match the download pattern of the merge job.
- The run limit (12 minutes) is below the job limit (15 minutes). Outside the PowerShell jobs, the longest job in five earlier runs took 10.9 minutes.
- The contract test starts at `ci.yml` and detects a missing, too large, or fractional limit, and a new job.

### Shard weights

The first review recalculated all 1008 medians from the source runs: no difference above 1 ms. The file has not changed since.

---

## Test Quality Audit

- The updated workflow tests keep their strictness: exact folder list, one runner call, and the exit statement as the last line.
- RS07 now forbids a direct Pester import or call. RS06 and RS08 pin the version range for the children.
- PS15 shows that the command length does not depend on the number of files.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Recorded leak scan: 0 failures |
| No unsafe process or command construction | PASS | Quoted list path; no file name in the command |
| Input validation at boundaries | PASS | OS03 to OS05 and SB03 |
| Workflow permissions unchanged | PASS | Diff read |
| No test or check removed | PASS | CI comparison per test file: 46 added tests, no other difference; 19 and 8 skipped tests before and after |

---

## Research Log

No external research was required.

---

## Verdict

No correction of the branch is needed. W1 and W2 do not block the merge.
