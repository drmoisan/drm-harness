# PowerShell static baseline (P0-T1)

Timestamp: 2026-12-31T20-25
Command: mcp__drm-harness__run_poshqc_format (scan folders .claude/hooks, extensions/drm-harness/resources/claude-customizations/.claude/hooks, tests/scripts/claude-hooks); Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file (sh SCRATCH/issue-1301-analyze.sh)
EXIT_CODE: 0

Output Summary:
- Formatter: the MCP result reports ok=true and carries no exit code or output. Tree observation: `git status --porcelain` was empty before and empty after the run, so no tracked file was rewritten.
- Analyzer findings: `.claude/hooks/enforce-model-routing-receipt-records.ps1` 0.
- Analyzer findings: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1` 0.
- Analyzer findings: `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` 0.
