# Remediation static baseline: PowerShell (issue #1327, attempt 4, [P0-T1])

Both steps ran from one PowerShell 7 script under SCRATCH (`sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r4-p0-files.txt`) at niceness 15, with each file named by path, because the hook files lie below dot folders. No test suite ran.

Timestamp: 2027-01-02T04-42
Command: Invoke-Formatter -ScriptDefinition <file text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (check mode: the result is compared with the file text and nothing is written), for each of the seventeen files
EXIT_CODE: 0
Output Summary: 17 files checked, 0 with format drift.

Timestamp: 2027-01-02T04-42
Command: Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, for each of the seventeen files
EXIT_CODE: 0
Output Summary: 17 files analyzed, 0 findings.

## Per file

| File | Format drift | Analyzer findings | Lines |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 493 |
| `.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 493 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 493 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 493 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 307 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 327 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 307 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 327 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 0 | 0 | 493 |
| `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` | 0 | 0 | 291 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | 0 | 0 | 119 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` | 0 | 0 | 229 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 423 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 455 |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | 0 | 0 | 130 |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | 0 | 0 | 86 |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | 0 | 0 | 228 |
