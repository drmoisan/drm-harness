# Fixes for the minor review findings M1 and M2 (issue #1378)

Timestamp: 2027-01-02T05-06
Command: run-test-suite.sh pytest tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py
EXIT_CODE: 0
Output Summary:
- M1: the contract test now requires that `--dist` is the only token that starts with `--dist`. With an added `--dist=load` in the workflow (temporary edit, restored) the test failed: 1 failed, 17 passed. With the real workflow: 18 passed.
- M2: `.github/workflows/README.md` names the distribution mode and the check for repeated test ids.
- black, ruff, and pyright on the changed test file: 0 findings.
- The orchestrator made these edits directly; the final independent review covers them.
