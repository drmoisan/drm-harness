# Final QC static: PowerShell

Timestamp: 2026-12-17T02-30
Command: Invoke-ScriptAnalyzer -Path <folder> -Recurse -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (scripts/product-rename, tests/scripts/product-rename); mcp__drm-harness__run_poshqc_format with scan_folders scripts/product-rename and tests/scripts/product-rename
EXIT_CODE: 0
Output Summary: PSScriptAnalyzer reported 0 findings in both folders (baseline 0). The PoshQC format run returned ok and git status --porcelain was empty before and after, so the format run changed no tracked file. The MCP result carries no output, so ok proves only that the tool was invoked; the unchanged porcelain is the observation. Host: PowerShell 7.7.1, Pester 6.2.0, PSScriptAnalyzer 1.25.0.

| Step | Exit code | Finding count | Baseline |
|---|---|---|---|
| PSScriptAnalyzer scripts/product-rename | 0 | 0 | 0 |
| PSScriptAnalyzer tests/scripts/product-rename | 0 | 0 | 0 |
| PoshQC format (write mode) | 0 (tool ok) | 0 tracked changes | 0 |
