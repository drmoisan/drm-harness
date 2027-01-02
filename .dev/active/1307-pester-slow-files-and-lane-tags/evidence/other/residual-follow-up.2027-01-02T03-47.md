Timestamp: 2027-01-02T03-47
Status: ready to file. The item orchestrator was instructed not to use the promotion tools, so the parallel coordinator files it. IssueUrl: not filed yet

# Follow-up: four Pester files exceed 60 seconds in CI under the concurrent shard workers

## Problem

`Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53242683843` reports LANES_OK and DIAGNOSTIC_OUTLIER. Until it reports OUTLIERS_OK, the `pester` suite stays at the CURRENT cadence.

| File | PR head, four workers per shard | Same file, one process per shard (run 53218578094) | Attribution in run 53242683843 |
|---|---|---|---|
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 91.3 s | 41.1 s | 21 cases of up to 8.2 s. `Test-Json` parses the composed schema on every call, and `DocsSchemaWalk.psm1` walks it. |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 71.0 s | 43.9 s | 308 cases, each below 1 s. One evaluation per decision-table row. |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 64.6 s | 40.4 s | One case takes 52.8 s. It builds 262,144 tokens twice. |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | 61.8 s | 29.8 s | 290 cases, each below 1 s. |

The test code of these four files did not change between the two runs. All four were below 45 s with one process per shard. The increase of 1.6 to 2.2 times is therefore probably the load of the concurrent workers of #1370. This is an inference from two runs, not a controlled measurement. Two other causes can contribute: the runner speed differs between runs (the lane job, which has one process in both runs, rose from 143.1 s to 189.1 s for its slowest file), and the merge of main brought new worktree-removal hook files.

## Proposed work

1. Measure the four files under the concurrent runner.
2. Keep the compiled schema between `Test-Json` calls, and reduce the cost of one token in `Get-DocsPythonToken`.
3. Decide whether the 60 s limit, which was set for one process per shard, should be compared with a load-adjusted time. That is a policy decision and is not proposed as a way to hide a slow file.

## Affected criteria of issue 1307

- AC-17 stays unchecked for the first and the third file, which are in the outlier file set.
- AC-23 can be checked only after the merge. OUTLIERS_OK is not likely before this follow-up.

## Other defects found, outside issue 1307

- Six `DocsAnalyzer*.psm1` files on main call `[Array]::Sort($keys, $items, comparer)`. The executor of remediation cycle 2 reports that this form sorts the keys and leaves the items unsorted. Not verified by the orchestrator.
- `Invoke-TestCadence.ps1 compare -Format evidence` prints a non-fatal PropertyNotFoundException for the property `reason`.
- The `PowerShell CI` bullet of `atomic-plan-contract/SKILL.md` does not name the integration lane job (review finding CR-3).
