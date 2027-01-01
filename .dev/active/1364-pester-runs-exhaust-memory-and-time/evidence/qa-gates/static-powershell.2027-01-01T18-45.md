# Static checks after the first review: PowerShell (issue #1364)

Timestamp: 2027-01-01T18-41
Command: see the table
EXIT_CODE: 0
Output Summary: every check passes; the format step rewrote no file. No Python file changes.

| Check | Exit code | Findings |
|---|---|---|
| PoshQC format | 0 | 0 files rewritten |
| PoshQC analyzer | 0 | 0 |
| Analyzer with the repository settings on the 19 PowerShell files that differ from `origin/main` | 0 | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures (1,036 files, 82 findings: 80 exempt, 2 allowlisted) |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| `PoshQC.Parallel.psm1`, `PoshQC.ParallelSchedule.psm1`, and `README.md` against their bundle copies | 0 | identical |

No file under `.claude/` or `.codex/` changes in this step.
