Timestamp: 2027-01-02T01-24
Command: gh api repos/drmoisan/drm-harness/actions/runs/<run>/jobs, and the JUnit and coverage artifacts of the runs
EXIT_CODE: 0
Output Summary: two full CI runs on pull request #1373 succeeded in 12.9 and 12.4 minutes. AC10 to AC13 are met. AC14 is not met and stays open.

Times are minutes. Span is from the start of the first job to the end of the last. Queue is the longest wait of one job for a runner.

| Run | Head | Event | Jobs | Span | Queue | Shards 1 to 6 | Static | Linux | Merge |
|---|---|---|---|---|---|---|---|---|---|
| 53217345447 (before: merge base 33276909d) | 33276909d | push | 38 | 24.3 | 1.6 | 15.1, 17.4, 13.5, 19.4, 13.9, 18.1 | 4.5 | 16.3 | 2.2 |
| 53226154563 | d5167d987 | pull_request | 38 | 12.9 | 1.9 | 9.9, 7.4, 5.8, 5.0, 4.5, 6.8 | 8.6 | 6.1 | 2.0 |
| 53227625574 | b3d24b8ce | pull_request | 38 | 12.4 | 1.4 | 8.7, 5.6, 6.1, 4.0, 4.5, 5.0 | 9.0 | 7.1 | 2.1 |

- AC10: 38 jobs before and after, with the same names.
- AC11: Windows 38,806 tests against 38,760; the difference is the 46 added tests, in 3 added files. Linux 20,366 in both. 0 failures. The completeness and count checks passed.
- AC12: 55,207 covered and 1,527 missed lines against 55,187 and 1,527 (97.31%). `PoshQC.Parallel.psm1` 234 of 239, `PoshQC.ParallelCoverage.psm1` 112 of 113, `PoshQC.ParallelSchedule.psm1` 65 of 65.
- AC13: both runs are below 15 minutes.
- AC14, open:
  - Shard 1 took 9.9 and 8.7 minutes, because `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` alone took 513 and 444 seconds (414 in the merge-base run). One file runs in one process. Issue #1307 reworks this file, so #1307 must merge before this criterion can be met.
  - Static took 8.6 and 9.0 minutes. This change does not edit its steps. Its analyzer step takes 196 to 282 seconds on some runners and 408 to 439 seconds on others, on this branch and on branches without this change (run 53207650655: 429 seconds).
