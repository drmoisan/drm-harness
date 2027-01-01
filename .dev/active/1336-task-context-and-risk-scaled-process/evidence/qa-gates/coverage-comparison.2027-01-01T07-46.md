Timestamp: 2027-01-01T07-46
Command: compare the merged coverage reports of the final gates with the CI baselines of the merge base `49c91879d` and the local Jest baselines of P0-T3
EXIT_CODE: 0
Output Summary:
- Each changed or new file is at or above 85% line coverage and, except PowerShell, 75% branch coverage. No file that this branch changes has a lower figure than its baseline.
- The pytest and pester baselines are CI evidence (run 53097571034), so the drop judgment belongs to S9. They are compared here for information.
- The Jest baselines were measured on `dfceb57c3`, before the merge of `origin/main`. Neither Jest suite shows a line or branch drop.
- The Pester repository figure is 97.16 here and 97.23 in CI. No file that this branch changes causes the difference; see `## Cause of the Pester Difference`.

| Suite | File | Baseline line / branch % | Final line / branch % | Baseline source |
|---|---|---|---|---|
| pytest | repository | 98.01 / 95.54 | 98.02 / 95.56 | CI, for S9 |
| pytest | plan_gate_context.py | new | 100 / 100 | CI, for S9 |
| pytest | _orchestrator_state_route_decision.py | new | 100 / 100 | CI, for S9 |
| pytest | plan_gate_discrimination.py | 99.28 / 98.08 | 99.29 / 98.08 | CI, for S9 |
| pytest | plan_gate_inventory.py | 100 / 100 | 100 / 100 | CI, for S9 |
| pytest | validate_orchestrator_state.py | 99.53 / 99 | 99.53 / 99.00 | CI, for S9 |
| pester | repository | 97.23 | 97.16 | CI, for S9 |
| pester | enforce-batch-budget-route.ps1, Claude and Codex | 94.12 | 96.00 | CI, for S9 |
| pester | batch-budget hooks, Claude | 94.08 | 94.08 | CI, for S9 |
| pester | batch-budget hooks, Codex | 95.8 | 95.80 | CI, for S9 |
| pester | validate-executor-output.ps1 | 100 | 100 | CI, for S9 |
| pester | OrchestratorStateCompletion.psm1 | 100 | 100 | CI, for S9 |
| pester | OrchestratorStateRouteDecision.psm1 | new | 100 | CI, for S9 |
| jest | repository | 98.56 / 94.96 | 98.57 / 94.99 | local |
| jest | plan-gate-context.ts | new | 100 / 95.77 | local |
| jest | orchestrator-state-route-decision.ts | new | 100 / 100 | local |
| jest | plan-gate-discrimination.ts | 100 / 100 | 100 / 100 | local |
| jest | plan-gate-inventory.ts | 100 / 97.43 | 100 / 97.43 | local |
| jest | orchestrator-state-core.ts | 98.98 / 96.34 | 98.99 / 96.34 | local |
| jest-extension | repository | 97.76 / 95.31 | 97.77 / 95.34 | local |
| jest-extension | plan-gate-context.ts | new | 100 / 95.77 | local |
| jest-extension | orchestrator-state-route-decision.ts | new | 100 / 100 | local |
| jest-extension | plan-gate-discrimination.ts | 100 / 100 | 100 / 100 | local |
| jest-extension | plan-gate-inventory.ts | 100 / 97.43 | 100 / 97.43 | local |
| jest-extension | orchestrator-state-core.ts | 98.98 / 96.34 | 98.99 / 96.34 | local |

## Cause of the Pester Difference

CI covers 53444 of 54965 lines (1521 uncovered). This run covers 53495 of 55060 (1565 uncovered), which is 44 more uncovered lines. The merged report of the CI run and the merged report of this run were compared line by line. The table lists every file whose number of uncovered lines differs; the differences sum to 44.

| File | Uncovered in CI | Uncovered here | Reason |
|---|---|---|---|
| `scripts/dev-tools/Measure-HookProcessCost.ps1` | 6 | 30 | The tests of `Invoke-HookCostProcessSet` carry the `Integration` tag |
| `.claude/lib/hook-dispatch/HookDispatchRunner.psm1` | 1 | 15 | The test of `Invoke-HookDispatchChildProcess` carries the `Integration` tag |
| `.codex/hooks/hook-dispatch.ps1` | 1 | 11 | The Codex twin; its test carries the `Integration` tag |
| `scripts/dev-tools/new-claude-worktree-session.ps1` | 29 | 31 | Platform: 4 lines run only on Windows and 2 only on Linux |
| `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` | 8 | 9 | The default clock function; its `Integration.Tests.ps1` file does not run locally |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1` | 9 | 7 | More lines covered here |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 4 | 2 | More lines covered here |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-docs.ps1` | 5 | 4 | More lines covered here |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-docs.ps1` | 8 | 7 | More lines covered here |
| `.codex/scripts/epic-child-launch-runtime.ps1` | 15 | 14 | More lines covered here |

- The main cause is the integration lane, not the platform. The local launcher excludes `Integration` tests, and the CI shards run them. The first three rows lose 48 lines for that reason. With those 48 lines covered, the figure of this run would be 97.25%.
- This branch changes no file of this table. Each file that it changes has the same number of uncovered lines in CI and here, and the new module has none, so no test was added.
