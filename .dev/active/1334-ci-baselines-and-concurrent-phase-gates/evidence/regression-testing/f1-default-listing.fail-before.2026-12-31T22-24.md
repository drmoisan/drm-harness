Timestamp: 2026-12-31T21-46
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Finding F1, remediation cycle 1, task P0-T1. The new tests were present and the script was unchanged (head 1ca79e725).
- 83 passed, 2 failed. The failures are the two cases that reproduce the finding:
  - `IPG-DEFAULT-LISTING gives check exit 0 for an empty folder, as the fake listing of the other cases does`: "Expected 0, because PHASE_GATE_NOT_CLEAN:  names no phase, but got 1."
  - `IPG-DEFAULT-LISTING leaves check clean after a run that exits 3 with no earlier result`: "Expected 0, because PHASE_GATE_NOT_CLEAN:  names no phase, but got 1."
- The other two cases of the first test passed before the fix, as intended. They guard behavior that the fix must keep: two clean results give exit 0, and a name without a phase gives exit 1.
