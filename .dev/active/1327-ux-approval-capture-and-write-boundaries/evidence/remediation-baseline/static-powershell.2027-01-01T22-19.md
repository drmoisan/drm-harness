# Remediation static baseline: PowerShell (issue #1327, cycle 3, [P0-T1])

Both steps ran from one PowerShell 7 script under SCRATCH (`sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-p0-files.txt`) at niceness 15, with each file named by path, because the hook files lie below dot folders. No test suite ran.

Timestamp: 2027-01-01T22-19
Command: Invoke-Formatter -ScriptDefinition <file text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (check mode: the result is compared with the file text and nothing is written), for each of the fourteen files
EXIT_CODE: 0
Output Summary: 14 files checked, 0 with format drift.

Timestamp: 2027-01-01T22-19
Command: Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, for each of the fourteen files
EXIT_CODE: 0
Output Summary: 14 files analyzed, 0 findings.

## Per file

| File | Format drift | Analyzer findings | Lines |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 479 |
| `.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 479 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 479 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` | 0 | 0 | 479 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 306 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 326 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 306 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` | 0 | 0 | 326 |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 0 | 0 | 492 |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 406 |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 0 | 0 | 438 |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | 0 | 0 | 128 |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | 0 | 0 | 86 |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | 0 | 0 | 227 |
