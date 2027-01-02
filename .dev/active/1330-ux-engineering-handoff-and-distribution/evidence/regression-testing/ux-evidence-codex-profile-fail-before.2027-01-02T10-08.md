# Fail-before: Codex profile folder of the evidence capture (issue #1330, [P3-T1])

Timestamp: 2027-01-02T10-07
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxEvidenceCapture.Viewport.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: [expect-fail] 36 passed, 2 failed, against the unchanged `UxEvidenceCapture.psm1`. The failures are the two expected ones:

- `uses the Codex profile folder when only the Codex library exists`
- `names the Codex profile file of a malformed profile in a Codex-only installation`: the message names `PROFILE_UNKNOWN`, because the module reads only the `.claude` folder

`uses the Claude profile folder when both libraries exist` passes before the change, as the plan expects.
