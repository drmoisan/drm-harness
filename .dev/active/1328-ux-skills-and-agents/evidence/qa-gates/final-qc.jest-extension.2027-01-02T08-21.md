# Final QC: jest-extension

Timestamp: 2027-01-02T08-21
Command: run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-final (launcher named by its absolute path)
EXIT_CODE: 0
Output Summary: 465 suites passed; 7928 tests passed, 1 skipped (the same conditional skip as in the baseline), 0 failed. The coverage thresholds of the configuration passed.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 42
Queue timeouts (launcher exit 75): 0
Failing tests: none

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Extension | 80957 / 82788 | 97.79% | 13164 / 13797 | 95.41% |
| `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` | 471 / 492 | 95.73% | 117 / 124 | 94.35% |
| `extensions/drm-harness/src/lib/development-docs/write-scopes.ts` | 269 / 269 | 100.00% | 26 / 26 | 100.00% |
