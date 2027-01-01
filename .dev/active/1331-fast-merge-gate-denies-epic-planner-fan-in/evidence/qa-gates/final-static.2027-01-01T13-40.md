# Final static stages [P4-T1]

Timestamp: 2027-01-01T13-40
Command: sh SCRATCH/issue-1331-repostatic.sh (the commands of the table, in order)
EXIT_CODE: 0
Output Summary: zero findings and no drift. `git status --porcelain` is the same before and after the formatter run.

| Language | Step | Command | EXIT_CODE | Findings |
|---|---|---|---|---|
| PowerShell | Format | `Invoke-PoshQCFormat -Root .` | 0 | 0 files changed |
| PowerShell | Lint | `Invoke-PoshQCAnalyze -Root .` | 0 | 0 |
| PowerShell | Type check | none | N/A | PowerShell has no type checker |
| PowerShell | Leak scan | PoshQC leak scan | 0 | 0 failures in 1022 files |
| Python | Format | `poetry run black --check .` | 0 | 1081 files unchanged |
| Python | Lint | `poetry run ruff check .` | 0 | 0 |
| Python | Type check | `poetry run pyright` | 0 | 0 errors, 0 warnings |
| Generated files | Drift | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| Generated files | Drift | Codex agent variant generator `--check` | 0 | no drift |
