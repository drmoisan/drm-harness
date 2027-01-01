# Phase 0 baseline: Jest (drm-harness extension)

Timestamp: 2027-01-01T04-38
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/issue-1326-jest-baseline`
EXIT_CODE: 0
Duration seconds: 76
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- 454 suites passed; 7606 tests passed, 0 failed, 1 skipped (7607 total); no coverage-threshold failure.
- Pre-existing failures: none. Queue timeouts: 1 (start 2027-01-01T04-35 UTC; the lock was held by a jest-extension run of another worktree, issue 1336; the same command was re-run).
- Coverage, total and per file:

- `total`: line 79911 of 81742, 97.76%; branch 12849 of 13480, 95.31%
- `src/mcp-repo-automation-tool-definitions.ts`: line 450 of 450, 100%; branch 0 of 0, 100%
- `src/mcp-tool-definitions.ts`: line 487 of 487, 100%; branch 0 of 0, 100%
- `src/mcp-tool-inputs.ts`: line 455 of 479, 94.98%; branch 76 of 80, 95%
- `src/lib/push-down/codex-agents-customizations.ts`: line 411 of 417, 98.56%; branch 71 of 74, 95.94%
- `src/lib/validate/orchestration-artifacts.ts`: line 375 of 375, 100%; branch 82 of 84, 97.61%
