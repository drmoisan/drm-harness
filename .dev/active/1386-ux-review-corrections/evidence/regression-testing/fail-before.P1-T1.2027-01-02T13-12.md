# Fail-before run of [P1-T1] (issue #1386, AC-1)

Timestamp: 2027-01-02T13-12
Command: `run-test-suite.sh pester -TestPath tests/scripts/codex-hooks/record-subagent-routing-attestation.UxState.Tests.ps1 tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 1028 tests: 1027 passed, 1 failed. `record-subagent-routing-attestation.ps1` was not changed before this run.

Failing case (expected):

- `AC-1 a valid receipt in ux-state.json gives routing_valid $true`: "Expected $true, but got $false."

Passing: the five other rows of the first test, the three precedence rows, and the 1019 tests of the suite guard.

An earlier run of the draft also failed in the three precedence rows. The cause was the test: its mock of `Test-Path` had a parameter filter, and Pester 6 does not pass an unmatched call to the real command. The mock now answers for the checkpoint names from memory and tests the profile file for real.

Test selection (also the task check of [P1-T1]): the new file, and the guard that judges every suite of this folder.
