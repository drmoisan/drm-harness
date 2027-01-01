# Task check P1-T5

Timestamp: 2026-12-31T21-28
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 50 passed, 1 failed, 0 skipped. The exit-0 envelope test fails as expected on the unfixed tree with `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity`; the exit-1 test and every existing test pass.

- Changed files: tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1
- Selection rule: the changed test file itself (no production file is changed by this task).
- Static step: `sh SCRATCH/issue-1230-static4.sh` (formatter check and PSScriptAnalyzer over the four item files), exit code 0, 0 format differences, 0 findings.

Failing tests:

- `Bounded command envelopes.accepts the exit-0 envelope of 101 warning findings`
