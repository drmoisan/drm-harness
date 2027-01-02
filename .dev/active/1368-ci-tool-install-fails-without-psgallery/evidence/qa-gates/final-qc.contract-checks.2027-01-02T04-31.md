# Final QC, contract checks (P3-T2)

Timestamp: 2027-01-02T04-31
Command: npm run sync:ci-workflows (extensions/drm-harness); launcher pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py tests/scripts/dev_tools/test_quality_tiers_contract.py tests/scripts/dev_tools/test_workflow_npm_token_guard.py --no-cov; launcher jest-extension <push-down suites of the workflow selection>
EXIT_CODE: 0
Output Summary:
- pytest: exit 0, 116 passed.
- jest-extension: exit 0, 9 suites and 128 tests passed.
- The full pytest gate does not run: the item writes no Python file.
