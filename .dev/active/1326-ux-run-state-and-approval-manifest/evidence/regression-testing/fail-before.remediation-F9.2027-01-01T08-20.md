# Fail-before: finding F9

Timestamp: 2027-01-01T08-18
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- State: the new tests with the unfixed `UxApprovalRecord.psm1` of commit 6d9316ad4.
- 543 tests: 534 passed, 9 failed. Counts are from the shard JUnit files.
- Failed, each with "Expected exactly 'REUSE_INVALID', but got $null" (the record was reported valid):
  - `reused-approved-at-expiry`
  - `reused-approved-after-expiry`
  - `reused-file-name-other-gate`
  - `reused-file-name-sequence-zero`
  - `reused-file-name-without-sequence`
  - `reused-file-name-case-variant`
  - `reused-file-name-leading-zero`
  - `reused-file-name-with-prefix`
  - `reused-file-name-with-suffix`
- Passed: `reused-receipt-absent-before-file-name`, `reused-approved-one-second-before-expiry-valid`, `reused-file-name-two-digit-sequence-valid`, `reused-file-name-backslash-path-valid`, and all 530 earlier tests.
- Queue timeouts: 0.
