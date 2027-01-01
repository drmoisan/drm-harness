Timestamp: 2027-01-01T07-05
Command: compare the final coverage reports with the files in `evidence/baseline/`
EXIT_CODE: 0
Output Summary:
- Each changed or new file is at or above 85% line coverage and, except PowerShell, 75% branch coverage. Neither Jest suite shows a drop.
- The pytest and pester baselines are CI evidence, so the drop comparison belongs to S9. They are listed here for information.
- The pester figures are the union of the shard reports of a run with 2 failed tests (see `final-pester`). They have to be replaced when that gate is repeated.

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
