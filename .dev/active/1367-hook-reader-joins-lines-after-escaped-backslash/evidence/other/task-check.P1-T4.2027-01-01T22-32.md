Timestamp: 2027-01-01T22-32
Command: sh SCRATCH/issue-1367-files.sh <changed files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <changed test files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` (new, 157 lines), one Describe for each runtime.
- Format and analyzer: no formatter change, 0 findings. Selection rule: the changed test file.
- Pester: DM-01 fails on assertions (24 rows: six texts, leg and full gate, two runtimes). DM-02 (16 rows) and DM-03 (4 rows) pass.
