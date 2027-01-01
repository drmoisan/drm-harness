Timestamp: 2027-01-01T06-21
Command: sh SCRATCH/issue-1291-static.sh -Gen -Path HOOK,HOOK-BUNDLE,PASS-DOWN-TESTS (Invoke-Formatter in memory without rewrite; Invoke-ScriptAnalyzer 1.25.0 with scripts/powershell/PoshQC/settings/pssa.settings.psd1; Invoke-HarnessGeneration.ps1 -Check)
EXIT_CODE: 0
Output Summary:
- Formatter check, without rewrite: exit 0; 0 of 3 files would change.
- PSScriptAnalyzer: exit 0; 0 findings in total.
- Generator `-Check`: exit 0; drift count 0 (`harness-generation: no drift`); drifted paths: none.
- Python static baseline: N/A - no Python file in the change.

| File | Formatted | Findings | Lines |
|---|---|---|---|
| `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | yes | 0 | 415 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | yes | 0 | 415 |
| `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1` | yes | 0 | 421 |
