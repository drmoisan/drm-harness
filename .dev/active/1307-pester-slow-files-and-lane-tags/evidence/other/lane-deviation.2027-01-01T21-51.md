Timestamp: 2027-01-01T21-51
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <each new integration file>
EXIT_CODE: 2
ExpectedExitCode: 2
Output Summary: non-blocking deviation. The local launcher refuses each of the four new files, because their names carry the integration suffix of config/test-execution-policy.json. They were parsed but not run locally.

| New file | CI jobs that run it |
|---|---|
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` | `poshqc / PowerShell QC integration lane`, `poshqc / PowerShell hook suites (Linux)` |
| `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1` | `poshqc / PowerShell QC integration lane`, `poshqc / PowerShell hook suites (Linux)` |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1` | `poshqc / PowerShell QC integration lane` |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1` | `poshqc / PowerShell QC integration lane` |

Launcher result for each file:

```text
exit=2 tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1: TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).
exit=2 tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1: TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).
exit=2 tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1: TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).
exit=2 tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1: TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).
```

The pass result of these files is CI evidence and is pending at this point.
