# Final QC static checks, PowerShell

Timestamp: 2027-01-01T20-15
Command: sh SCRATCH/issue-1369-final-static.sh
EXIT_CODE: 0
Output Summary:
- changed PowerShell files: UxPenpotJournal.psm1, its bundle copy, UxPenpotReadBack.Tests.ps1, UxPenpotRunbook.Tests.ps1
- format (Invoke-PoshQCFormat): exit 0, 0 findings; the SHA-256 of each changed file and git status --porcelain are identical before and after
- analyzer (Invoke-ScriptAnalyzer with the repository settings): exit 0, 0 findings
- leak scan (Invoke-PoshQCLeakScan): exit 0, 0 failures
- type check: not applicable for PowerShell
- head: e60198697 (includes the integration merge 58d0bf8e8)
