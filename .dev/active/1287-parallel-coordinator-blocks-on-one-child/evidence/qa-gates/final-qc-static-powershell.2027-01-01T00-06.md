# Final-QC Static Artifact, PowerShell ([P4-T1])

Timestamp: 2027-01-01T00-06
Command: sh SCRATCH/issue-1287-static.sh (Invoke-Formatter comparison, then Invoke-ScriptAnalyzer, over tests/scripts/claude-runtime/ with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: 58 PowerShell files checked; 0 files with format drift; 0 analyzer findings; no file rewritten; the new suite has 258 physical lines, below 500.

| Step | Command | Exit code | Findings | [P0-T1] baseline |
|---|---|---|---|---|
| Format check | Invoke-Formatter -Settings pssa.settings.psd1, compared with the file text | 0 | 0 | 0 |
| Lint | Invoke-ScriptAnalyzer (1.25.0) -Settings pssa.settings.psd1 | 0 | 0 | 0 |
| Type check | not applicable to PowerShell | - | - | - |
| Line count | wc -l on the new suite | 0 | 258 lines | new file |

- File count: 58 against 57 at the baseline; the difference is the new suite.
- SHA-256 of the new suite before: f666761635d201f9c1dfa8eb8c8a78e343fc008cd0a4990ca714382ccd24a9f0
- SHA-256 of the new suite after: f666761635d201f9c1dfa8eb8c8a78e343fc008cd0a4990ca714382ccd24a9f0
