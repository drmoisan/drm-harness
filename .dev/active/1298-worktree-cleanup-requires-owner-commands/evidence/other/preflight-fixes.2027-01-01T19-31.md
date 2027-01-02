# Preflight Fixes

Timestamp: 2027-01-01T19-31
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/plan.2027-01-01T03-52.md

This pass checked the plan again after `origin/main` (issues #1292, #1331, #1336, #1337, and #1364) was merged into the branch.

1. [P3-T3], incomplete test disposition. The "unchanged and passing" list now names `task-trial-skill-contract` and `risk-scaled-route-contract`, which arrived with the merge. The first reads the orchestrate skill and its Claude bundle copy; the second reads the orchestrate and parallel-orchestrate skills and their Claude bundle copies. No planned edit touches a section or sentence that they pin.
2. [P3-T4], incomplete test disposition. The list now names `epic-plan-fan-in-skill-contract`, which arrived with the merge and pins the order of the records section that the task edits, and `test_epic_skill_script_citations_shipped.py`, an existing test that requires each script cited by the epic-plan skill to be listed in `core.json`.

No task, inventory row, or write-set entry changed.
