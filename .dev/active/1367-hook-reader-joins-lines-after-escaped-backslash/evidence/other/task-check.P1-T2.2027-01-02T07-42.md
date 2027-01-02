Timestamp: 2027-01-02T07-42
Command: env -u VIRTUAL_ENV poetry -C <worktree> run sh run-test-suite.sh pester -DurationLimitMinutes 45 -TestPath <the six branch test files>
EXIT_CODE: 0
Output Summary:
Changed files: `enforce-pr-author-skill.MultipleCommand.Tests.ps1`, `enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, and `enforce-epic-merge-gate.MultipleMerge.Tests.ps1` in `tests/scripts/claude-hooks/`, and `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1`.
Selection: the six branch test files of the plan. Result: 448 passed, 0 failed, no queue timeout.
Formatter and analyzer on the four files: no difference, 0 findings. Lines: 137, 162, 230, 208. Both push test files have no diff to `HEAD`. The row texts of the two merge files are equal.

The decision on `main` was read from the decision functions of the merge base, with the reader of the merge base and an empty `PATH`. The direct rows ran by the leg and by the full gate in both runtimes, the merge rows in both runtimes, the author rows on Claude with the real receipt check. Every observed decision equals the disposition table. BS is a backslash, LF a line feed.

Removed rows (9). `main` admits each text only because the reader joins the two commands.

| File | Row | Text | Decision on main |
|---|---|---|---|
| direct | DM-01 `two merges, 2 before LF` | `git -C /plain merge x` BS BS LF `git -C /int merge --no-ff <40 characters a>` | allow, leg does not apply |
| direct | DM-01 `two pulls, 2 before LF` | `git -C /plain pull` BS BS LF `git -C /int pull origin feature/y` | allow, leg does not apply |
| author | PA-01 `two creates, 2 before LF` | `gh pr create --title t --body-file artifacts/pr_body_12.md` BS BS LF and the same command | allow |
| author | PA-01 `create, then label edit, 2 before LF` | the same create, BS BS LF, `gh pr edit 5 --add-label l` | allow |
| author | PA-01 `create, then body edit, 2 before LF` | the same create, BS BS LF, `gh pr edit 6 --body y` | allow |
| author | PA-01 `label edit, then create, 2 before LF` | `gh pr edit 5 --add-label l` BS BS LF, the same create | allow |
| author | PA-01 `label edit, then body edit, 2 before LF` | `gh pr edit 5 --add-label l` BS BS LF `gh pr edit 5 --body-file artifacts/pr_body_12.md` | allow |
| author | PA-01 `body edit, then label edit, 2 before LF` | `gh pr edit 5 --body-file artifacts/pr_body_12.md` BS BS LF `gh pr edit 6 --add-label l` | allow |
| author | PA-01 `body edit, then other edit, 2 before LF` | the same body edit, BS BS LF, `gh pr edit 6 --body-file artifacts/pr_body_12.md` | allow |

Moved rows (4, of which two stand in both merge files). Each text keeps its denial.

| File | Row | Text | Decision on main |
|---|---|---|---|
| both merge files | MM-06 `PowerShell payload with a run before LF`, to `$script:SafetyStopRows` | `pwsh -c 'gh pr merge 12 --merge BS LF --squash'` | deny, `STANDALONE_MERGE_AUTHORIZATION_ABSENT` |
| both merge files | MM-06 `PowerShell payload with a run attached to an option`, to `$script:SafetyStopRows` | the same without the blank before BS | deny, `STANDALONE_MERGE_AUTHORIZATION_ABSENT` |
| author | PA-01 `title edit, then --body, 2 before LF`, to PA-04 | `gh pr edit 5 --title t` BS BS LF `gh pr edit 6 --body y` | deny, `PR_AUTHOR_SKILL_BLOCKED`, inline body |
| author | PA-01 `title edit, then --body=y, 2 before LF`, to PA-04 | the same with `--body=y` | deny, `PR_AUTHOR_SKILL_BLOCKED`, inline body |

Added row: MM-10 `a plain merge of 12 alone` in both merge files; `main` denies it with `STANDALONE_MERGE_AUTHORIZATION_ABSENT`.
The two moved MM-06 rows no longer assert the token of G2. The reason is that the joined payload is one readable merge of 12, so G2 does not apply. The denial is unchanged.
