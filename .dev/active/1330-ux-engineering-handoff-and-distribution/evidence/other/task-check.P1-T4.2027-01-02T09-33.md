# Task check [P1-T4] (issue #1330)

Timestamp: 2027-01-02T09-33
Command: format check and `Invoke-ScriptAnalyzer` over the three changed or new files; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six files below> -Coverage`
EXIT_CODE: 0
Output Summary: 0 format or analyzer findings. 204 tests passed, 0 failed. Line coverage: `Invoke-UxImplementationHandoff.ps1` 42 of 42, `UxImplementationHandoff.psm1` 172 of 172, `UxHandoffDocument.psm1` 167 of 167.

| File | Tests | Failed |
| --- | --- | --- |
| `Invoke-UxImplementationHandoff.Tests.ps1` | 37 | 0 |
| `UxImplementationHandoff.Render.Tests.ps1` | 34 | 0 |
| `UxHandoffDocument.Tests.ps1` | 16 | 0 |
| `UxImplementationHandoff.Refusal.Tests.ps1` | 78 | 0 |
| `UxWorkflow.Tests.ps1` | 33 | 0 |
| `ClaudeLibModuleConvention.Tests.ps1` | 6 | 0 |

`uses-no-direct-file-or-clock-api` of `UxWorkflow.Tests.ps1` now omits exactly `Invoke-UxImplementationHandoff.ps1`, with the reason in a comment. No other test of that file changed.

Earlier runs of this task:

- 6 of 37 tests failed because a line break split the list of refusal codes in the test.
- All tests passed, but the shard exited 1: a test replaced two commands with global functions and did not remove them on Linux, so the runner could not write its report. The write seam now calls the script function `Write-UxHandoffFile`, and the test uses Pester mocks; no global function remains.
- 1 of 37 tests failed because it read `$global:LASTEXITCODE` before any value was set.

Deferred to [P1-T5]: the same tests as in [P1-T2].
