# Fail-before: finding F9 (second run, supersedes the 08-20 artifact)

Timestamp: 2027-01-01T08-25
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- State: the corrected tests with the unfixed `UxApprovalRecord.psm1` of commit 6d9316ad4, restored from the index for this run.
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
- Passed: the other 4 tests of P1-T1 and all 530 earlier tests.
- Queue timeouts: 0.

Reason for the second run: The row key `Path` of `reused-file-name-two-digit-sequence-valid` and `reused-file-name-backslash-path-valid` had the same name as the loop variable `$path` of the existing `BeforeEach`. PowerShell variable names ignore case, so each test used the last path of a hashtable enumeration, whose order differs between processes. Their passes in the 08-18 and 08-20 runs therefore did not verify the named paths, and both failed in a run at 08-23 on the corrected module with "is for another workflow". The key is now `ReusedPath`. The other 11 added tests use literal paths or none and were not affected.
