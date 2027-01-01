# Final QC static: PowerShell (P4-T2, #1007)

Timestamp: 2027-01-01T01-46
Command: sh SCRATCH/issue-1007-static-ps.sh tests (Invoke-Formatter comparison, then Invoke-ScriptAnalyzer, both with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`)
EXIT_CODE: 0
Output Summary: eight files checked in one pass; no format difference, no analyzer finding, and no file changed.

Files: `DiscoveryRootGrant.psm1` and `DiscoveryAuthorization.psm1` in `.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, and `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/`; `DiscoveryRootGrant.Tests.ps1` and `DiscoveryAuthorization.Tests.ps1` in `tests/scripts/claude-lib/discovery-validation/`.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format check | `Invoke-Formatter -ScriptDefinition <text> -Settings <pssa settings>` compared with the file text, no write | 0 | 0 files differ |
| Analyze | `Invoke-ScriptAnalyzer -Path <file> -Settings <pssa settings> -Severity Error, Warning, Information` | 0 | 0 |

The repository-wide `Invoke-PoshQCFormat -Root` and `Invoke-PoshQCAnalyze -Root` runs of the P3 gate passed on the same content (1140 files, 0 rewritten, 0 findings).
