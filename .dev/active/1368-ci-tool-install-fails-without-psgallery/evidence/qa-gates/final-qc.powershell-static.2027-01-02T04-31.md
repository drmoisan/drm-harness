# Final QC, PowerShell static (P3-T1)

Timestamp: 2027-01-02T04-31
Command: mcp run_poshqc_format; mcp run_poshqc_analyze (both: workspace_root = <worktree>, scan_folders = scripts/powershell/PoshQC, extensions/drm-harness/resources/powershell/PoshQC, tests/scripts/powershell/PoshQC, tests/scripts/workflows); pwsh -NoProfile -Command "Import-Module <worktree>/scripts/powershell/PoshQC/PoshQC.psd1 -Force; Invoke-PoshQCLeakScan -Root <worktree>"
EXIT_CODE: 0
Output Summary:
- format: ok=true; no finding or rewrite count is printed; git status --porcelain was clean before and after, so no file was rewritten.
- analyze: ok=true; the tool prints no finding count, so none is recorded.
- leak scan: exit 0; "1081 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures". One warning: the configured scan folder tests/powershell does not exist.
- type check and architecture-boundary stages: not applicable to PowerShell.
- Deviations (main-session decision): format and analyze cover the four scan folders that hold the changed files, not the repository, and record an ok flag instead of a finding count. CI job "poshqc / PowerShell QC static" is the later repository-wide verification.
