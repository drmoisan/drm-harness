# Fail-before: changes after the first review (issue #1364)

Timestamp: 2027-01-01T18-39
Command: launcher `pester -TestPath` with `PoshQC.ParallelSchedule.Tests.ps1` and `PoshQC.ParallelLimits.Tests.ps1`, tests changed and modules unchanged
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 57 passed, 6 failed, each for the expected reason. After the change the same command exits 0 with 63 passed.

| Case | Result before the change |
|---|---|
| SR06, constant 2.1 GB | three batches start at 0 s; expected 0, 30, and 60 s |
| SR04, one byte less than 2 GB left after a new batch | the second batch starts at 0 s; expected 30 s |
| SR04, 2 GB available, with the new batch no longer counted | the second batch starts at 0 s; expected 30 s |
| SL05, duration and progress | the message does not name the parameter |
| PL05 | the message does not name the parameter |

SR07 (constant 6 GB), SR08 (a finished batch is not counted), and SR04 with 3 GB pass before and after the change. They guard against counting too much.
