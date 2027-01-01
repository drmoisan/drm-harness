# Fail-before proof of finding F1 (P1-T1)

Timestamp: 2027-01-01T15-47
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 13 tests passed and 1 failed, before the production edit. The failed test is `denies each command outside the accepted forms`. It stops at the first new case: "Expected $false, because git -C /synthetic-worktrees/item-trial-P1-T1 commit -m 'x>out.txt' -m x>out.txt, but got $true."

A test stops at its first failing case. `SCRATCH/issue-1337-f1cases.ps1` therefore called `Test-OrchestrationTaskTrialCommand` once for each new case, also before the production edit. In the table, `\n` stands for a line break.

| # | Command | Required | Before the correction |
|---|---|---|---|
| 1 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m 'x>out.txt' -m x>out.txt` | declined | accepted |
| 2 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m 'x>/synthetic-worktrees/other/p' -m x>/synthetic-worktrees/other/p` | declined | accepted |
| 3 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m "x>out.txt" -F x>out.txt` | declined | accepted |
| 4 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m '>' -m > out.txt` | declined | accepted |
| 5 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m x # -m '\n > out.txt #'` | declined | accepted |
| 6 | `git -C /synthetic-worktrees/item-trial-P1-T1 commit -m x -o/synthetic-worktrees/other/a.ps1` | declined | accepted |
| 7 | `poetry -C /synthetic-worktrees/item-trial-P1-T1 run ruff check -o/synthetic-worktrees/other/x.txt a.py` | declined | accepted |
| 8 | `poetry -C /synthetic-worktrees/item-trial-P1-T1 run ruff check -o/synthetic-worktrees/item-trial-P1-T1/x.txt scripts/a.py` | accepted | accepted |

Cases 1 to 7 are the new denied cases, and the predicate accepted each of them. Case 8 is the new accepted case of `allows each call type in a listed trial worktree`. It was accepted before as well and protects against a correction that declines too much.
