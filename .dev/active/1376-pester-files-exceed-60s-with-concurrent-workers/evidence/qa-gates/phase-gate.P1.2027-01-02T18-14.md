# Phase Gate P1 (Issue #1376)

Timestamp: 2027-01-02T18-14
Command: PoshQC format, PoshQC analyze, and Invoke-PoshQCLeakScan over the repository; then nice sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union below>
EXIT_CODE: 0
Output Summary: every stage passed in one pass. Unit stage: TOTAL tests 2944 failed 0 skipped 0.

Commit under test: 09dad4c4cf5dd8899a4d84717cdec3421f0658b3

| Stage | Result |
|---|---|
| 1 Format | exit 0; no file rewritten (the working tree stayed clean) |
| 2 Analyzer | exit 0; no findings |
| 3 Type check | not applicable to PowerShell |
| 4 Architecture boundary | no separate PowerShell check is defined; leak scan exit 0 (1199 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures) |
| 5 Unit tests | exit 0; TOTAL tests 2944 failed 0 skipped 0 |
| 6 Contract and schema | no contract file changed; not applicable |

The gate ran inline and not concurrently, because the delegation permits one test command at a time in this worktree.

Union rule: the test selections of the tasks of this phase, each as recorded in its task check, without duplicates.

| File | Tests | Failed | Skipped | Time |
|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | tests 1045 | failed 0 | skipped 0 | 16.091 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedStore.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 11.780 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexGoverned.Tests.ps1` | tests 2 | failed 0 | skipped 0 | 8.629 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexStore.Tests.ps1` | tests 2 | failed 0 | skipped 0 | 5.090 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeGoverned.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 3.749 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexGoverned.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 2.546 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | tests 562 | failed 0 | skipped 0 | 2.326 s |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.InputVariants.Tests.ps1` | tests 3 | failed 0 | skipped 0 | 2.782 s |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.RepeatedBuild.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 5.665 s |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | tests 4 | failed 0 | skipped 0 | 3.657 s |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.WriteCommit.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 4.115 s |
| `tests/scripts/claude-lib/docs/DocsScannerContract.OversizeInput.Tests.ps1` | tests 4 | failed 0 | skipped 0 | 0.507 s |
| `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1` | tests 8 | failed 0 | skipped 0 | 4.478 s |
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 6.012 s |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | tests 269 | failed 0 | skipped 0 | 9.615 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedGoverned.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 8.996 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedOther.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 4.438 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudePlain.Tests.ps1` | tests 2 | failed 0 | skipped 0 | 3.907 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexOther.Tests.ps1` | tests 2 | failed 0 | skipped 0 | 6.253 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | tests 513 | failed 0 | skipped 0 | 4.958 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeOther.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 2.746 s |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexOther.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 2.598 s |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | tests 9 | failed 0 | skipped 0 | 5.130 s |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.ToleranceZero.Tests.ps1` | tests 3 | failed 0 | skipped 0 | 3.926 s |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationFirst.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 5.778 s |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.PinsAndDimensions.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 3.564 s |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 3.681 s |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.LimitAccepted.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 1.102 s |
| `tests/scripts/claude-lib/docs/DocsValidation.MatrixAndComplete.Tests.ps1` | tests 7 | failed 0 | skipped 0 | 5.721 s |
| `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.HistoricalIdentity.Tests.ps1` | tests 6 | failed 0 | skipped 0 | 13.518 s |
| `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` | tests 87 | failed 0 | skipped 0 | 8.109 s |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationSecond.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 8.184 s |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.RemoveEntry.Tests.ps1` | tests 6 | failed 0 | skipped 0 | 5.401 s |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.LimitExceeded.Tests.ps1` | tests 1 | failed 0 | skipped 0 | 1.204 s |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | tests 57 | failed 0 | skipped 0 | 2.164 s |
| `tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1` | tests 51 | failed 0 | skipped 0 | 3.441 s |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | tests 270 | failed 0 | skipped 0 | 3.216 s |
