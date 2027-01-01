# PSScriptAnalyzer baseline (P0-T2)

Timestamp: 2026-12-31T20-24
Command: sh SCRATCH/issue-1230-static4.sh (Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 -Severity Error,Warning,Information)
EXIT_CODE: 0
Output Summary: 4 files analyzed, 0 findings, so no rule name is recorded.

| File | Findings | Rule names |
|---|---|---|
| .claude/lib/docs/DocsFinding.psm1 | 0 | none |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1 | 0 | none |
| tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1 | 0 | none |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 | 0 | none |
