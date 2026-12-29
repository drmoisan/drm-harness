# Static baseline: PowerShell (P0-T1)

Timestamp: 2026-12-17T18-09
Command: format check without rewriting (`Invoke-Formatter -ScriptDefinition <file text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1`, output compared with the file text) and `Invoke-ScriptAnalyzer -Path tests/scripts/ci/NpmAuditGate.Tests.ps1 -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1`, run through a `sh` script under SCRATCH
EXIT_CODE: 0
Output Summary: Format check: 0 differences (file unchanged by the formatter). Invoke-ScriptAnalyzer: 0 findings. Scope: tests/scripts/ci/NpmAuditGate.Tests.ps1.

| Step | Exit code | Finding count |
|---|---|---|
| Format check (no rewrite) | 0 | 0 |
| Invoke-ScriptAnalyzer | 0 | 0 |
