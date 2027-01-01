# Verification of finding N1 [P0-T4]

Timestamp: 2027-01-01T17-44
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <57 files: the seven new suites, both direct-leg suites and the direct parity suite, every other enforce-epic-merge-gate suite of both hook folders, the ProcessReduction suites, and the isolation and contract suites of the previous gate>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <the two push-down resource contract files>; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; sh SCRATCH/issue-1331-repostatic.sh; pwsh -NoProfile -File SCRATCH/issue-1331-n-static.ps1; python3 SCRATCH/issue-1331-n-live.py
EXIT_CODE: 0
Output Summary: every command passes on the tree of the [P0-T3] commit. No file was rewritten.

- Pester: 4432 tests, 0 failures, 0 skipped. Seven queue timeouts (exit 75) came before the run.
- pytest: 23 passed. Three queue timeouts came before the run.
- Generation check: exit 0, no drift.
- Direct `Invoke-Formatter` and `Invoke-ScriptAnalyzer` on the 11 PowerShell files of this cycle: 0 changes, 0 findings.
- Repository static checks: PoshQC format, analyze, and leak scan, `black --check`, `ruff`, `pyright`, and the Codex agent variant check each exit 0.
- `gh pr checks 1363` runs after the push, which is not part of this delegation. AC-1, AC-20, and AC-27 stay unchecked until CI has passed on the final head.

| File | Covered lines | Line coverage |
|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | 119 of 119 | 100.00% |
| `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` | 119 of 119 | 100.00% |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (unchanged) | 219 of 219 | 100.00% |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (unchanged) | 219 of 219 | 100.00% |
| `.claude/hooks/enforce-epic-merge-gate.ps1` (unchanged) | 150 of 152 | 98.68% |
| `.codex/hooks/enforce-epic-merge-gate.ps1` (unchanged) | 189 of 192 | 98.44% |

## Probes with the real gates

Each probe ran the real `enforce-epic-merge-gate.ps1` of both runtimes against a scratch repository with a bare origin, a main checkout, a prepared and pushed child, and integration worktrees. "Before" is the reviewed head; "after" is this cycle. Claude and Codex gave the same result in every row.

| Probe | State of the target | `symbolic-ref -q HEAD` there | Before | After |
|---|---|---|---|---|
| Valid merge | normal integration worktree | the expected branch | admit | admit |
| Valid merge with a quoted path and message | the same | the expected branch | admit | admit |
| L1 | registered with a backslash; another folder at the slash form | `refs/heads/main` | admit | deny, stage K4 (checked-out branch) |
| L3, intact | locked worktree below the main checkout | not read by the probe | admit | admit |
| L3 | the same worktree without its `.git` file | `refs/heads/main` | admit | deny, stage K4 (checked-out branch) |
| L5 | folder replaced by a link to another integration worktree | the other integration branch | admit | deny, stage K4 (checked-out branch) |
| L5, detached | folder replaced by a link to a detached worktree | exit code 1 | admit | deny, stage K4 (checked-out branch) |
| Detached integration worktree | git lists no branch for it | exit code 1 | not examined | not examined |

Git completed the valid merge with exit code 0. The last row is outside the route: the leg takes no decision, as at the merge base, because the listed target has no integration branch. It is recorded in `../other/follow-up.2027-01-01T17-21.md`.
