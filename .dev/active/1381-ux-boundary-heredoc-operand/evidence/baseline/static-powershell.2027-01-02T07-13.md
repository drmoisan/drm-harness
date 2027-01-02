# Static PowerShell baseline (issue #1381)

Timestamp: 2027-01-02T07-13
Command: sh SCRATCH/issue-1381-static.sh (Invoke-Formatter output compared with the file content, without a write, and Invoke-ScriptAnalyzer, both with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: 8 files checked; 0 files differ from the formatter output; 0 analyzer findings. git status --porcelain lists no change. Type checking is not applicable to PowerShell.

Files: ux-write-boundary-command-structure.ps1 and ux-write-boundary-command.ps1 in .claude/hooks and .codex/hooks; ux-write-boundary-command-structure.Tests.ps1, ux-write-boundary-command.PlainForms.Tests.ps1, and enforce-ux-write-boundary.Tests.ps1 in tests/scripts/claude-hooks; enforce-ux-write-boundary.Tests.ps1 in tests/scripts/codex-hooks.
