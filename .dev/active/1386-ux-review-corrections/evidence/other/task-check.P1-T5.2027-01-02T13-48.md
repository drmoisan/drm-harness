# Task check of the correction to the help texts of [P1-T5] (issue #1386, AC-4 limits, AC-5)

Timestamp: 2027-01-02T13-48
Command: `issue-1386-static.ps1` over the 23 changed PowerShell files; `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `ux-write-boundary.Parity.Tests.ps1`, `ux-review-corrections-text-contract.Tests.ps1`, `UxAcceptance.Traceability.Tests.ps1`, `UxAcceptance.WriteBoundaries.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`; `cmp` of each entry file with its bundle copy
EXIT_CODE: 0
Output Summary: 0 format differences, 0 analyzer findings. 1284 tests in 13 files passed, 0 failed, 0 skipped. Each entry file equals its bundle copy.

Changed text: the help of both entry files names the letter-case limit of the name rule beside the other limits, and the match directly after a variable. The early line break in the "Covered tools" paragraph of the Codex file is removed. Two rows of `AC-5 states <Item> in the help block of <Path>` changed with the text. The case rule is not changed. Selection rule: the mirrored tests of both entry files, the tests that name them or compare their copies, and the contract tests that read the changed texts.
