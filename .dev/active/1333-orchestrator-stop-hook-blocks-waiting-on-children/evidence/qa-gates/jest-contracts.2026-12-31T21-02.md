# Final QA: Jest contract selection (P3-T3)

Timestamp: 2026-12-31T20-47
Command: env XDG_STATE_HOME=<worktree>/artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <62 files>; the same launcher with jest tests/unit/vscode-test-removal.test.ts
EXIT_CODE: 0
Output Summary: extension suite: 62 test files, 1253 passed, 0 failed. Root suite: 1 test file, 2 passed, 0 failed. No coverage was collected.

Pass type: selection
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 18

| Run | Started | Exit code | Passed | Failed |
|---|---|---|---|---|
| `jest-extension`, 62 files, 15 seconds | 2026-12-31T20-47 | 0 | 1253 | 0 |
| `jest` (root), 1 file, 3 seconds | 2026-12-31T21-01 | 0 | 2 | 0 |

Selection: 63 files. It holds the 7 files of the plan's Jest contract selection, which gave 157 passed at baseline and ran here without a failure, and 56 files added because `origin/main` was merged. Rule for the addition: every `*.test.ts` file under `extensions/drm-harness/test/` or `tests/` that names a path main changed since the merge base, by the search tokens listed in the pytest artifact of this task. The integration lane is excluded and runs in CI.

Both runs used the dependencies that `npm ci` installed after the merge. Four waits for free memory preceded the root run (20-48 to 20-56). They are not failures.
