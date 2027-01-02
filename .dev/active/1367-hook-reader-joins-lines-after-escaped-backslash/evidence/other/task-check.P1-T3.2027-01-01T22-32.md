Timestamp: 2027-01-01T22-32
Command: sh SCRATCH/issue-1367-files.sh <changed files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <changed test files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` (new, 205 lines), with the same text for each ID as the Claude file.
- Format and analyzer: no formatter change, 0 findings. Selection rule: the changed test file.
- Pester, Codex gate: MM-01 to MM-07 fail on assertions; MM-08 (42 rows) and MM-09 (2 rows) pass.
