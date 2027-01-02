# Final QA loop: first pass result and corrections (issue #1327)

Timestamp: 2027-01-01T17-12
Command: `sh SCRATCH/issue-1327-final.sh` (static stages of the three languages, the generator check, and the launcher suites `pytest`, `jest-extension`, and `pester` in coverage mode) on commit a48598aa7
EXIT_CODE: 1
Output Summary: The static stages, the generator check, the `pytest` suite, and the `jest-extension` suite exited 0. The `pester` suite exited 1 with 8 failing tests in 3 suites. The failures and the size finding below were corrected, and the final QA loop was restarted from its first step on the corrected tree. This first pass is not used as final evidence.

## Failing tests of the first pass

| Suite | Test | Cause | Correction |
| --- | --- | --- | --- |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | `AC-4 ... complies with the baseline isolation form for every closure seam` (Claude ux-records suite) | The suite of P6-T14 had no mock of `Get-WorktreeRunCheckpointText` in its outermost `BeforeAll`. | The three lines of the main gate suite (module import and the two `WorktreeRunResolution` mocks) were added to the `BeforeAll`. |
| same | `AC-6 ... calls the interception probe from inside an It` (Claude and Codex ux-records suites, 2 rows) | The suites of P6-T14 and P6-T15 had no `baseline mock interception probe` test. | One probe test was added to each suite, in the form of the neighbouring gate suites. |
| `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` | `RTL-BLOCK-ORDER`, `RTL-BLOCK-ORDER-UNRECORDED-CHANGE` | P6-T17 placed the five suite lines at the end of `## Contract Tests That Pin Mirrored Files` of the brief. The last lines of that list and the heading after it are the current text of revert blocks and patch hunks of ledger entries 0001, 0011, 0014, and 0016, so the insertion separated text that the ledger stores as adjacent. | The five lines were moved, unchanged, to the position before the line for `test_push_down_issue_824_follow_ups.py` in the same section, in the source brief and its Codex bundle copy; the generator rendered the two Claude copies. No ledger file was changed. |
| `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` | `PRC-LEDGER-CHAIN-HOLDS`, `PRC-LEDGER-SUBCHAIN-HOLDS`, `PRC-LEDGER-NO-EXCEPTIONS` | Same cause. | Same correction. After it, `Invoke-ProcessReductionChain` over the committed ledger returns valid with 0 errors, and every sub-chain is valid. |

These three suites were not in the test selection of a Phase 6 task, so the Phase 6 gate did not run them.

## Size finding (AC-57)

Four new suites were at or above 500 logical lines: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (597), `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` (578), `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (632), and `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` (594). The earlier phases did not split them. The plan states that a test file that would reach 500 lines is split by tool family or by acceptance-criterion group, so each was split at a `Describe` boundary. Whole `Describe` blocks moved unchanged; each part holds the same `BeforeAll` fixtures, and each header comment names the other part. The set of test names before and after the split is equal (checked by the split script).

| Suite | Lines after | New part | Lines | Groups moved to the new part |
| --- | --- | --- | --- | --- |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | 386 | `enforce-ux-write-boundary.Targets.Tests.ps1` | 347 | file tool path fields; Bash write commands; receipt store and reason codes |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | 402 | `enforce-ux-write-boundary.Targets.Tests.ps1` | 378 | apply_patch, Edit, and Write targets; shell write commands; receipt store, reason codes, and transport |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | 408 | `record-ux-approval.StateAndWorktree.Tests.ps1` | 311 | state existence seam and state read; worktree rule of DD-6; store location |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | 395 | `record-ux-approval.StateAndWorktree.Tests.ps1` | 341 | state existence seam and state read; worktree rule of DD-6; store location; library imports |

Open point for review: the four new part files are not named by path in `## Proposed File Inventory` of the spec. Each holds only tests of a suite that the inventory names, moved under the split provision of AC-57 and of the plan's file-size statement. The scope evidence of P7-T8 lists them separately for that reason. The `BeforeAll` fixtures are repeated in each part; a shared fixture file would be one more file outside the inventory and was not added.

## Check of the corrections

Static check of the ten changed or new suite files: formatted 0, analyzer findings 0. Launcher `pester` selection (the ten suites, the discovery guard, the two ledger suites, the two parity suites, the skill contract suite, the two wording suites, and the generation gate) before the second move of the brief lines: exit 1 with 3 failing tests in the shard logs, all three in `ProcessReductionChain.Ledger.Tests.ps1`; a failing run writes no merged result file, so no total is recorded for it. After the second move the chain check above is valid; the restarted final QA loop is the pass that gives the test evidence.
