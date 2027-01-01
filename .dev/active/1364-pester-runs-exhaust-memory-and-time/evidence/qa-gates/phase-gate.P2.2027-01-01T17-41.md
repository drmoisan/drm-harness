# Phase gate P2 (issue #1364)

Timestamp: 2027-01-01T17-41
Command: static stages in the order of the table, then the launcher over the union of the selections of P2-T1 to P2-T4
EXIT_CODE: 0
Output Summary: one clean pass. Pester 1,902 passed, 0 failed, 7 skipped, in 12.25 s; pytest 204 passed.

| Stage | Exit code | Result |
|---|---|---|
| PoshQC format | 0 | no file rewritten |
| PoshQC analyzer | 0 | no finding |
| Analyzer on the 19 changed PowerShell files | 0 | no finding |
| Leak scan | 0 | 0 failures |
| Generator `-Check` | 0 | no drift |
| Black, Ruff, Pyright (one file) | 0 | no finding |
| Pester selection | 0 | 1,902 passed, 7 skipped |
| pytest selection | 0 | 204 passed |

The launcher timed out in the queue 10 times (exit 75) before it admitted the two runs, because other worktrees held the lock.
