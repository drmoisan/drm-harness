# powershell-static-final

Timestamp: 2026-12-31T17-23
Command: sh SCRATCH/issue-1288-static-final.sh (pwsh: Invoke-Formatter -ScriptDefinition per file compared with the file text, then Invoke-ScriptAnalyzer -Path per file, both with scripts/powershell/PoshQC/settings/pssa.settings.psd1; git status --porcelain before and after); sh SCRATCH/issue-1288-repo-static.sh (the same two checks over the repository)
EXIT_CODE: 0
Output Summary:
- Files (every .ps1 and .psm1 file in the diff from the merge base of origin/main and HEAD): .claude/lib/blast-radius/BlastRadiusAccess.psm1, extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1, tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1, tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1, tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1, tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1.
- Step 1 Invoke-Formatter: exit 0, finding count 0. git status --porcelain is identical before and after (empty in both), so the pass changed no file.
- Step 2 PSScriptAnalyzer: exit 0, finding count 0.
- Repository-wide confirmation: exit 0, 0 files would be formatted, 0 analyzer findings.
- Step 3 type check: not applicable to PowerShell. No Python or TypeScript file changed, so no static artifact applies to those languages.
- Restarts: none; the first pass was clean.
