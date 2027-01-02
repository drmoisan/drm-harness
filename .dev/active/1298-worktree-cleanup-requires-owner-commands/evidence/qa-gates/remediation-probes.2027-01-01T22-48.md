Timestamp: 2027-01-01T22-48
Command: sh SCRATCH/rem-probe.sh (the probe script of the review, extended with probes 13 to 17), then python3 SCRATCH/rem-ptab.py
EXIT_CODE: 0
Output Summary: 17 probes on both real gate scripts, 34 of 34 rows as required. Each probe was also evaluated with the hooks of the reviewed head a442464a8, taken from git archive into SCRATCH.

Setup: a throwaway repository and its worktrees below SCRATCH. Only gate payloads were evaluated; no git worktree remove was run, and no worktree of this repository was touched. SCRATCH/repo below is the throwaway main checkout.

First run: probe 16 denied with the same text on both heads, because the throwaway repository had no refs/remotes/origin/epic/alpha, which the epic record names. The ref was added and the whole table was evaluated again. No production file changed between the runs. Probe 12 also writes the diagnostic WORKTREE_RUN_CHECKPOINT_UNREADABLE of the unchanged shared reader to stderr.

| Probe | Gate | Reviewed head | Corrected | Refusal sentence of the corrected gate | Text equals the reviewed head | Result |
|---|---|---|---|---|---|---|
| 1 merged clean standalone | epic | allow | allow | - | yes | PASS |
| 1 merged clean standalone | parallel | allow | allow | - | yes | PASS |
| 2 force flag | epic | deny | deny | STANDALONE_WORKTREE_COMMAND_NOT_PLAIN: the worktree is removed only by a plain git worktree remove command. | yes | PASS |
| 2 force flag | parallel | deny | deny | STANDALONE_WORKTREE_COMMAND_NOT_PLAIN: the worktree is removed only by a plain git worktree remove command. | yes | PASS |
| 3 untracked file | epic | deny | deny | STANDALONE_WORKTREE_DIRTY: the worktree has uncommitted or untracked changes. | yes | PASS |
| 3 untracked file | parallel | deny | deny | STANDALONE_WORKTREE_DIRTY: the worktree has uncommitted or untracked changes. | yes | PASS |
| 4 parallel checkpoint records the PR | epic | deny | deny | STANDALONE_WORKTREE_RUN_RECORDED: an epic or parallel checkpoint records pull request 5 or the worktree, or could not be resolved. | yes | PASS |
| 4 parallel checkpoint records the PR | parallel | deny | deny | STANDALONE_WORKTREE_RUN_RECORDED: an epic or parallel checkpoint records pull request 5 or the worktree, or could not be resolved. | yes | PASS |
| 5 truncated parallel checkpoint | epic | allow | deny | STANDALONE_WORKTREE_RUN_RECORDED: the checkpoint 'SCRATCH/repo/artifacts/orchestration/parallel-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 5 truncated parallel checkpoint | parallel | allow | deny | STANDALONE_WORKTREE_RUN_RECORDED: the checkpoint 'SCRATCH/repo/artifacts/orchestration/parallel-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 6 truncated epic checkpoint | epic | allow | deny | STANDALONE_WORKTREE_RUN_RECORDED: the checkpoint 'SCRATCH/repo/artifacts/orchestration/epic-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 6 truncated epic checkpoint | parallel | allow | deny | STANDALONE_WORKTREE_RUN_RECORDED: the checkpoint 'SCRATCH/repo/artifacts/orchestration/epic-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 7 nested registered worktree with uncommitted work | epic | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 7 nested registered worktree with uncommitted work | parallel | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 8 nested worktree locked by a live process | epic | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 8 nested worktree locked by a live process | parallel | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 9 planning record | epic | allow | allow | - | yes | PASS |
| 9 planning record | parallel | allow | allow | - | yes | PASS |
| 10 planning record, unfinished item | epic | deny | deny | PLANNER_WORKTREE_IN_USE: U6 a live parallel-orchestrator checkpoint records the worktree of branch 'plan' on an unfinished item. | yes | PASS |
| 10 planning record, unfinished item | parallel | deny | deny | PLANNER_WORKTREE_IN_USE: U6 a live parallel-orchestrator checkpoint records the worktree of branch 'plan' on an unfinished item. | yes | PASS |
| 11 planning record, truncated parallel checkpoint | epic | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo/artifacts/orchestration/parallel-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 11 planning record, truncated parallel checkpoint | parallel | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo/artifacts/orchestration/parallel-orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 12 planning record, unreadable target checkpoint | epic | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo/.claude/worktrees/agent-plan/artifacts/orchestration/orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 12 planning record, unreadable target checkpoint | parallel | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo/.claude/worktrees/agent-plan/artifacts/orchestration/orchestrator-state.json' cannot be read as a JSON object. | no | PASS |
| 13 sibling worktrees only, one shares the name prefix | epic | allow | allow | - | yes | PASS |
| 13 sibling worktrees only, one shares the name prefix | parallel | allow | allow | - | yes | PASS |
| 14 registered inner worktree, directory missing | epic | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 14 registered inner worktree, directory missing | parallel | allow | deny | STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree 'SCRATCH/repo-wt/.claude/worktrees/agent-inner'. | no | PASS |
| 15 second planner checkpoint truncated | epic | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo-other/artifacts/orchestration/parallel-planner-state.json' cannot be read as a JSON object. | no | PASS |
| 15 second planner checkpoint truncated | parallel | allow | deny | PLANNER_WORKTREE_IN_USE: the checkpoint 'SCRATCH/repo-other/artifacts/orchestration/parallel-planner-state.json' cannot be read as a JSON object. | no | PASS |
| 16 epic planner record, truncated parallel checkpoint | epic | allow | allow | - | yes | PASS |
| 16 epic planner record, truncated parallel checkpoint | parallel | allow | allow | - | yes | PASS |
| 17 unrecorded target, truncated run checkpoint | epic | deny | deny | - | yes | PASS |
| 17 unrecorded target, truncated run checkpoint | parallel | deny | deny | - | yes | PASS |

Failing probes: 0

Repeat on the gated tree: after this table, the header comment of enforce-worktree-removal-gate-standalone.ps1 was re-wrapped. The 17 probes were evaluated again on the tree that passed the phase gate. The table is identical.
