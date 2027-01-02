# Task Check P1-T1

Timestamp: 2027-01-02T14-10
Command: Invoke-Formatter comparison and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 on the three changed test files
EXIT_CODE: 0
Output Summary: format unchanged and zero analyzer findings for each file.

- Changed files: tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1, tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1, tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1.
- Test selection: the changed test files (rule: changed test files of the task). The run exits 1 by design; see evidence/regression-testing/fail-before.scripts.2027-01-02T14-10.md.
