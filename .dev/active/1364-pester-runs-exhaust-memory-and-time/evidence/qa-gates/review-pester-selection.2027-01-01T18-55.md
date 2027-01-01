# Reviewer Pester selection run, second review (issue #1364)

Timestamp: 2027-01-01T18-55
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/powershell/PoshQC tests/scripts/claude-runtime/scoped-coverage-wording.Tests.ps1 -Coverage`
EXIT_CODE: 0
Output Summary: 617 tests in 37 files, 0 failed, 7 skipped, 22.3 s. The coverage report of the sync check was written 75 seconds before commit `2b15d7f89`, so the freshness check of the review hook treats it as stale. This run replaces it. The figures of the changed modules are the same as in the sync check.

| Module | Covered | Percent |
|---|---|---|
| `PoshQC.Parallel.psm1` | 217 / 222 | 97.75 |
| `PoshQC.ParallelCoverage.psm1` | 108 / 109 | 99.08 |
| `PoshQC.ParallelSchedule.psm1` | 66 / 66 | 100.00 |
| `PoshQC.Testing.psm1` | 220 / 233 | 94.42 |
| `PoshQC.psm1` | 54 / 61 | 88.52 |

The uncovered lines are the same as well. The total of a selection run is not a repository-wide figure.

The reviewer read the JUnit and coverage reports of the sync check before this run replaced them.
