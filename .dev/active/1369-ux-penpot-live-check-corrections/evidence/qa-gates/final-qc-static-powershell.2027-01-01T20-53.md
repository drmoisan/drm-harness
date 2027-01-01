# Final QC static checks, PowerShell (restart after the hook fix)

Timestamp: 2027-01-01T20-53
Command: sh SCRATCH/issue-1369-final-static.sh
EXIT_CODE: 0
Output Summary:
- changed PowerShell files: UxPenpotJournal.psm1 and its bundle copy, UxPenpotReadBack.Tests.ps1, UxPenpotRunbook.Tests.ps1, and the Codex preimplementation gate hook and its bundle copy
- format (Invoke-PoshQCFormat): exit 0, 0 findings; the SHA-256 of each changed file and git status --porcelain are identical before and after
- analyzer (Invoke-ScriptAnalyzer with the repository settings): exit 0, 0 findings
- leak scan (Invoke-PoshQCLeakScan): exit 0, 0 failures
- type check: not applicable for PowerShell
- head: 7066f9bd7
