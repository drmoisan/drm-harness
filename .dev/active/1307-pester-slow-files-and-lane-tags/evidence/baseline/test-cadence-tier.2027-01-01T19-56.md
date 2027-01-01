Timestamp: 2027-01-01T19-56
Command: Invoke-TestCadence.ps1 refresh; Invoke-TestCadence.ps1 resolve -Suite pester,pytest -Runtime claude; Invoke-TestCadence.ps1 baseline -Suite pester,pytest -Runtime claude; Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53187705660
EXIT_CODE: 0
Output Summary: Runtime tiers: pester=CURRENT pytest=CURRENT. Run 53187705660 is the green CI push run on merge base 245f8a0f1, which holds #1364. Both suites measure T6 (pester 1107 s, pytest 478 s) and stay at CURRENT with reason DIAGNOSTIC_FAILED. cadence.phase0_baseline is ci-merge-base and final_qa is local-full. baseline reports source ci-merge-base, reason CI_BASELINE_OK for pester (37853 passed, 0 failed, 97.3% lines). The separate diagnose command exits 1 for pester with the nine lane files and the outliers below.

# Pester outliers in merge-base run 53187705660

Seconds are testsuite times summed across shards, threshold 60 s.

| File | 53187705660 |
|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 333.5 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 255.0 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 126.1 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 113.6 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 113.2 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 110.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 108.8 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 99.3 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 86.3 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 83.8 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 75.6 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 71.0 |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | 67.4 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 62.0 |
