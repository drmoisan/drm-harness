# Task check remediation2-P1-T1

Timestamp: 2027-01-01T17-05
Command: one `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` run and one `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <selection>` run
EXIT_CODE: 0
Output Summary: pester: 959 passed, 0 failed. pytest: 32 passed, 0 failed. All 16 tests of the task trial suite pass, which covers R-201 to R-209 and PF-201.

Changed files: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`, its copy below `extensions/drm-harness/resources/claude-customizations/`, and `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`.

- Direct static checks: the repository format and analyzer runs skip `.claude/` on this host. `Invoke-ScriptAnalyzer` with the repository settings and `Invoke-Formatter` in check form were run directly on the three files: exit 0, 0 findings, and no format difference.
- `cmp` reports no difference between the hook and its bundle copy.
- The command function and its path function have 69 lines together; before, they had 72.
- Additional check: 60000 random texts with a fixed seed were filtered with the plain-text rule. For each of the 3547 accepted texts, `bash` and `sh` gave the same words as `ConvertTo-CommandLineToken`.
- Queue timeouts (exit 75, no test ran): 4 for pester and 3 for pytest. One earlier pester call ended with exit 1 before any test, because its paths were separated by commas instead of spaces.

## Deviation

The plan says that `Test-OrchestrationTaskTrialPath` needs only the parent-segment and in-W checks. It also has a check for white space at an end of the path. `Get-HookTargetWorktreeRelativePath` trims white space, so a quoted `<W>` with a space at its end, which is another path for the shell, was read as W.

## Selection

The mirrored test file, the suites that name the hook or load the gate for the legs beside it, the guard suite for hook dependencies, and the contract tests of the bundle copy.

- `pester`: `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`, `enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1`, and `enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1` below `tests/scripts/claude-hooks/`, and `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `pytest`: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`
