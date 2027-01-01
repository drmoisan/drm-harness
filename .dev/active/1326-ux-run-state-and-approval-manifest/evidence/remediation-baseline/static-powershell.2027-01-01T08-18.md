# Remediation baseline, cycle 2: PowerShell static stages

State: branch head 6d9316ad4 before any code or test edit. Each step ran from a PowerShell 7 script under SCRATCH that imports the branch copy of scripts/powershell/PoshQC/PoshQC.psd1.

Timestamp: 2027-01-01T08-16
Command: Invoke-PoshQCFormat -Root . with a WriteFile seam that writes nothing (read-only format check)
EXIT_CODE: 0
Output Summary: 1180 files checked, 0 need formatting; finding count 0.

Timestamp: 2027-01-01T08-16
Command: Invoke-ScriptAnalyzer -Path <each of the 1180 files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
EXIT_CODE: 0
Output Summary: 1180 files analyzed; finding count 0.

Timestamp: 2027-01-01T08-17
Command: Invoke-PoshQCLeakScan -Root .
EXIT_CODE: 0
Output Summary: 1018 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.
