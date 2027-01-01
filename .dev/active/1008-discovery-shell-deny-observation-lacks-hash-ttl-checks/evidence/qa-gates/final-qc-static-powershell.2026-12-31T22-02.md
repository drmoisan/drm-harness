# P3-T1 final-QC static artifact, PowerShell (issue #1008)

Timestamp: 2026-12-31T22-02
Command: sh SCRATCH/issue-1008-static.sh -Fix
EXIT_CODE: 0
Output Summary: format changed 0 of 5 files; analyzer findings 0. Same as the P0-T1 baseline (0 drift, 0 findings).

| Step | Command (inside the script, PowerShell 7) | Exit code | Finding count | P0-T1 baseline |
|---|---|---|---|---|
| Format (write mode) | `Invoke-Formatter` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, written back when different | 0 | 0 | 0 |
| Lint | `Invoke-ScriptAnalyzer` with the same settings | 0 | 0 | 0 |
| Type check | not applicable to PowerShell | n/a | n/a | n/a |

Tree observation: `git status --porcelain` printed no entries before the format step and no entries after it.

| File | Lines (baseline to final) | SHA-256 |
|---|---|---|
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 501 to 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 501 to 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` | 501 to 517 | fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860 |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` | 286 to 289 | ff2e22f6e384ce85f92faab0a7a0a54cbb1625bf52d6240120d4a096d1714c43 |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` | 326 to 460 | d90c84d0ec98456dff48b2c49a82afc5e1c52b45ced1898b8fe7fa9009bf84db |
