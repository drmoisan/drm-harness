# Fail-before run of P1-T3 (issue #1381)

Timestamp: 2027-01-02T07-23
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 124 tests, 100 passed, 24 failed, before any hook edit. Exactly the 12 'denies' rows fail per runtime; the 4 'gives no output during a run' rows pass per runtime.

## Failing cases

- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution attached to a redirection operand with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span after > with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span as the command word with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span as the operand of rm with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path after > with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path after > without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a span with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a store path after a prefix word with an option that is not modelled with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a store path after a prefix word with an option that is not modelled without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution attached to a redirection operand with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span after > with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span as the command word with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span as the operand of rm with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path after > with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path after > without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a span with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a store path after a prefix word with an option that is not modelled with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a store path after a prefix word with an option that is not modelled without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
