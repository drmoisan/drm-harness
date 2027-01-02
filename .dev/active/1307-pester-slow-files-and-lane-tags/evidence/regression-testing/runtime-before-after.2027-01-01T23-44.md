Timestamp: 2027-01-01T23-44
Command: compiled from runtime-local-before, runtime-epic-state, the runtime-local-after records, the JUnit of CI run 53187705660, and the baseline evidence tables
EXIT_CODE: 0
Output Summary: one row per file. Every figure is from a real run; no cell is an estimate or a value computed under DD-6. The PR-head cells are pending CI.

CI columns are testsuite seconds with coverage on the CI host. Local columns are testsuite seconds without coverage on a shared host and are usable as ratios only.

| File | Baseline CI run 53187705660 s (coverage) | Slowest CI evidence-table s (coverage) | Local before s (no coverage) | Local after s (no coverage) | PR-head CI s |
|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 333.5 | 654.9 | 82.2 | 62.2 | pending CI |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 255.0 | 255.2 | 26.4 | 7.3 | pending CI |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 113.2 | 217.5 | 27.9 | 9.1 | pending CI |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 126.1 | 194.8 | 36.3 | 0.6 | pending CI |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 62.0 | 167.3 | 17.8 | 1.7 | pending CI |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 113.6 | 116.2 | 5.9 | 2.9 | pending CI |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 110.5 | 111.5 | 36.1 | 23.1 | pending CI |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 108.8 | 108.5 | 29.5 | 17.7 | pending CI |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 99.3 | 101.4 | 30.8 | 20.2 | pending CI |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 86.3 | 88.7 | 9.6 | 7.7 | pending CI |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 75.6 | 74.6 | 9.1 | 2.6 | pending CI |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 71.0 | 70.5 | 24.9 | 18.4 | pending CI |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 49.1 | 83.6 | 26.7 | 15.7 | pending CI |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 17.9 | 65.0 | 9.4 | 5.9 | pending CI |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 83.8 | not an outlier | 17.5 | 8.8 | pending CI |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 38.2 | not an outlier | 16.1 | 8.6 | pending CI |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | 0.8 | not an outlier | 0.5 | 0.6 | pending CI |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | 0.8 | not an outlier | 0.7 | 0.7 | pending CI |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | 1.0 | not an outlier | 0.5 | 0.5 | pending CI |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` (moved from the shards to the lane job by its suffix) | 67.4 | 71.5 | refused locally | refused locally | pending CI |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | refused locally | refused locally | pending CI |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | refused locally | refused locally | pending CI |
| `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | refused locally | refused locally | pending CI |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | refused locally | refused locally | pending CI |

The local after figures of the docs and blast-radius files are those of the second round, which measured the final code at a higher host load; both rounds are in runtime-local-after.

## Residuals

These files are not shown to be below 60 s on the CI host by the DD-6 rule. The PR-head run decides AC-17.

| File | Attribution |
|---|---|
| `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | `Get-EpicStateIsolationVariableBinding` in `EpicStateIsolation.HookReference.Helpers.ps1`, outside the Write Set, walks the whole syntax tree for every variable: about 17.5 s of the local 62.2 s. Then the first parses (about 9.6 s) and 931 rows. |
| `hook-imported-modules-no-stdout.Tests.ps1` | One parse and edge scan of each of 277 script texts and one stdout scan of each of 225 targets. Marginal by the rule. |
| `hook-dependency-guard-completeness.Tests.ps1` | The same edge scan and 816 cases. Marginal by the rule. |
| `DocsLedgerCommands.UpdateLedger.Tests.ps1` | `Test-Json`, which parses the composed schema on every call, and the walk in `DocsSchemaWalk.psm1`, outside the Write Set. |
| `DocsInventoryProperties.Tests.ps1` | One property case of repeated inventory builds. Below the limit by the first round, above it by the second. |
| `BlastRadius.HistoricalRuns.Tests.ps1` | Edge detection over whole recorded runs. Below the limit by the first round, above it by the second. |
| `DocsPythonTokens.Tests.ps1` | One case that builds 262,144 tokens twice; the file must stay byte-identical. |
