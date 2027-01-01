# Phase 0 baseline: jest-extension (#1007)

Timestamp: 2027-01-01T01-05
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary
EXIT_CODE: 0
Output Summary: 450 suites passed of 450; 7375 tests passed, 0 failed, 1 skipped, 7376 total; repo-wide coverage 97.73% lines and 95.26% branches.

Pass type: full
Tier: CURRENT
Duration seconds: 38

| Scope | Lines | Branches |
|---|---|---|
| Repo-wide (`extensions/drm-harness/src`) | 97.73% (79193/81028) | 95.26% (12722/13355) |
| `src/discovery-root-grant.ts` | 99.35% (309/311) | 98.48% (65/66) |
| `src/repo-automation-service-discovery-agent.ts` | 92.85% (338/364) | 91.66% (44/48) |

Figures read from `extensions/drm-harness/coverage/coverage-summary.json` written by this run.
