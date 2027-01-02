# Task check [P1-T2] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-23
Command: `sh SCRATCH/issue-1327-r3-copy.sh`; `sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-all-files.txt`; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the nine files below>` (launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: `artifacts/pester/pester-junit.xml` of the selection run: 1908 tests, 1908 passed, 0 failed, 0 skipped. Format drift 0 and analyzer findings 0 for the ten files checked. Each entry file equals its bundle copy (`cmp`), and the four copies of the parser file and of the scan file have one hash each. No test file other than the one `BeforeAll` line of `CMD` was edited.

## Changed files

- `.claude/hooks/ux-write-boundary-command.ps1` with its three copies: the inline operator scan is replaced by a call of `ConvertTo-UxWriteBoundaryCommandUnitToken`, and the operator paragraph of `.NOTES` is shortened to a reference to the scan file (479 to 441 lines)
- `.claude/hooks/enforce-ux-write-boundary.ps1` and `.codex/hooks/enforce-ux-write-boundary.ps1`, each with its bundle copy: one guarded dot-source line for `ux-write-boundary-command-scan.ps1`, directly after the line for `hook-command-scanner.ps1`
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`: one dot-source line in `BeforeAll`

## Selection and rule

Rule: the mirrored test files of each changed production file, plus the test files that dot-source or name a changed file.

- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1`
- `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1`
- `tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1`

## Commands

| Command | Exit code | Result |
| --- | --- | --- |
| byte copy and hash count | 0 | 1 distinct hash per twin file; entry files equal their bundle copies |
| format check and analyzer, ten files | 0 | 0 drift, 0 findings |
| launcher `pester`, nine files | 0 | 1908 passed, 0 failed |
