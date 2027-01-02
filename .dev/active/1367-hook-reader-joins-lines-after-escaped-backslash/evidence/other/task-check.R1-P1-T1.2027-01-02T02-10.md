Timestamp: 2027-01-02T02-10
Command: sh SCRATCH/issue-1367-files.sh <both new test files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation*.Tests.ps1
EXIT_CODE: 0
Output Summary:
- Changed files: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MainPush.Tests.ps1` (169 lines) and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-main-push.Tests.ps1` (168 lines).
- Each file has 21 DP-01 texts and 6 DP-02 texts, each through the leg and the full gate, 3 DP-03 rows, 2 DP-04 rows, and the interception probe.
- Format and analyzer: no formatter change, 0 findings.
- Isolation suites: 871 passed, 0 failed. They find both new files by listing the folders.
- The failing run of the new files is in `evidence/regression-testing/fail-before-main-push.*.md` (P1-T2).
