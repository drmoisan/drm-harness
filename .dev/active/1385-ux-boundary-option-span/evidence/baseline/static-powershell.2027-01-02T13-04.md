# Static baseline, PowerShell (issue #1385)

Timestamp: 2027-01-02T13-04
Command: pwsh -NoProfile -File SCRATCH/issue-1385-static.ps1 (Invoke-Formatter in check mode and Invoke-ScriptAnalyzer, each with the repository settings, over the 35 existing PowerShell files of the Write Set)
EXIT_CODE: 0
Output Summary: formatter exit code 0, 0 files to rewrite; analyzer exit code 0, 0 diagnostics. Run at 2027-01-02T12-55 on head 9fb47273f.

- Tree state before and after the formatter: `git status --porcelain` is empty in both readings, and the SHA-256 values of the 35 files are equal.
- The four WORDS files of the Write Set do not exist yet.
