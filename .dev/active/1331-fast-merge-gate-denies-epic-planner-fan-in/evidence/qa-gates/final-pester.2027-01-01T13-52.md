# Final Pester gate [P4-T2]

Timestamp: 2027-01-01T13-52
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 604
Output Summary:
- 36947 tests, 36928 passed, 0 failed, 19 skipped (the same count as the baseline), 4 workers.
- The baseline is the local run of [P0-T2], so the comparison is made here.
- Every Pester and wording row of the plan's `## Requirement Test Inventory` was found in the JUnit report of this run and passed (`SCRATCH/issue-1331-inv.py`, 119 rows, no problem). Each helper row was found in both helper suites.

| Scope | Baseline | Post-change | Changed or new lines |
|---|---|---|---|
| Repository | 53484 of 55052, 97.15% | 53715 of 55283, 97.16% | 231 added lines, all covered |
| `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | new file | 113 of 113, 100.00% | 100.00% |
| `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` | new file | 113 of 113, 100.00% | 100.00% |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 217 of 218, 99.54% | 218 of 219, 99.54% | all covered |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 217 of 218, 99.54% | 218 of 219, 99.54% | all covered |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 149 of 151, 98.68% | 150 of 152, 98.68% | all covered |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 189 of 190, 99.47% | 191 of 192, 99.48% | all covered |

The uncovered lines are the same statements as in the baseline: one in each leg copy, two in the Claude gate, and one in the Codex gate. Pester does not measure branch coverage. No file is below 85% and no value drops.
