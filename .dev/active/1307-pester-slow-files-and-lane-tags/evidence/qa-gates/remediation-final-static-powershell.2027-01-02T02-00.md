Timestamp: 2027-01-02T02-00
Command: SCRATCH/rem/static.sh: Invoke-Formatter with the repository settings in check-only mode over the Write Set, Invoke-PoshQCAnalyze over the repository, Invoke-PoshQCLeakScan; git status --porcelain before and after
EXIT_CODE: 0
Output Summary: at commit 863316dba: format would change 0 of 10 files, analyze has 0 findings, leak scan has 0 failures, git status is equal before and after.

| Step | Exit code | Findings |
|---|---|---|
| Format, check only | 0 | 0 files to change |
| Analyze, repository | 0 | 0 |
| Leak scan | 0 | 1061 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |

| File | Lines | Format |
|---|---|---|
| `tests/scripts/claude-hooks/EpicStateIsolation.SyntaxIndex.Helpers.ps1` | 220 | formatted |
| `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | 507 | formatted |
| `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | 422 | formatted |
| `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` | 75 | formatted |
| `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1` | 251 | formatted |
| `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` | 474 | formatted |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.SyntaxIndex.Tests.ps1` | 632 | formatted |
| `tests/scripts/claude-lib/blast-radius/BlastRadiusSpeedFirst.ModuleReadOnly.Tests.ps1` | 161 | formatted |
| `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | 385 | formatted |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | 385 | formatted |
