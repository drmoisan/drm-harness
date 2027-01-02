# Task check of [P1-T4] (issue #1386)

Timestamp: 2027-01-02T13-16
Command: `issue-1386-static.ps1` on both entry files, their bundle copies, and both ApprovedGates files; `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1`, and `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`; `cmp` of each entry file with its bundle copy
EXIT_CODE: 0 for the static step and the comparison; 1 for the tests, as expected
Output Summary: 0 format differences, 0 analyzer findings. 5593 tests: 5577 passed, 14 failed, 2 skipped. Every `AC-4 refuses` case passes on both runtimes. The 14 failures are named in `fail-before.P1-T2` and belong to [P1-T5]: for each runtime, the four AC-2 cases and the three near misses. Each entry file equals its bundle copy.

Existing tests: no existing test that asserts silence for a text that names the store and holds a hidden target was found, and no existing assertion changed in this task.
