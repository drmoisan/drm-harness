# Scoped measurements and live checks (issue #1364)

Timestamp: 2027-01-01T18-14
Command: launcher `pester -TestPath <files>` with the options in the tables; a sampler in SCRATCH read the processes once per second
EXIT_CODE: 0 (1 for the limit stop, as expected)
Output Summary: every target is met. One file takes 3.0 s, five files 4.0 s, and 160 files 50.8 s without and 93.2 s with coverage. No covered line is lost.

## Time and memory

"Tree" is the peak RSS of the process tree, as in the before figures. Wall time includes up to 1 s of queue.

| Run | Wall time before | Wall time after | Longest test time of a worker | Tree before | Tree after | Workers plus runner after | Load mean (maximum) |
|---|---|---|---|---|---|---|---|
| One file, `CiChangeScope` (80 tests) | 97.3 s | 3.0 s | 0.6 s | 1,656 MB | 429 MB | 289 MB | 3.0 (3.0) |
| Five files (58 tests before and after) | 95.2 s | 4.0 s | 1.1 s | 5,591 MB | 919 MB | 785 MB | 3.2 (3.8) |
| 160 files without `-Coverage` | not possible | 50.8 s | 46.2 s | not possible | 3,073 MB | 2,911 MB | 5.6 (6.7) |
| 160 files with `-Coverage` | 175.2 s | 93.2 s | 55.9 s | 7,547 MB | 4,005 MB | 3,844 MB | 4.5 (5.1) |

- AC-23: 3.0 s minus 0.6 s of tests is 2.4 s. Target: at most 15 s. Met.
- AC-26: the five-file figures are in the table. The before figure belongs to the base content of these files. Two of them have new fixtures now, and the test count is 58 both times.
- The 160-file runs have 5,815 passed tests and 1 test not run, as in P0-T3.
- In the 160-file run with coverage, the preparation took 33 s.

## Live checks

| Check | Result |
|---|---|
| Coverage files after the one-file run (AC-02) | none; `artifacts/pester/` holds `pester-junit.xml` and `parallel/` only |
| Coverage files after the 160-file run with `-Coverage` (AC-03) | both are written |
| Five files with `-DurationLimitMinutes 0.02` (AC-17) | exit code 1; "The run was stopped at the duration limit of 0.02 minutes after 1 s. Unfinished batches: 1, 2, 3, 4. No merged artifact was written." |
| Workers after the limit stop | none |
| Process stop on a process with two child processes | 2 children before, 0 after |
| Coverage files after the limit stop | none |
| One-file run directly after the limit stop | exit code 0, 80 passed, 3.0 s |

## Comparison of the 160-file reports (AC-10)

| Figure | Value |
|---|---|
| Source files that the branch does not change | 526 in both reports |
| Measured lines of these files | 54,679 in both; the same set, with the same number of commands per line |
| Covered lines lost | 0 |
| Covered lines added | 0 |

One line has a higher command count: `.claude/hooks/validate-executor-output.ps1` line 363 (3 covered commands before, 4 now). It holds both branches of a condition, and different shards execute them. The earlier merge took the largest count of one shard; the new report unites the commands of all shards.
