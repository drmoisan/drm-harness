# PowerShell static baseline (P0-T1)

Timestamp: 2026-12-31T16-02
Command: sh SCRATCH/issue-1288-static-p0.sh (pwsh: Invoke-Formatter -ScriptDefinition per file compared with file text; Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:
- Files: .claude/lib/blast-radius/BlastRadiusAccess.psm1, tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1, tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1, tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
- Invoke-Formatter check: exit 0, finding count 0 (no file differs from its formatted text)
- PSScriptAnalyzer: exit 0, finding count 0
