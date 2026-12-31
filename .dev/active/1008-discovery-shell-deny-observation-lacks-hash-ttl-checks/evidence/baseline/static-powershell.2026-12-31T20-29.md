# P0-T1 PowerShell static baseline (issue #1008)

Timestamp: 2026-12-31T20-24
Command: sh SCRATCH/issue-1008-static.sh
EXIT_CODE: 0
Output Summary: format drift 0 of 5 files; analyzer findings 0; line counts 501, 501, 501, 286, 326.

| Step | Command (inside the script, PowerShell 7) | Exit code | Findings |
|---|---|---|---|
| Format check (compare only, no write) | `Invoke-Formatter` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, compared with the file text | 0 | 0 files differ |
| Lint | `Invoke-ScriptAnalyzer` with the same settings | 0 | 0 |
| Type check | not applicable to PowerShell | n/a | n/a |

| File | Physical lines | SHA-256 |
|---|---|---|
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 501 | a8967bd11d7572553a91274fa3742aa73368ef1d8c2fcc374f54aa65698b57f6 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 501 | a8967bd11d7572553a91274fa3742aa73368ef1d8c2fcc374f54aa65698b57f6 |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` | 501 | a8967bd11d7572553a91274fa3742aa73368ef1d8c2fcc374f54aa65698b57f6 |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` | 286 | a6cd22c86c3811c20686749fac6bd2be9ca44ebb293a4d7f5adc6539047dfe0b |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` | 326 | 2685a6791c7e53b18477dc0d857dcd188a9ae4f0f90dd2368e4d6d2039b05ff1 |
