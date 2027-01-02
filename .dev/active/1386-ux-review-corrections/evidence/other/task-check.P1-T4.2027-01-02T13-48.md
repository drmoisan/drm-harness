# Task check of the correction to [P1-T4] (issue #1386, AC-4)

Timestamp: 2027-01-02T13-48
Command: `issue-1386-static.ps1` over the 23 changed PowerShell files; `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `ux-write-boundary.Parity.Tests.ps1`, `ux-review-corrections-text-contract.Tests.ps1`, `UxAcceptance.Traceability.Tests.ps1`, `UxAcceptance.WriteBoundaries.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`; `cmp` of each entry file with its bundle copy
EXIT_CODE: 0
Output Summary: 0 format differences, 0 analyzer findings. 1284 tests in 13 files passed, 0 failed, 0 skipped. Each entry file equals its bundle copy, and both entry files hold one function text.

Changed files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, and both ApprovedGates test files. Selection rule: the mirrored tests of both entry files, the tests that name them or compare their copies, and the contract tests that read the changed texts.

Change: the name of the store folder also matches when a plain variable reference (a dollar sign and a name) stands directly before it. The plan text of [P1-T4] describes the first form of the rule and is not edited. The `### Write boundary: the store (AC-4)` section of the spec states the added form.
