# Task check P1-T2

Timestamp: 2026-12-31T21-02
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 36 passed, 3 failed, 0 skipped. New in this task: the `no error` case of the bound-preservation test fails as expected on the unfixed tree; its other two cases pass. The two P1-T1 failures remain expected.

- Changed files: tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1
- Selection rule: the changed test file itself (no production file is changed by this task).
- Static step: `sh SCRATCH/issue-1230-static4.sh` (formatter check and PSScriptAnalyzer over the four item files), exit code 0, 0 format differences, 0 findings.

Failing tests:

- `Get-DocsOrderedFinding.appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info`
- `Get-DocsOrderedFinding.appends a warning FINDINGS_LIMIT marker when only a kept finding is error`
- `Get-DocsOrderedFinding.preserves Test-DocsFindingHasError across the bound: no error`
