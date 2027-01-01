# Fail-before: finding F1

Timestamp: 2027-01-01T07-43
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- State: the new test rows with the unfixed `UxApprovalRecord.psm1` of the reviewed head.
- 530 tests: 522 passed, 8 failed.
- Failed, each with "Expected exactly 'REUSE_INVALID', but got $null" (the record was reported valid):
  - `reused-record-malformed`
  - `reused-fixture-without-allow-fixture`
  - `reused-source-recommendation`
  - `reused-source-case-variant`
  - `reused-receipt-absent`
  - `reused-receipt-null`
  - `reused-evidence-changed`
  - `reused-evidence-deleted`
- The two new acceptance rows, `reused-fixture-with-allow-fixture-valid` and `reused-record-without-fixture-marker-valid`, and every existing row passed.
- The launcher returned exit 75 (queue timeout) 7 times before this run; none is a failure.
