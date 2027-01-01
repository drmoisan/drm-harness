# Preflight Fixes

Timestamp: 2027-01-01T09-14
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/plan.2027-01-01T03-52.md

1. [P2-T5], incorrect citation. The Diagnostics suite target is the absent synthetic path `/wt/item-a`, not a `/synthetic-worktrees/` path. The task text is corrected.
2. [P2-T5], missing test. Inventory row PF-001 covers the body of `Get-StandaloneWorktreeCheckpointText` for an existing and an absent file.
3. [P3-T3], missing test. Inventory row PF-002 and the task text name `test_parallel_orchestrator_permission_contracts.py`, and state how the parallel-orchestrate skill names the helper without a new `tools` grant.
4. [P1-T1] and [P2-T6], missing test. Inventory row PF-003 and both task texts name the epic-state isolation requirement of `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` for new gate suites.
5. R-185, wrong test citation. The forced epic-planner rows of the GATE-PW suites assert a deny, so the row now cites only the GATE-ST forced-allow row.

Not fixed here: `quality-tiers.yml` is missing from [P3-T1] and the write set. This is a file-set defect and is returned to the planner.
