# Static baseline: PowerShell

Each step ran from a PowerShell 7 script under SCRATCH that imports the branch copy of scripts/powershell/PoshQC/PoshQC.psd1. The files are the PoshQC scan set, which holds `.claude/hooks`, `.claude/lib`, `.codex/hooks`, and `tests/scripts`.

Timestamp: 2027-01-01T10-03
Command: Invoke-PoshQCFormat -Root . with a WriteFile seam that writes nothing (read-only format check)
EXIT_CODE: 0
Output Summary: 1182 files checked, 0 need formatting; finding count 0.

Timestamp: 2027-01-01T10-03
Command: Invoke-ScriptAnalyzer -Path <each of the 1182 files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
EXIT_CODE: 0
Output Summary: 1182 files analyzed; finding count 0.

Timestamp: 2027-01-01T10-05
Command: Invoke-PoshQCLeakScan -Root .
EXIT_CODE: 0
Output Summary: 1020 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.
