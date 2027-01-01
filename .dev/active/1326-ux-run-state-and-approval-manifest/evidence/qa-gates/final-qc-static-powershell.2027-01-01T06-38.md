# Final QC static: PowerShell

Each step ran from a PowerShell 7 script under SCRATCH that imports the branch copy of scripts/powershell/PoshQC/PoshQC.psd1.
Head: 8d28ab1c583ca9037e751036b28d4ae3d1eff174 (merge of the integration tip)

Timestamp: 2027-01-01T06-36
Command: Invoke-PoshQCFormat -Root . with a WriteFile seam that writes nothing (read-only format check)
EXIT_CODE: 0
Output Summary: 1180 files checked, 0 need formatting; finding count 0 (Phase 0: 0).

Timestamp: 2027-01-01T06-36
Command: Invoke-ScriptAnalyzer -Path <each of the 1180 files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
EXIT_CODE: 0
Output Summary: 1180 files analyzed; finding count 0 (Phase 0: 0).

Timestamp: 2027-01-01T06-38
Command: Invoke-PoshQCLeakScan -Root .
EXIT_CODE: 0
Output Summary: 1018 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.

Type check: not applicable to PowerShell. Working tree after the steps: git status --porcelain empty.
