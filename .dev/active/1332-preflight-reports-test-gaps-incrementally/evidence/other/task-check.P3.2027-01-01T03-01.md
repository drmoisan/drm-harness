# Task Check, Phase 3 (P3-T1 and P3-T2)

Timestamp: 2027-01-01T03-01
Command: the commands of the table below, on the tree of the reduction commit
EXIT_CODE: 0
Output Summary: both inventory suites, the ledger suites, and every static check pass, and patch 0019 reverts on the combined tree.

| Check | Exit code | Result |
|---|---|---|
| `black --check .`, `ruff check`, `pyright` | 0 | 0 findings |
| `prettier --check`, `npm run lint`, `npm run typecheck`, in `extensions/drm-harness` | 0 | 0 findings |
| launcher `pytest`: `test_plan_gate_inventory.py`, `test_plan_gate_inventory_parity.py` | 0 | 140 passed, 0 failed |
| launcher `jest-extension`: both `plan-gate-inventory` suites | 0 | 139 passed, 0 failed |
| `git apply -R --check` of patch 0019 | 0 | applies |
| paths of patch 0019 against `## Files Changed` | 0 | 64 and 64, equal; 6 created |
| launcher `pester -TestPath`: `ProcessReductionChain.Ledger`, `ProcessReductionLedger.Index`, `runtime-tier-ledger` | 0 | 86 passed, 0 failed |

- The four added corpus rows are `blank-value`, `whitespace-value`, `case-variant-value`, and `non-ascii-id`. No production code changed.
- The patch is the staged difference from commit 651674c511f9308c63a4aee7eec92b12c6ef9431. It names no file that only #1335 changed.
