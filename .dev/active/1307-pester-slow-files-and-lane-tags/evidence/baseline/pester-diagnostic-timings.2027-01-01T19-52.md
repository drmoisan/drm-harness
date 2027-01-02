Timestamp: 2027-01-01T19-52
Command: Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <each run id below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: pester still fails the diagnostic in all five runs that followed run 53097571034, including pull-request run 53182870088, whose tree holds the #1364 change. lanes is DIAGNOSTIC_LANE_IN_UNIT_RUN with the same nine files as before. outliers is DIAGNOSTIC_OUTLIER with files from the same fifteen-file set; no new file appears. The epic-state isolation guard is the slowest file in every run (355 to 655 s). parallel is PARALLEL_OK.

# Pester diagnostic over the five newest complete CI runs

Run 53182870088 is the pull-request run of #1366 (full run, CI shards on the merged tree of #1364). The other four are green push runs on main. The push run on 587957258 (53186836659) and the push run on the merge base 245f8a0f1 (53187705660) had not completed at this time. Seconds are testsuite times summed across shards; `-` means below the 60-second threshold in that run.

| File | 53182870088 | 53180129551 | 53130342968 | 53113133626 | 53107575740 |
|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 632.2 | 654.9 | 627.6 | 499.0 | 355.1 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 254.0 | 255.2 | 247.6 | 203.6 | 121.8 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 122.2 | 139.4 | 208.8 | 205.5 | 171.9 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 115.8 | 182.5 | 141.2 | 138.6 | 138.0 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 103.6 | 163.9 | 142.6 | 136.7 | 136.8 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 90.3 | - | 115.3 | 62.8 | - |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 78.6 | 111.2 | 81.0 | 64.8 | 74.5 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 84.2 | 108.5 | 87.4 | 71.0 | 81.5 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 66.4 | 101.4 | 74.0 | - | 68.9 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 71.3 | - | 85.3 | - | - |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | - | - | 83.6 | 74.9 | - |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 64.7 | - | 72.7 | - | - |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | - | 70.5 | - | - | - |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | - | - | 68.8 | - | - |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | - | 65.0 | - | - | - |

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
