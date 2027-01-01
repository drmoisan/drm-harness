# Final run, jest-extension suite (P2-T2)

Timestamp: 2027-01-01T04-10
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary
EXIT_CODE: 0
Output Summary: 453 suites passed; 7483 tests passed, 0 failed, 1 skipped (7484 total).
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 113

One earlier attempt ended with exit 75 (queue timeout); it ran no test. The duration includes the wait in the queue; Jest reports 30.6 s for the run.

| Scope | Lines | Branches |
|---|---|---|
| Repo-wide (the suite) | 79719/81550, 97.75% | 12816/13446, 95.31% |
| `src/discovery-root-grant.ts` | 516/516, 100% | 110/110, 100% |
| `src/repo-automation-service-discovery-agent.ts` | 408/432, 94.44% | 57/60, 95% |
