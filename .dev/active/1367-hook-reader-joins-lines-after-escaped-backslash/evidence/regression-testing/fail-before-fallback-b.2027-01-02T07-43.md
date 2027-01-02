Timestamp: 2027-01-02T07-43
Command: env -u VIRTUAL_ENV poetry -C <worktree> run sh run-test-suite.sh pester -DurationLimitMinutes 45 -TestPath <the six branch test files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
The 7 measured gate copies held the content of the merge base `633d0cbb4` in the working tree only; the reader was the reader of `main`. No other test ran during that time. Before the change the 14 gate copies had no uncommitted change.
Result: 448 rows, 230 failed, 218 passed, 0 skipped. Every failure is a failed assertion (the message starts with `Expected`). The failing set equals the set that the plan names; no other row failed, and no expected row passed. No queue timeout.

| Rule | Failing rows | Claude | Codex |
|---|---|---|---|
| G1 | MM-01 | 15 | 15 |
| G1 | MM-02 | 24 | 24 |
| G1, G2 | MM-03 | 23 | 23 |
| G1 | MM-04 | 4 | 4 |
| G1, G2 | MM-05 | 8 | 8 |
| G2 | MM-06 `variable as the command word`, `apostrophe in a comment` | 2 | 2 |
| G3 | DM-01, four rows, each by the leg and by the full gate | 8 | 8 |
| G3 | DP-01, the twelve rows without `2 before LF`, each by the leg and by the full gate | 24 | 24 |
| G3 | DP-03 `two merge targets and an integration branch push` | 1 | 1 |
| G4 | PA-01 | 9 | not applicable |
| G4 | PA-03 | 3 | not applicable |

Passing rows in each runtime: the two moved MM-06 rows, MM-07 (5), MM-08 (42), MM-09 (2), MM-10 (1), DM-02 (5 rows, twice), DM-03 (2), the nine DP-01 rows with `2 before LF` (twice), DP-02 (6 rows, twice), the two other DP-03 rows, DP-04 (2); on Claude also PA-02 (11) and PA-04 (2). The other 9 passing rows are the mock probes and the two coverage rows of the Claude merge file.

Restore: the 7 files were restored from `HEAD`. Their SHA-256 values equal those of the baseline `evidence/remediation-baseline/powershell-static.2027-01-02T07-39.md`, and `git status --porcelain` lists no gate copy.
