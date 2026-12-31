# Coverage comparison (P3-T3)

Timestamp: 2026-12-31T22-16
Command: read of artifacts/pester/powershell-coverage.xml from the P0-T2 and P3-T2 runs (python3 -I SCRATCH/issue-1301-cov.py)
EXIT_CODE: 0

| Measure | Baseline (P0-T2) | Post-change (P3-T2) | Result |
|---|---|---|---|
| Line coverage, `.claude/hooks/enforce-model-routing-receipt-records.ps1` | 100.00% (36/36) | 100.00% (38/38) | at or above 85% and not below baseline |
| Repo-wide line coverage | 97.07% (52059/53629) | 97.07% (52061/53631) | no drop |

Hit status of every statement line of `Get-ModelRoutingRecordsOnlyFileText` (covered / missed instructions):

| Statement | Covered | Missed |
|---|---|---|
| `Test-Path` guard returning `$null` | 3 | 0 |
| `$text = Get-Content ... -ErrorAction Stop` | 1 | 0 |
| `if ($null -eq $text) { return '' }` | 2 | 0 |
| `return [string]$text` | 1 | 0 |

Output Summary:
- All statements hit; no shortfall. PowerShell has no branch-coverage gate.
