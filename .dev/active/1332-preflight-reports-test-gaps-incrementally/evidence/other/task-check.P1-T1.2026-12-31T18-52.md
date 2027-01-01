Timestamp: 2026-12-31T18-52
Command: black, ruff check, and pyright on tests/scripts/dev_tools/test_plan_gate_inventory.py; the selection run is in evidence/regression-testing/g14-python-fail-before.2026-12-31T18-52.md
EXIT_CODE: 1
Output Summary:
- black: exit 0 after formatting the new file.
- pyright: 2 errors, both accepted by the task: the unresolved import of `plan_gate_inventory` and the unknown type of `evaluate_inventory_gates`.
- ruff: 1 finding, `I001` (import order). The unresolved module is sorted as third-party until P1-T2 creates it. The task text names only type findings, so this finding is recorded as a deviation; the P1-T2 check verifies that it is gone.
- pytest selection: fails as expected.
