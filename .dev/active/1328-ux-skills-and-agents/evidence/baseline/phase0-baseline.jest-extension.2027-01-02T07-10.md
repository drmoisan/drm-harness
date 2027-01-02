# Phase 0 baseline: jest-extension (#1328)

Timestamp: 2027-01-02T07-09
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-base` (the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: 465 suites passed; 7920 tests passed, 1 skipped, 0 failed. Repo-wide line coverage 97.78 percent (80942 of 82773) and branch coverage 95.41 percent (13163 of 13796). Each in-scope file is at or above 95.70 percent line and 94.35 percent branch coverage.

Head: 3f7ae43372aa0bdf828dfde2b0c746ccdf7ee579
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`).
Pass type: full
Tier: CURRENT
Duration seconds: 47
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause or disposition is recorded.
Scope: this is the first full run on the tree that combines #1327 with #1370, #1307, #1368, and #1378.

## Coverage

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Extension | 80942 / 82773 | 97.78% | 13163 / 13796 | 95.41% |
| `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` | 468 / 489 | 95.70% | 117 / 124 | 94.35% |
| `extensions/drm-harness/src/lib/development-docs/write-scopes.ts` | 257 / 257 | 100.00% | 25 / 25 | 100.00% |

The per-file `coverageThreshold` entries passed, because the run exited 0.

## Skipped test

One conditional skip in `push-down-privacy-lowercase.test.ts`: the case runs only when the Unicode version of Node equals the version of the committed table. Probe: this host runs Node 20.19.2 with Unicode 16.0, and the table states 17.0. The skip is a host condition; CI runs the case when its Node version matches.

The working tree was clean after the run.
