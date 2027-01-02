# Fail-before: trailing dot of a protected name (F5, issue #1330)

Timestamp: 2027-01-02T11-37
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Run at: 2027-01-02T11-36, against the unchanged hook
Output Summary: 127 run, 121 passed, 6 failed. The failed tests are the three trailing-dot rows for each of the two agents.

Failed, each of `denies <Agent> a Bash command with a relative protected name: <Case> (U4)`, for `ux-brief-facilitator` and `ux-designer`:

- `the state name with a trailing dot`
- `a folder name with a trailing dot`
- `a folder name with two trailing dots`

Guards that passed: the look-alikes `ux-state.json.tmp`, `approvals.md`, `approvals..md`, and `approvals.-old`.
