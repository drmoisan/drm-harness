# Fail-before run, remediation cycle 1: fail-before.R1-P1-T2 (issue #1381)

Timestamp: 2027-01-02T08-15
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 136 tests, 124 passed, 12 failed. Before the hook edit, exactly the 6 planned 'denies' cases fail per runtime: 3 forms, each with and without a run. Every other case of both files passes. One earlier attempt ended with exit 75 (queue timeout) and ran no test.


## Failing cases

- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path after a quoted sed script that holds a separator with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path after a quoted sed script that holds a separator without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path as the operand of rm named by a quoted path with a blank with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path as the operand of rm named by a quoted path with a blank without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path before the in-place option of sed with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path before the in-place option of sed without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path after a quoted sed script that holds a separator with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path after a quoted sed script that holds a separator without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path as the operand of rm named by a quoted path with a blank with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path as the operand of rm named by a quoted path with a blank without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path before the in-place option of sed with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path before the in-place option of sed without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
