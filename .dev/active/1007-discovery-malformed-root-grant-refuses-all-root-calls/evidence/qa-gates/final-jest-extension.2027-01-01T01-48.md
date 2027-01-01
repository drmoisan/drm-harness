# Final QA: jest-extension (P4-T3, #1007)

Timestamp: 2027-01-01T01-47
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary
EXIT_CODE: 0
Output Summary: 451 suites passed of 451; 7414 tests passed, 0 failed, 1 skipped, 7415 total; repo-wide coverage 97.74% lines and 95.29% branches.

Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 30

| Scope | Baseline lines | Final lines | Baseline branches | Final branches |
|---|---|---|---|---|
| Repo-wide (`extensions/drm-harness/src`) | 97.73% (79193/81028) | 97.74% (79438/81269) | 95.26% (12722/13355) | 95.29% (12772/13403) |
| `src/discovery-root-grant.ts` | 99.35% (309/311) | 100% (493/493) | 98.48% (65/66) | 100% (105/105) |
| `src/repo-automation-service-discovery-agent.ts` | 92.85% (338/364) | 94.32% (399/423) | 91.66% (44/48) | 94.91% (56/59) |

Both files meet their 90% line and 75% branch entries and are not below the baseline of P0-T3. The run has zero failing tests, so there is no new failing test against that baseline. Figures read from `extensions/drm-harness/coverage/coverage-summary.json` written by this run.
