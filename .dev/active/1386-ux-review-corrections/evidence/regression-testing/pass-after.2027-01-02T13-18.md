# Pass-after run of the write-boundary cases (issue #1386, AC-2 to AC-5)

Timestamp: 2027-01-02T13-18
Command: `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1`, `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`, and `tests/scripts/claude-runtime/ux-review-corrections-text-contract.Tests.ps1`
EXIT_CODE: 0
Output Summary: 1098 tests passed, 0 failed. All 112 cases that `fail-before.P1-T2` names pass.

Existing tests that changed (both runtimes). Only the scope of the fixture state changed, from `production` (four gates approved) to `preview`. No expected code and no assertion changed.

- `enforce-ux-write-boundary.Targets.Tests.ps1`: `AC-36 denies <Kind>`
- `enforce-ux-write-boundary.Targets.Tests.ps1`: `denies rm on a production path after <Fragment> during a run`
- `enforce-ux-write-boundary.Tests.ps1`: the rows of `denies <Form> <StateCase> with <Code>` that expect `UX_BOUNDARY_TARGET_NOT_DERIVABLE`; the rows that expect `UX_BOUNDARY_RECEIPT_STORE_WRITE` keep the scope `production`

Copies: the four copies of `ux-write-boundary-policy.ps1` have the SHA-256 d8da3ea49ae7271c740e4fe80f2bbb11d6540a8aa8bbbc0543d14c19c981d229 and 482 lines (limit 499). Each entry file equals its bundle copy.

An earlier run of this selection failed in the 18 cases of `passes EveryGateApproved`. The cause was the test: inside a Pester mock the bound parameters are in `$PesterBoundParameters`. Production code was not changed for it.
