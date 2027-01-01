# PowerShell Static Baseline ([P0-T1])

Timestamp: 2026-12-31T23-05
Command: sh SCRATCH/issue-1287-static.sh (PowerShell 7: Invoke-Formatter comparison, then Invoke-ScriptAnalyzer, over tests/scripts/claude-runtime/ with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: 57 PowerShell files checked; 0 files with format drift; 0 analyzer findings.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format check | Invoke-Formatter -Settings pssa.settings.psd1, compared with the file text; no file written | 0 | 0 |
| Lint | Invoke-ScriptAnalyzer (1.25.0) -Settings pssa.settings.psd1 | 0 | 0 |
| Type check | not applicable to PowerShell | - | - |

Python is not a changed language, so no Python static baseline is taken.
