# Static baseline [P0-T1]

Timestamp: 2027-01-01T11-18
Command: sh SCRATCH/issue-1331-repostatic.sh (the commands of the table, in order, on the unchanged tree at 7603242d5)
EXIT_CODE: 0
Output Summary: every static step passed with zero findings and no drift, and `git status --porcelain` was the same before and after the formatter run.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| PoshQC format | `Invoke-PoshQCFormat` (repository wide) | 0 | 0 files changed |
| PoshQC analyze | `Invoke-PoshQCAnalyze` (repository wide) | 0 | 0 |
| Pester leak scan | PoshQC leak scan | 0 | 0 failures (1014 files, 81 findings: 79 exempt, 2 allowlisted) |
| Black | `poetry run black --check .` | 0 | 0 (1081 files unchanged) |
| Ruff | `poetry run ruff check .` | 0 | 0 |
| Pyright | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| Harness generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | 0 drift |
| Codex agent variants | Codex agent variant generator `--check` | 0 | 0 drift |
