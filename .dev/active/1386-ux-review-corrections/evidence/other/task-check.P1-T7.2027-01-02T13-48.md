# Task check of the correction to the user guide of [P1-T7] (issue #1386, AC-4 limits, AC-5)

Timestamp: 2027-01-02T13-48
Command: `issue-1386-static.ps1` over the 23 changed PowerShell files; `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `ux-write-boundary.Parity.Tests.ps1`, `ux-review-corrections-text-contract.Tests.ps1`, `UxAcceptance.Traceability.Tests.ps1`, `UxAcceptance.WriteBoundaries.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`
EXIT_CODE: 0
Output Summary: 0 format differences, 0 analyzer findings. 1284 tests in 13 files passed, 0 failed, 0 skipped.

Changed text: `## Uncovered Write Paths` of `docs/ux-gated-workflow.md` and the limits paragraph in `## Decisions` of the spec name the letter-case limit. One row of `AC-5 states <Item> in the user guide` changed with the text. No acceptance criterion and no skill changed. Selection rule: the mirrored tests of both entry files, the tests that name them or compare their copies, and the contract tests that read the changed texts.
