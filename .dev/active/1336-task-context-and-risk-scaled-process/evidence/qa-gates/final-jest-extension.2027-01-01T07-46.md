Timestamp: 2027-01-01T07-46
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: the final QA loop was restarted on the tree that includes the merge of `origin/main` (`49c91879d`)
Trigger files: none
Duration seconds: 32
Output Summary:
- 7744 passed, 0 failed, 1 skipped; 457 suites. No threshold error.
- Four earlier attempts ended with exit 75, a launcher queue timeout while suites of another worktree held the lock. No test ran in them.
- Repository: line 97.77%, branch 95.34%.
- `extensions/drm-harness/src/lib/validate/plan-gate-context.ts`: line 100%, branch 95.77%.
- `extensions/drm-harness/src/lib/validate/orchestrator-state-route-decision.ts`: line 100%, branch 100%.
- `extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts`: line 100%, branch 100%.
- `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts`: line 100%, branch 97.43%.
- `extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts`: line 98.99%, branch 96.34%.
