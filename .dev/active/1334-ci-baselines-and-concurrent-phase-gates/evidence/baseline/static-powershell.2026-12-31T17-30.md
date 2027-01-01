Timestamp: 2026-12-31T17-26
Command: pwsh -NoProfile -File SCRATCH/issue-1334-ps-static.ps1 (Invoke-PoshQCFormat -Root <W>, Invoke-PoshQCAnalyze -Root <W>, Invoke-PoshQCLeakScan -Root <W>, repository-wide, as in the CI static job)
EXIT_CODE: 0
Output Summary:
- Invoke-PoshQCFormat: exit 0; findings 0 (no file rewritten; working-tree diff identical before and after)
- Invoke-PoshQCAnalyze: exit 0; findings 0 ("PSScriptAnalyzer passed: no findings"; two transient engine errors were retried by the tool)
- Invoke-PoshQCLeakScan: exit 0; findings 0 (987 files, 0 failures)
- Invoke-HarnessGeneration.ps1 -Check: exit 0; findings 0 (no drift)
Duration seconds: 85
