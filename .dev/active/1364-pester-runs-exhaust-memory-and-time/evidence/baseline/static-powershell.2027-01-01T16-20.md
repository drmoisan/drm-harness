# Static baseline: PowerShell (issue #1364)

Timestamp: 2027-01-01T16-20
Command: see the table; run on the unchanged tree
EXIT_CODE: 0
Output Summary: every check passes; the format step rewrote no file.

| Check | Exit code | Findings |
|---|---|---|
| PoshQC format | 0 | 0 files rewritten |
| PoshQC analyzer | 0 | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures (1,020 files, 81 findings: 79 exempt, 2 allowlisted) |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

The format and analyzer commands skip `.claude/` and `.codex/` on this host. Changed files there are analyzed directly with the repository settings.
