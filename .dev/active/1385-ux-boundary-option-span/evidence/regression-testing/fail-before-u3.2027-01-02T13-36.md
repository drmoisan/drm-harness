# Fail-before run of the U3 rows (issue #1385, P1-T5)

Timestamp: 2027-01-02T13-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Tests Passed: 127, Failed: 96, Skipped: 0, . Each failed case is a new positive row of `denies <Agent> a write to <Protected> (U3)`. Every earlier row and every negative row passes.

- New rows: 16 synthetic spellings, each in POSIX and in Windows form, for the three UX agents (96 cases). Changed letter case of each fixed segment, one and two trailing dots after a segment, and both together, for the approval path and for the run-state file.
- New negative targets in `keeps a path that only resembles a protected path outside U3`: a notes file with changed case, a folder `myapprovals`, a file `approvals.md`, and a state file with a prefix. They pass before and after the edit.
