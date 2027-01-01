# Static Baseline - PowerShell (P0-T1)

Timestamp: 2026-12-31T02-19
Command: pwsh -NoProfile -File SCRATCH/issue-1294-ps-static.ps1 (Invoke-Formatter check and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file, then Invoke-PoshQCLeakScan -Root <worktree>)
EXIT_CODE: 0
Output Summary:
- In-scope files: .claude/lib/blast-radius/BlastRadiusScheduling.psm1, .claude/lib/parallel-drift/ParallelDrift.psm1, .claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1, .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1, .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1
- Invoke-Formatter check: exit 0; findings 0
- PSScriptAnalyzer: exit 0; findings 0
- Invoke-PoshQCLeakScan: exit 0; findings 0 (PASS)
