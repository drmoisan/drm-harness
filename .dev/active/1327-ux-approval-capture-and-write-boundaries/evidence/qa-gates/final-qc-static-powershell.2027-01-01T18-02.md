# Final-QC static artifact: PowerShell (issue #1327, [P7-T1])

Timestamp: 2027-01-01T18-01
Command: `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam; `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over every PoshQC-scanned file; `Invoke-PoshQCLeakScan`
EXIT_CODE: 0
Output Summary: Final pass of the final QA loop on commit 85b6a6360. Formatting: 1206 files, 0 needing format, exit 0. Analyzer: 1206 files, 0 findings, exit 0. Leak scan: 1042 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures, exit 0. The P0-T1 baseline recorded 1182 files with 0 findings and a leak scan of 1020 files with 0 failures; no finding beyond the baseline. The scan covers every PoshQC-scanned file, which includes every changed and new PowerShell file of this feature.

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format | `Invoke-PoshQCFormat` (non-writing `WriteFile` seam) | 0 | 0 files needing format of 1206 |
| Lint | `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 0 | 0 findings in 1206 files |
| Type check | not applicable for PowerShell | n/a | n/a |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 | 0 failures in 1042 files |

Restarts: the final QA loop was restarted twice, each time from its first step: after the first pass (failing Pester tests, `evidence/other/final-qa-restart.*.md`) and after the second pass (repo-wide PowerShell line coverage 0.0052 percentage points below the baseline, `evidence/other/final-qa-restart-2.*.md`). The figures above are those of the third pass.

## Log (host paths removed)

```text
STEP 2027-01-01T17-44 Invoke-PoshQCFormat with a non-writing WriteFile seam
files=1206 needing-format=0
EXIT 0
STEP 2027-01-01T17-44 Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (every PoshQC-scanned file)
files=1206 findings=0
EXIT 0
STEP 2027-01-01T17-45 Invoke-PoshQCLeakScan
Leak scan: 1042 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.
EXIT 0
```
