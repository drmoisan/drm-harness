Timestamp: 2027-01-02T17-12
Command: Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <id> for the main runs 53326603628, 53327018825 and 53327032536; the times are the JUnit times of the downloaded shard artifacts
EXIT_CODE: 1
Output Summary: These are the three newest green full main runs, and 53327032536 is the run of the base commit 5dcb9339e. Each reports PARALLEL_OK, LANES_OK and DIAGNOSTIC_OUTLIER. Every file above 55 seconds is one of the 16 files that the spec names, so the scope does not change. PlainForms has a new maximum of 294.8 seconds and DocsScannerContract of 71.3 seconds. At these rates the ClaudePlain part is about 42.6 seconds (61.7 x 2/3 + 1.5) and the source of DocsScannerContract about 39.2 seconds (31.6 x 71.3 / 57.5). Both are below the 50 seconds of AC-2.

## Files with a maximum of 45 seconds or more

| File (below tests/scripts/) | 53326603628 | 53327018825 | 53327032536 | Max of the ten earlier runs |
|---|---|---|---|---|
| claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | 294.8 | 261.5 | 143.6 | 271.9 |
| claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1 | 127.0 | 94.3 | 100.5 | 160.9 |
| claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1 | 66.2 | 71.0 | 108.8 | 110.7 |
| claude-lib/docs/DocsPythonTokens.Tests.ps1 | 47.3 | 90.1 | 62.9 | 95.9 |
| claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1 | 81.5 | 45.2 | 80.5 | 84.1 |
| claude-lib/docs/DocsInventoryProperties.Tests.ps1 | 43.5 | 79.5 | 56.5 | 86.2 |
| claude-hooks/hook-dependency-failure.Claude.Tests.ps1 | 52.5 | 56.9 | 73.0 | 82.9 |
| claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1 | 70.7 | 41.6 | 71.9 | 70.3 |
| claude-lib/docs/DocsScannerContract.Tests.ps1 | 71.3 | 55.2 | 29.4 | 57.5 |
| codex-hooks/codex-pretooluse-transport.Tests.ps1 | 65.1 | 39.5 | 66.0 | 71.8 |
| claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1 | 29.5 | 63.2 | 41.8 | 68.4 |
| claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 | 38.2 | 60.1 | 48.1 | 60.4 |
| claude-lib/docs/DocsValidation.Tests.ps1 | 30.5 | 59.8 | 40.8 | 61.5 |
| claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1 | 49.2 | 48.1 | 55.9 | 57.6 |
| codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1 | 53.3 | 38.4 | 42.3 | 60.8 |
| codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1 | 32.5 | 33.9 | 48.0 | 50.0 |
| claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 46.3 | 27.4 | 47.2 | 46.4 |
| claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1 | 33.6 | 45.4 | 37.0 | 50.2 |
| claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1 | 30.5 | 26.2 | 26.2 | 57.3 |
| claude-lib/docs/DocsValidateCommands.Tests.ps1 | 17.9 | 13.8 | 16.7 | 46.4 |

PlainForms and ProbeTable loop cases:

- 53326603628 65.6 ux-write-boundary-command.ps1 probe table in .claude/hooks.has no differing row in the generated probe table
- 53326603628 45.2 ux-write-boundary-command.ps1 probe table in .codex/hooks.has no differing row in the generated probe table
- 53327018825 51.1 ux-write-boundary-command.ps1 probe table in .claude/hooks.has no differing row in the generated probe table
- 53327018825 31.9 ux-write-boundary-command.ps1 probe table in .codex/hooks.has no differing row in the generated probe table
- 53327032536 52.8 ux-write-boundary-command.ps1 probe table in .claude/hooks.has no differing row in the generated probe table
- 53327032536 35.3 ux-write-boundary-command.ps1 probe table in .codex/hooks.has no differing row in the generated probe table
- 53326603628 103.5 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the excluded rows
- 53326603628 77.4 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the excluded rows
- 53326603628 61.7 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the plain rows
- 53326603628 32.7 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the plain rows
- 53327018825 89.0 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the excluded rows
- 53327018825 73.5 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the excluded rows
- 53327018825 49.1 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the plain rows
- 53327018825 31.7 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the plain rows
- 53327032536 46.9 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the excluded rows
- 53327032536 42.8 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the excluded rows
- 53327032536 25.3 ux-write-boundary-command.ps1 plain forms in .claude/hooks.generated form rows.has no differing row among the plain rows
- 53327032536 18.3 ux-write-boundary-command.ps1 plain forms in .codex/hooks.generated form rows.has no differing row among the plain rows
