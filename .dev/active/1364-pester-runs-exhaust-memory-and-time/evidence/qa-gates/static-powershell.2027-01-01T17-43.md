# Final static checks: PowerShell (issue #1364)

Timestamp: 2027-01-01T17-43
Command: see the table
EXIT_CODE: 0
Output Summary: every check passes; the format step rewrote no file, and every copy has the content of its source.

| Check | Exit code | Findings |
|---|---|---|
| PoshQC format | 0 | 0 files rewritten |
| PoshQC analyzer | 0 | 0 |
| Analyzer with the repository settings on the 19 changed PowerShell files | 0 | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures (1,027 files, 81 findings: 79 exempt, 2 allowlisted) |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| PoshQC folder against its bundle copy | 0 | identical, except `convert-poshqc-coverage.ps1`, which the bundle did not have before |
| Three skill texts against their bundle copies (`.agents` and `.claude`) | 0 | identical |
