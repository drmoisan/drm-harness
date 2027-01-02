# Static baseline: PowerShell (issue #1377)

Timestamp: 2027-01-02T17-55
Command: `pwsh -NoProfile -File SCRATCH/issue-1377-static.ps1`, which runs the steps below through `scripts/powershell/PoshQC/PoshQC.psd1`
EXIT_CODE: 0

| Step | EXIT_CODE | Files | Findings |
| --- | --- | --- | --- |
| `Invoke-PoshQCFormat` (write mode) | 0 | 1351 | 0 files rewritten |
| `Invoke-PoshQCAnalyze` (PSScriptAnalyzer with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`) | 0 | 1343 | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 1168 | 82 matches: 80 exempt, 2 allowlisted, 0 failures |

Output Summary: no edit had been made before the run. The formatter changed no file: `git status --porcelain` was equal before and after the format run, and the write function was not called. The analyzer reports 0 findings. The leak scan warns that the configured folder `tests/powershell` does not exist.
