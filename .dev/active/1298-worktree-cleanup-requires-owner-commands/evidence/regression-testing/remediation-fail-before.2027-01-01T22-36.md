Timestamp: 2027-01-01T22-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath (the seven EpicStateIsolation suites, the five enforce-worktree-removal-gate-*.Tests.ps1 suites, and the two Standalone and two PlannerWorktree gate suites)
EXIT_CODE: 1
Expected: failure ([expect-fail] task P1-T1)
Output Summary: 1187 rows, 42 failed, 1145 passed. The production files were unchanged at a442464a8 (git diff of .claude and extensions against HEAD is empty). Each failing row expects a refusal and observed an allow. The 42 rows are exactly the rows added by this task, including the moved U6 row (R-115 of the earlier inventory, now R-022). No existing row failed.

Setup note: on the uncorrected code the two new state seams do not exist, so the mocks of those seams were registered only when Get-Command found them. [P1-T2] removes that condition from the suites.

Failing rows:

- FAIL | enforce-epic-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree that contains a registered worktree | But was:  'allow'
- FAIL | enforce-epic-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree with a truncated epic checkpoint | But was:  'allow'
- FAIL | enforce-epic-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree with a truncated parallel checkpoint | But was:  'allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree that contains a registered worktree | But was:  'allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree with a truncated parallel checkpoint | But was:  'allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree with an unreadable target checkpoint | But was:  'allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses IN_USE and names the inner worktree for a named record | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses IN_USE and names the inner worktree for a detached record | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses for a clean inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses for a locked inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses for a prunable inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.registered worktrees inside the target.refuses for a bare inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for a truncated epic-orchestrator-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for a truncated parallel-orchestrator-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for a truncated epic-planner-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for a truncated parallel-planner-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for an unreadable epic-orchestrator-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for an unreadable parallel-orchestrator-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for an unreadable epic-planner-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for an unreadable parallel-planner-state.json | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses IN_USE for an unreadable target checkpoint | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 state checks.checkpoints that cannot be read.refuses for a truncated checkpoint below the second live root | But was:  'Allow'
- FAIL | enforce-epic-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree that contains a registered worktree | But was:  'allow'
- FAIL | enforce-epic-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree with a truncated parallel checkpoint | But was:  'allow'
- FAIL | enforce-epic-worktree-removal-gate.ps1 planner branch.parallel planner rows (issue #1298).denies a parallel planning worktree with an unreadable target checkpoint | But was:  'allow'
- FAIL | enforce-worktree-removal-gate-planner.ps1 parallel records.in-use conditions.refuses an unparseable parallel-orchestrator checkpoint of a parallel record | But was:  'Allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree that contains a registered worktree | But was:  'allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree with a truncated epic checkpoint | But was:  'allow'
- FAIL | enforce-parallel-worktree-removal-gate.ps1 standalone branch.refusals.denies a standalone worktree with a truncated parallel checkpoint | But was:  'allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.registered worktrees inside the target.refuses IN_USE and names the inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.registered worktrees inside the target.refuses for a clean inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.registered worktrees inside the target.refuses for a locked inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.registered worktrees inside the target.refuses for a prunable inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.registered worktrees inside the target.refuses for a bare inner worktree | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.real run-record resolver.refuses RUN_RECORDED through the real resolver for a truncated epic checkpoint | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.real run-record resolver.refuses RUN_RECORDED through the real resolver for a truncated parallel checkpoint | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses RUN_RECORDED and names the file for null text | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses RUN_RECORDED and names the file for empty text | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses RUN_RECORDED and names the file for array text | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses RUN_RECORDED and names the file for scalar text | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses RUN_RECORDED and names the file for JSON null text | But was:  'Allow'
- FAIL | enforce-worktree-removal-gate-standalone.ps1 state checks.run checkpoints that cannot be read.refuses for a truncated checkpoint below the second live root | But was:  'Allow'
