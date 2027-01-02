# Regression: relative names in the agent write scope, after the fix (issue #1330, MS-7)

Timestamp: 2027-01-02T09-24
Head: d0b87ebc0 with the changes of [P1-T1]
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the seven files below> -Coverage`
EXIT_CODE: 0

Output Summary: 893 tests, 0 failed, 0 skipped. Line coverage of `.claude/hooks/enforce-ux-agent-write-scope.ps1` is 86 of 86 (100 percent; baseline 84 of 84).

| File | Tests | Failed |
| --- | --- | --- |
| `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` | 117 | 0 |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` (unchanged) | 21 | 0 |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` (unchanged) | 310 | 0 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` (unchanged) | 9 | 0 |
| `tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1` (unchanged) | 385 | 0 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` (standing selection) | 46 | 0 |
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` (standing selection) | 5 | 0 |

`PreToolUseDispatch.Parity.Integration.Tests.ps1` has the integration suffix and runs in CI only. No dispatcher or matrix file changed.
