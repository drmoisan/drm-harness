Timestamp: 2027-01-02T04-42
Command: pwsh -NoProfile -File SCRATCH/issue-1378-ps-check.ps1
EXIT_CODE: 0
Output Summary:
- Scope: scripts/ci/Select-PythonTestShard.ps1 and tests/scripts/ci/Select-PythonTestShard.Tests.ps1, settings scripts/powershell/PoshQC/settings/pssa.settings.psd1.
- Format check (Invoke-Formatter, the formatter of Invoke-PoshQCFormat, compared in memory; no write): exit 0, 0 findings. The formatter would change neither file.
- Analysis (Invoke-ScriptAnalyzer 1.25.0, severities Error, Warning, Information): exit 0, 0 findings in each file.
