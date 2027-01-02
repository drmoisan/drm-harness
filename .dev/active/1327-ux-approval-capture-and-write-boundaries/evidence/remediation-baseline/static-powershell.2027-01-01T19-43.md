# Remediation static baseline: PowerShell (issue #1327, cycle 2, [P0-T1])

Both steps ran from one PowerShell 7 script under SCRATCH (`sh SCRATCH/issue-1327-r1-static.sh`) with each file named by path, because the hook files lie below dot folders. No test suite ran.

Timestamp: 2027-01-01T19-43
Command: Invoke-Formatter -ScriptDefinition <file text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (check mode: the result is compared with the file text and nothing is written), for each of the seven files
EXIT_CODE: 0
Output Summary: 7 files checked, 0 with format drift.

Timestamp: 2027-01-01T19-43
Command: Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, for each of the seven files
EXIT_CODE: 0
Output Summary: 7 files analyzed, 0 findings.

## Per file

| File | Format drift | Analyzer findings | Lines |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 415 |
| `.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 415 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 415 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 415 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 0 | 0 | 453 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 361 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 392 |
