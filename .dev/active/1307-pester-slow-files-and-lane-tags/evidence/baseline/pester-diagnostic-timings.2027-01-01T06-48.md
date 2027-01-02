Timestamp: 2027-01-01T06-48
Command: Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <each run id below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: On main 49c91879d (run 53097571034, newest green CI push run and the merge-base run) pester still fails the diagnostic: lanes DIAGNOSTIC_LANE_IN_UNIT_RUN with the same nine files as run 52841640722, outliers DIAGNOSTIC_OUTLIER with ten files. Five consecutive green main runs were diagnosed; fifteen distinct files were an outlier in at least one. Each run exits 1. parallel is PARALLEL_OK.

# Pester diagnostic over five main CI runs

Seconds are testsuite times summed across shards; `-` means the file was below the 60-second threshold in that run.

| File | 53097571034 | 53095935637 | 53084371080 | 53082194252 | 53075439845 |
|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 508.0 | 624.0 | 621.8 | 628.5 | 641.8 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 148.7 | 141.8 | 251.3 | 119.6 | 147.5 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 75.9 | 217.5 | 106.3 | 102.4 | 138.3 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 194.8 | 178.6 | 141.4 | 113.4 | 181.9 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 167.3 | 161.3 | 140.0 | 97.5 | 163.7 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 66.7 | 101.4 | 116.2 | 75.1 | 96.6 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 77.5 | 111.5 | 61.6 | 65.4 | 76.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 81.7 | 106.9 | 64.3 | 71.6 | 82.3 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 68.5 | 98.7 | - | - | 70.4 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | - | 70.5 | 88.7 | - | 68.3 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | - | - | 74.6 | - | - |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | - | 61.3 | 71.5 | 68.7 | 62.4 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | - | 70.2 | - | - | - |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | - | 68.4 | - | - | - |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 64.6 | 64.4 | - | - | 63.0 |

## Lane files in the unit run (identical in all five runs)

- `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1`
- `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1`
- `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`
- `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1`
- `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`
- `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1`
