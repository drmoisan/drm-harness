# Phase 0 baseline: Jest contract selection (P0-T3)

Timestamp: 2026-12-31T18-30
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <the 7 files of the Jest contract selection>
EXIT_CODE: 0
Output Summary: 7 suites passed; 157 tests passed, 0 failed. No coverage was collected.

Selection: the 7 `extensions/drm-harness/test/` files listed under "Jest contract selection" in the plan's `## Test Selections`.

No TypeScript file changes, so no TypeScript static or coverage baseline applies.

`extensions/drm-harness/node_modules` was absent. It was installed first with `npm ci` from the committed lock file (2026-12-31T18-13, exit 0); no tracked file changed.

Queue timeouts (exit 75, lock held by another worktree's run) preceded this run, in the attempts that started at 18-26, 18-27, and 18-29. They are not failures.
