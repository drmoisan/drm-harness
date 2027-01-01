# Coverage and test counts against the baseline (issue #1364)

Timestamp: 2027-01-01T18-14
Command: script in SCRATCH over the merged reports of P0-T2 and P3-T4 (full runs in this worktree)
EXIT_CODE: 0
Output Summary: no covered line is lost and no file is lower. Line coverage is 97.16 percent before and 97.17 percent after. The test count grows by the 132 added cases.

## Lines

| Figure | Before | After |
|---|---|---|
| Measured lines, whole repository | 55,145 | 55,365 |
| Covered lines, whole repository | 53,578 (97.16 percent) | 53,798 (97.17 percent) |
| Unchanged source files | 526 | 526 |
| Measured lines of unchanged files | 54,679 | 54,679, the same set |
| Lost covered lines in unchanged files | | 0 |
| Added covered lines in unchanged files | | 2 |
| Files with lower coverage | | none |

- Added lines: `.claude/hooks/enforce-parallel-drift-gate-helpers.ps1` lines 130 and 165. The one test that failed in the baseline for lack of a `python` command covers them, and it passes now.
- Ten other lines have one more covered command. Each holds several commands that different shards execute; the new report unites them, and the earlier merge took the largest count of one shard.

## Changed modules

| File | Before | After | Uncovered lines |
|---|---|---|---|
| `PoshQC.Parallel.psm1` | 173 / 177 (97.74 percent) | 217 / 222 (97.75 percent) | the process start (unchanged), and the default stop seam, one call |
| `PoshQC.ParallelCoverage.psm1` | new | 108 / 109 (99.08 percent) | the default logger |
| `PoshQC.ParallelSchedule.psm1` | new | 61 / 61 (100 percent) | none |
| `PoshQC.Testing.psm1` | 215 / 228 (94.30 percent) | 220 / 233 (94.42 percent) | the same 13 lines as before |
| `PoshQC.psm1` | 54 / 61 (88.52 percent) | 54 / 61 (88.52 percent) | the same 7 lines as before |

No changed line that was covered is uncovered. The live check of the limit stop executed the default stop seam.

## Tests

| Figure | Before | After |
|---|---|---|
| Tests in the merged JUnit report | 36,880 | 37,012 |
| Passed, failed | 36,856, 1 | 36,989, 0 |
| Skipped, not run | 19, 4 | 19, 4 |

36,880 plus 132 added cases is 37,012: `PoshQC.ParallelSchedule` 38, `scoped-coverage-wording` 22, `PoshQC.ParallelLimits` 20, `PoshQC.ParallelCoverage` 19, `PoshQC.ParallelCoverageReport` 16, `PoshQC.ParallelCoverageSwitch` 12, `PoshQC.TestingDisableCoverage` 5.

Two names differ, and both tests are still present:

- PR06: its title says "the output of a shard" in place of "a shard report".
- `new-claude-worktree-session.Tests.ps1`, "composes 'worktree add <path> -b <branch>'": Pester fills `<path>` from a variable that an earlier file left in the same process, so the printed name depends on the files of the batch. The file is unchanged.
