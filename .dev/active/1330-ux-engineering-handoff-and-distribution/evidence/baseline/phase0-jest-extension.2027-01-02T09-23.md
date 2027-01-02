# Phase 0 baseline: jest-extension (issue #1330)

Timestamp: 2027-01-02T09-23
Head: 33ce10e54 (no source file differs from the merged tree 71cd4d59a)
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-base`
EXIT_CODE: 0
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`)
Pass type: full
Tier: CURRENT
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause is recorded
Duration seconds: 45

Output Summary: 465 suites; 7928 passed, 0 failed, 1 skipped. Repository line coverage 97.78 percent and branch coverage 95.41 percent.

## Coverage

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository (`extensions/drm-harness/src`) | 80957 / 82788 | 97.78% | 13164 / 13797 | 95.41% |
| `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` | 414 / 420 | 98.57% | 71 / 74 | 95.94% |

## Skipped tests

1 of the push-down privacy lowercase suite (Unicode version of the host).
