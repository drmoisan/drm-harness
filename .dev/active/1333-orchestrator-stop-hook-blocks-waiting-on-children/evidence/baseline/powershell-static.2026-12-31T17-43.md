# Phase 0 baseline: PowerShell static checks (P0-T1)

Timestamp: 2026-12-31T17-41
Command: sh SCRATCH/issue-1333-static.sh baseline
EXIT_CODE: 0
Output Summary: all four repository-wide steps passed on the unmodified tree at the planning commit; total 121 seconds.

The script imports `scripts/powershell/PoshQC/PoshQC.psd1` from the item worktree and runs the steps below in order.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format check | `Invoke-PoshQCFormat -Root <worktree>`, with `git status --porcelain` before and after | 0 | 1138 files read, 0 rewritten, tree unchanged |
| Lint | `Invoke-PoshQCAnalyze -Root <worktree>` (repository PSScriptAnalyzer settings) | 0 | 0 |
| Leak scan | `Invoke-PoshQCLeakScan -Root <worktree>` | 0 | 0 failures (987 files; 81 findings, of which 79 exempt and 2 allowlisted) |
| Generator check | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

Note: the leak scan warned that the configured scan folder `tests/powershell` does not exist; this state precedes the change.
