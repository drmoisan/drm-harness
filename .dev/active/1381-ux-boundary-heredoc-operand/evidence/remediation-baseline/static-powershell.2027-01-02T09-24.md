# Static PowerShell baseline, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-24
Command: sh SCRATCH/issue-1381-r1-static.sh (Invoke-Formatter output compared with the file content, without a write, and Invoke-ScriptAnalyzer, both with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: 5 files checked; 0 files differ from the formatter output; 0 analyzer findings. git status --porcelain lists no change to these files. Type checking is not applicable to PowerShell.

Phase 0 baseline of this cycle: evidence/baseline/pester.2027-01-02T07-22.md (43838 tests, 0 failed, 13 skipped; repo-wide line coverage 97.31 percent). No test suite was run for this task.

Files: ux-write-boundary-command.ps1 in .claude/hooks and .codex/hooks; ux-write-boundary-command.PlainForms.Tests.ps1 and enforce-ux-write-boundary.Tests.ps1 in tests/scripts/claude-hooks; enforce-ux-write-boundary.Tests.ps1 in tests/scripts/codex-hooks.
