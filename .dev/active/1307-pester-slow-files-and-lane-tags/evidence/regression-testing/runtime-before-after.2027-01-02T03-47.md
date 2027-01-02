Timestamp: 2027-01-02T03-47
Command: compiled from runtime-before-after.2027-01-01T23-44, remediation-runtime.2027-01-02T02-00, and the JUnit artifacts of CI runs 53218578094, 53230316499, and 53242683843
EXIT_CODE: 0
Output Summary: one row per file. Every figure is from a real run; no cell is an estimate. The PR-head run is 53242683843 on dd3eb14988290d9103a8ca109236e96f292efa84 (success). 6 files of that run are at or above 60 s, two of them in the lane job.

CI columns are testsuite seconds with coverage. Local columns are testsuite seconds without coverage on a shared host and are usable as ratios only. Runs 53187705660 and 53218578094 ran each shard in one process. Run 53230316499 (main with #1370, without this branch) and the PR-head run ran each shard in four concurrent workers, so a file time of those two runs includes the load of the other workers.

| File | Baseline CI run 53187705660 | Slowest CI evidence table | main with #1370, run 53230316499 | Local before | Local after | Branch, one process per shard, run 53218578094 | PR head, run 53242683843 |
|---|---|---|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 333.5 | 654.9 | 398.4 | 82.2 | 7.0 (after remediation cycle 1) | 330.2 | 33.2 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 255.0 | 255.2 | 96.6 | 26.4 | 7.3 | 13.9 | 19.4 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 113.2 | 217.5 | 135.5 | 27.9 | 9.1 | 24.9 | 27.1 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 126.1 | 194.8 | 223.5 | 36.3 | 0.6 | 0.2 | 0.7 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 62.0 | 167.3 | 96.4 | 17.8 | 1.7 | 2.3 | 2.0 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 113.6 | 116.2 | 126.4 | 5.9 | 2.9 | 2.2 | 7.1 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 110.5 | 111.5 | 82.9 | 36.1 | 23.1 | 41.1 | 91.3 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 108.8 | 108.5 | 130.2 | 29.5 | 17.7 | 35.9 | 55.8 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 99.3 | 101.4 | 108.1 | 30.8 | 11.0 (after remediation cycle 1) | 61.2 | 42.2 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 86.3 | 88.7 | 86.5 | 9.6 | 7.7 | 40.4 | 64.6 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 75.6 | 74.6 | 35.0 | 9.1 | 2.6 | 12.5 | 6.5 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 71.0 | 70.5 | 75.3 | 24.9 | 18.4 | 25.0 | 35.4 |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 49.1 | 83.6 | 75.6 | 26.7 | 15.7 | 27.9 | 30.6 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 17.9 | 65.0 | 24.0 | 9.4 | 5.9 | 20.9 | 11.4 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 83.8 | not an outlier | 75.6 | 17.5 | 8.8 | 43.9 | 42.2 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 38.2 | not an outlier | 97.7 | 16.1 | 8.6 | 43.9 | 71.0 |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | 0.8 | not an outlier | 0.8 | 0.5 | 0.6 | 0.3 | 0.5 |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | 0.8 | not an outlier | 0.6 | 0.7 | 0.7 | 0.4 | 0.7 |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | 1.0 | not an outlier | 1.3 | 0.5 | 0.5 | 0.2 | 0.4 |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` (moved from the shards to the lane job by its suffix) | 67.4 | 71.5 | 100.9 | refused locally | refused locally | 53.6 | 66.1 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | did not exist | refused locally | refused locally | 143.1 | 189.1 |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | did not exist | refused locally | refused locally | 0.4 | 0.4 |
| `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | did not exist | refused locally | refused locally | 0.3 | 0.4 |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1` (new lane file) | did not exist | did not exist | did not exist | refused locally | refused locally | 0.7 | 0.8 |

Run 53218578094 measured the head before remediation cycle 1, so the cycle 1 changes to the first and the blast-radius file are not in that column.

## Files at or above 60 s in the PR-head run

| File | Seconds | Same file, one process per shard (run 53218578094) | main with #1370 (run 53230316499) | In the outlier file set |
|---|---|---|---|---|
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` | 189.1 | 143.1 | did not exist | new lane file, not in the shards |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 91.3 | 41.1 | 82.9 | yes |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 71.0 | 43.9 | 97.7 | no (only the Codex twin is) |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1` | 66.1 | 53.6 | 100.9 | yes, but it runs in the lane job, not in the shards |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 64.6 | 40.4 | 86.5 | yes |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | 61.8 | 29.8 | 56.7 | no |

AC-17 is not met: the outlier-set files `DocsLedgerCommands.UpdateLedger.Tests.ps1` and `DocsPythonTokens.Tests.ps1` run in the shards and are above 60 s. Spec rule R1 permits this residual. The record for the follow-up is in `evidence/other/`, file name prefix residual-follow-up.
