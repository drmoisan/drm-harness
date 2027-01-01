# Phase gate P1 (issue #1364)

Timestamp: 2027-01-01T16-48
Command: static stages in the order of the table, then the launcher over the union of the selections of P1-T1 to P1-T4
EXIT_CODE: 0
Output Summary: one clean pass. Pester 571 passed, 0 failed, 7 skipped; pytest 46 passed.

| Stage | Exit code | Result |
|---|---|---|
| PoshQC format | 0 | no file rewritten |
| PoshQC analyzer | 0 | no finding |
| Analyzer on the 12 changed PowerShell files | 0 | no finding |
| Leak scan | 0 | 0 failures |
| Generator `-Check` | 0 | no drift |
| Black, Ruff, Pyright (one file) | 0 | no finding |
| Pester selection | 0 | 571 passed, 7 skipped |
| pytest selection | 0 | 46 passed |

The union equals the selection of P1-T4, and the static stages ran on the same tree before it. One run is therefore recorded in both artifacts.
