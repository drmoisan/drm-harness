# Final QC static, PowerShell (issue #1385, P2-T2)

Timestamp: 2027-01-02T15-17
Command: pwsh -NoProfile -File SCRATCH/issue-1385-static.ps1 (Invoke-Formatter in check mode and Invoke-ScriptAnalyzer, each with the repository settings, over the 56 PowerShell files that this branch or the merge changed)
EXIT_CODE: 0
Output Summary: formatter exit code 0, 0 files to rewrite; analyzer exit code 0, 0 diagnostics. PowerShell has no type check. No type, lint, or format error.
Pass type: full
Tier: CURRENT
Restart reason: none (first pass)
Trigger files: none
Head: 919fa1b0c314a77ce85e1ef6ee9920d129db4185

- `git status --porcelain` is empty before and after the formatter, which runs in check mode and writes no file, so the file hashes before and after are equal.
