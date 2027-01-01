# PowerShell formatting baseline (P0-T1)

Timestamp: 2026-12-31T20-24
Command: sh SCRATCH/issue-1230-static4.sh (Invoke-Formatter -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, output compared with the file text, no rewrite)
EXIT_CODE: 0
Output Summary: 4 files checked, 0 differ from the formatter output.

| File | Formatter output equals file text |
|---|---|
| .claude/lib/docs/DocsFinding.psm1 | yes |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1 | yes |
| tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1 | yes |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 | yes |

`git status --porcelain` after the step printed no line, so the four files are unchanged.
