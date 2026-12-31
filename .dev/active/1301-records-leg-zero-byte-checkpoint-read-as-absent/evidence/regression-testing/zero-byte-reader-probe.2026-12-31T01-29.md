# Zero-byte reader probe (orchestrator, preparation)

Timestamp: 2026-12-31T01-29
Command: pwsh -NoProfile -File SCRATCH/issue-1301-probe.ps1 (dot-sources .claude/hooks/enforce-model-routing-receipt-records.ps1 and calls Get-ModelRoutingRecordsOnlyFileText -Path SCRATCH/empty.json, a zero-byte file in SCRATCH, outside the repository)
EXIT_CODE: 0
Output Summary:
- isnull=True type=none len= (Get-ModelRoutingRecordsOnlyFileText on an existing zero-byte file returns $null)
- viaScriptblock isnull=True (the default -CheckpointTextReader scriptblock form also returns $null)
- rawnull=True (Get-Content -Raw on the zero-byte file emits nothing)
- PowerShell 7.7.1

Conclusion: the defect reproduces on the origin/main tip. The [string] cast of the empty Get-Content -Raw result yields $null when returned from the function, so an existing zero-byte checkpoint is read as absent. This settles the open question in research/research.2026-12-31T01-24.md (section "Critical Finding Up Front"): the mechanism stated in issue #1301 is confirmed, and a fail-before test row is feasible.
