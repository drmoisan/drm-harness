# Non-blocking deviation: integration-lane test file excluded from local selections

Timestamp: 2026-12-31T21-43
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (112 files, including tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1)
EXIT_CODE: 2
ExpectedExitCode: 2
Output Summary: The launcher refused the first P2-T1 selection before any suite started: `TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).`

`DocsCompleteIntegration.Tests.ps1` names `DocsFinding`, so the P2-T1 text ("every test file that names `DocsFinding`") selects it, but its name matches the integration-lane suffix in `config/test-execution-policy.json`. `## Test Cadence (Mandatory)` states that integration suites are never part of a task's test selection. The file was removed from the P2-T1 and P2-T3 selections, and the remaining 111 files ran. The evidence for the excluded file is the CI shard jobs of `poshqc / PowerShell QC`.
