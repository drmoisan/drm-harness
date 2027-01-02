# Static PowerShell baseline (issue #1386)

Timestamp: 2027-01-02T12-59
Command: `pwsh -NoProfile -File SCRATCH/issue-1386-static.ps1 -Root <worktree> -ListFile SCRATCH/issue-1386-modlist.txt` (non-writing comparison of `Invoke-Formatter` output with the file text, then `Invoke-ScriptAnalyzer` 1.25.0; both with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`)
EXIT_CODE: 0
Output Summary: 18 PowerShell files that the plan marks as modified; 0 files differ from the formatter output; 0 analyzer findings. Type checking is not applicable for PowerShell. `git status --porcelain` listed no path after the run.
