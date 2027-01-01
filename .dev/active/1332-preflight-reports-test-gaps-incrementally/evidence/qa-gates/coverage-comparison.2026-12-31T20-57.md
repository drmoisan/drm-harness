Timestamp: 2026-12-31T20-57
Command: comparison of the coverage reports of the `Phase 0 baseline` runs and the final runs (pytest JSON report, Jest JSON summary, Pester JaCoCo report)
EXIT_CODE: 0
Output Summary:

| Scope | Baseline line | Final line | Baseline branch | Final branch |
|---|---|---|---|---|
| Python, repository-wide | 98.00% (35416/36140) | 98.00% (35503/36227) | 95.50% (13122/13740) | 95.51% (13156/13774) |
| `plan_gate_discrimination.py` | 99.26% (135/136) | 99.28% (137/138) | 98.08% (51/52) | 98.08% (51/52) |
| `plan_gate_inventory.py` | none - new file | 100.00% (85/85) | none - new file | 100.00% (34/34) |
| TypeScript, `extensions/drm-harness` | 97.74% (79193/81028) | 97.74% (79415/81250) | 95.26% (12722/13355) | 95.27% (12762/13396) |
| `plan-gate-discrimination.ts` | 100.00% (302/302) | 100.00% (305/305) | 100.00% (55/55) | 100.00% (56/56) |
| `plan-gate-inventory.ts` | none - new file | 100.00% (219/219) | none - new file | 97.50% (39/40) |
| PowerShell, repository-wide | 97.07% (52015/53586) | 97.07% (52058/53629) | not measured | not measured |

- Each new module and both discrimination modules are above 85% line and 75% branch coverage.
- `plan_gate_discrimination.py` holds one uncovered line in both runs. It is the unparseable-grep branch, which this change does not edit. The ratio did not drop.
- Changed code: every changed statement of `plan_gate_discrimination.py` and `plan-gate-discrimination.ts` is covered. `plan_gate_inventory.py` has no uncovered line or branch. `plan-gate-inventory.ts` has no uncovered line and one uncovered branch.
- The change edits no PowerShell production file. The merge of `origin/main` changed `BlastRadiusAccess.psm1` (#1288), so the PowerShell figures include that change.
