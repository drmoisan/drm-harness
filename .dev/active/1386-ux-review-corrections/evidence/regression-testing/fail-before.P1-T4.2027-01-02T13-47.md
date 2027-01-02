# Fail-before run of the correction to [P1-T4] (issue #1386, AC-4)

Timestamp: 2027-01-02T13-47
Command: `run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.ApprovedGates.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 240 tests: 222 passed, 18 failed (9 for each runtime). The tree was the commit 4e45eed42 with the new test rows; no entry file was changed before this run. The gap: the name of the store folder was not recognized when it follows a variable without a separator, as in `$H.drm-harness/x`, where the value of the variable can end with a slash. The fixture paths are synthetic.

Failing cases (expected), the same nine in the Claude and the Codex file:

- `AC-4 refuses rm of a store folder name directly after a variable as a store write` with no run, with no gate approved, and with four gates approved
- `AC-4 refuses rm of a store folder name directly after a quoted variable as a store write` with no run, with no gate approved, and with four gates approved
- `decides a name directly after a variable as store named True`
- `decides a name directly after a quoted variable as store named True`
- `decides a name directly after a variable with a digit and an underscore as store named True`

The other new rows pass before the change: a variable in braces (true), and the near misses `.drm-harness-other` directly after a variable, `x.drm-harness`, and `.claude/lib/ux-approval/` (false).
