Timestamp: 2027-01-01T10-28
Command: sh SCRATCH/issue-1292-static.sh -ListFile <every *.ps1 of `git diff --name-only origin/main...HEAD`>
EXIT_CODE: 0
Output Summary:
- Scope: 18 PowerShell files (12 hook files on four surfaces, 1 test helper, 5 test suites).
- Format (Invoke-Formatter with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`): EXIT_CODE: 0; 0 files changed.
- Lint (Invoke-ScriptAnalyzer with the same settings): EXIT_CODE: 0; 0 findings in every file.
- Type check: N/A for PowerShell. Python and TypeScript static stages: N/A, no such file changed.
- Repository-wide run on the same code content (after [P3-T3]): `Invoke-PoshQCFormat`, EXIT_CODE: 0, no change; `Invoke-PoshQCAnalyze`, EXIT_CODE: 0, 0 findings; `Invoke-PoshQCLeakScan`, EXIT_CODE: 0, 0 failures; `Invoke-HarnessGeneration.ps1 -Check`, EXIT_CODE: 0, no drift.
- `Invoke-PhaseGate.ps1 check`: EXIT_CODE: 0, P1 passed.
