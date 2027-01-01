# Phase 0 static baseline: PowerShell (#1007)

Timestamp: 2027-01-01T01-05
Command: sh SCRATCH/issue-1007-static-ps.sh (Invoke-Formatter comparison, then Invoke-ScriptAnalyzer, both with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`)
EXIT_CODE: 0
Output Summary: six files checked; no format difference and no analyzer finding on the unmodified tree.

Files: `DiscoveryRootGrant.psm1` and `DiscoveryAuthorization.psm1` in `.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, and `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/`.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format check | `Invoke-Formatter -ScriptDefinition <text> -Settings <pssa settings>` compared with the file text, no write | 0 | 0 files differ |
| Analyze | `Invoke-ScriptAnalyzer -Path <file> -Settings <pssa settings> -Severity Error, Warning, Information` | 0 | 0 |
