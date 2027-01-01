# Phase 0 baseline, jest-extension suite (P0-T2)

Timestamp: 2027-01-01T03-58
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary
EXIT_CODE: 0
Output Summary: 452 suites passed; 7467 tests passed, 0 failed, 1 skipped (7468 total).
Duration seconds: 70

Local run on the unchanged source: the tier is CURRENT and this suite has no CI baseline. Five earlier attempts ended with exit 75 (queue timeout); they ran no test. The duration includes any wait in the queue; Jest reports 40.9 s for the run.

| Scope | Lines | Branches |
|---|---|---|
| Repo-wide (the suite) | 79687/81518, 97.75% | 12810/13440, 95.31% |
| `src/discovery-root-grant.ts` | 493/493, 100% | 105/105, 100% |
| `src/repo-automation-service-discovery-agent.ts` | 399/423, 94.32% | 56/59, 94.91% |
