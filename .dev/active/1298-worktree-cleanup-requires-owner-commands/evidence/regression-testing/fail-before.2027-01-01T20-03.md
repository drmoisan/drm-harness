Timestamp: 2027-01-01T20-03
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the two PlannerWorktree suites and the two Standalone suites>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
Both commands exited 1. The production files are unmodified. Every failure is one of the nine new rows below; all other rows passed (pester: 38 passed, 6 failed in four suites; bats: 816 passed, 3 failed).

Pester rows. Each expected `allow` and observed `deny`.
- R-090, parallel gate, `allows a recorded named parallel planning worktree`. Observed: `PARALLEL_WORKTREE_REMOVAL_BLOCKED: git worktree remove for '/synthetic-worktrees/session/.claude/worktrees/agent-alpha' requires a matching parallel checkpoint items[] record with merge_status in {merged, worktree_removed}. The checkpoint was unreadable, no matching record was found, or merge_status was not yet safe for removal.`
- R-091, parallel gate, `allows a recorded detached parallel planning worktree`. Observed: the same deny text as R-090.
- R-090, epic gate, `allows a recorded named parallel planning worktree`. Observed: `EPIC_WORKTREE_REMOVAL_BLOCKED: git worktree remove for '/synthetic-worktrees/session/.claude/worktrees/agent-alpha' requires either an epic checkpoint features[] record with merge_status in {merged, worktree_removed}, or a parallel-orchestrator checkpoint with route_id == "parallel" whose matching items[] record (matched by worktree_path) has merge_status in {merged, worktree_removed}. No checkpoint authorized this removal. Diagnostics: epic run SessionRoot (checkpoint '/synthetic-worktrees/default-session/artifacts/orchestration/epic-orchestrator-state.json'), no matching features[] record; parallel run SessionRoot (checkpoint '/synthetic-worktrees/default-session/artifacts/orchestration/parallel-orchestrator-state.json'), no matching items[] record.`
- R-091, epic gate, `allows a recorded detached parallel planning worktree`. Observed: the same deny text as R-090 of the epic gate.
- R-170, parallel gate, `allows a merged standalone worktree that satisfies S1 to S7`. Observed: the `PARALLEL_WORKTREE_REMOVAL_BLOCKED` text above for `/synthetic-worktrees/standalone-a`.
- R-170, epic gate, `allows a merged standalone worktree that satisfies S1 to S7`. Observed: the `EPIC_WORKTREE_REMOVAL_BLOCKED` text above for `/synthetic-worktrees/standalone-a`.

Bats rows of `tests/shell/test_cleanup_worktrees_longpaths.bats`. Each expected `stub-git: -c core.longpaths=true worktree remove <path>`.
- R-250 `remove_worktree_safe passes core.longpaths`. Observed argv: `stub-git: worktree remove /repo-wt/feat`.
- R-251 `cleanup_consolidation_on_abort passes core.longpaths`. Observed argv: `stub-git: worktree remove /repo/main-wt/documentationandmemories`.
- R-252 `remove_detached_worktree passes core.longpaths`. Observed argv: `stub-git: worktree remove /repo-wt/det`.
