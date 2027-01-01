# PowerShell static baseline

Timestamp: 2027-01-01T19-28
Command: sh SCRATCH/issue-1369-static.sh .claude/lib/ux-evidence/UxPenpotJournal.psm1 extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/UxPenpotJournal.psm1 tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1
EXIT_CODE: 0
Output Summary:
- format comparison (Invoke-Formatter output against file content, no write): 0 files differ
- Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1: 0 findings
- type checking: not applicable for PowerShell
- git status --porcelain lists no change to the three files
