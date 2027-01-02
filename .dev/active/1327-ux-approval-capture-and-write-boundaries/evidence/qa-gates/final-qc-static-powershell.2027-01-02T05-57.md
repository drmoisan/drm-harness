# final-qc-static-powershell (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-57
Command: sh SCRATCH/issue-1327-r3-gate-static.sh r4final (the PowerShell steps of the table) and sh SCRATCH/issue-1327-r3-static.sh -List <the 19 changed files>
EXIT_CODE: 0
Output Summary: Final-QC static stages for PowerShell on the tree that goes to review: every step exited 0 with 0 findings, no generation drift, and no file rewritten.

Head: 1fa1f566587b823bc54120cccf0f1e0c6c8d7802

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format | `Invoke-PoshQCFormat` with a non-writing WriteFile seam (check mode, every PoshQC-scanned file) | 0 | 0 files need formatting |
| Lint | `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` (every PoshQC-scanned file) | 0 | files=1285 findings=0 |
| Format and lint by path | format check and analyzer of the 19 PowerShell files that the cycle changed, each named by path (8 hook files below dot folders and 11 test files) | 0 | 0 drift, 0 findings |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 | 1113 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| Type check | not applicable for PowerShell | n/a | n/a |
| Architecture boundary | the repository defines no architecture-boundary command | n/a | n/a |
| Contract (generator check) | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | harness-generation: no drift |

No step rewrote a file; `git status --short` was empty after the steps.
