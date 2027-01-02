# Baseline: PowerShell static checks

Timestamp: 2027-01-01T19-45
Command: pwsh -NoProfile -File SCRATCH/issue-1298-files.ps1 -CheckOnly (Invoke-Formatter and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 on each .ps1 and .psm1 file under .claude/hooks/ and tests/scripts/claude-hooks/)
EXIT_CODE: 0
Output Summary:
- 482 files checked at HEAD 543b3046c.
- Format: 0 files would be rewritten.
- Analyze: 0 findings.
