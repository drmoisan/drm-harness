Timestamp: 2026-12-31T20-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text --coverageReporters=json-summary --json --outputFile=SCRATCH/jest.json
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 71
Output Summary:
- Test Suites: 452 passed, 452 total.
- Tests: 1 skipped, 7510 passed, 7511 total.
- Repository-wide (`extensions/drm-harness`): line 97.74% (79415/81250), branch 95.26% (12762/13396).
- `extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts`: line 100% (305/305), branch 100% (56/56).
- `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts`: line 100% (219/219), branch 97.5% (39/40).
