Timestamp: 2027-01-01T22-32
Command: sh SCRATCH/issue-1367-files.sh <changed files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <changed test files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` (new, 120 lines).
- Format and analyzer: no formatter change, 0 findings. Selection rule: the changed test file.
- Pester: PA-01 (18 rows) and PA-03 (4 rows) fail on assertions. PA-02 (11 rows) passes.
- PA-02 holds every first command of PA-01 on its own. The second commands with an inline `--body` are already denied on their own by an existing rule and are not controls.
