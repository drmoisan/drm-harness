# Fail-before results for finding N1

Timestamp: 2027-01-01T17-12
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites, the Seam suite, and both gate suites>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Production code: unchanged when the run was made.
- 491 tests, 246 failures, 0 skipped: 123 failures for Claude and the same 123 for Codex.
- Per runtime, 15 failures are new rows: 14 fixture rows and the gate row `GATE-K4-OTHER-BRANCH`. The new row `ORDER-K3-BRANCH` passes before and after, because order 8 already denies it.
- Per runtime, the other 108 failures are 107 existing rows that reach the git checks and the aggregate test over all rows. Each fails only because its expected list now holds the `symbolic-ref` call; decisions and denial texts of these rows are unchanged.
- The new Seam row passes: the git seam removes one final line end and keeps an extra empty line.

| New row | Answer of `symbolic-ref -q HEAD` | Result before, both runtimes |
|---|---|---|
| `K4-BRANCH-OTHER` | `refs/heads/main` | admitted |
| `K4-BRANCH-DETACHED` | exit code 1 | admitted |
| `K4-BRANCH-FAILED` | exit code 128 with the expected ref | admitted |
| `K4-BRANCH-TIMEOUT` | exit code 124 | admitted |
| `K4-BRANCH-SEAM` | exit code -1 | admitted |
| `K4-BRANCH-OTHER-EPIC` | another integration branch | admitted |
| `K4-BRANCH-SHORT` | the branch name without `refs/heads/` | admitted |
| `K4-BRANCH-CASE` | another letter case | admitted |
| `K4-BRANCH-INVISIBLE` | an added soft hyphen | admitted |
| `K4-BRANCH-EXTRA-LINE` | a second line | admitted |
| `K4-BRANCH-EMPTY-LINE` | an extra empty line | admitted |
| `K4-BRANCH-TRAILING-SPACE` | a trailing space | admitted |
| `K4-BRANCH-EMPTY` | exit code 0 without text | admitted |
| `ORDER-BRANCH-K4` | `refs/heads/main`, with a merge in progress | denied with the merge-in-progress text |
| `GATE-K4-OTHER-BRANCH` | `refs/heads/main`, through each gate | admitted |
