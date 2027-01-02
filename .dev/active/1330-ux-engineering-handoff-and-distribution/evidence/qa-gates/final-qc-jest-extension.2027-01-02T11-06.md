# Final QC: jest-extension (issue #1330)

Timestamp: 2027-01-02T11-06
Head: 39b9cd202ff5d7965ae517e0393d277e987fc4aa
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage`
EXIT_CODE: 0
Pass type: full
Duration seconds: 39

Output Summary: 467 suites; 7940 passed, 0 failed, 1 skipped. Repository line coverage 97.79 percent and branch coverage 95.41 percent. Every coverage threshold of `jest.config.cjs` holds.

| Scope (`extensions/drm-harness/coverage/lcov.info`) | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository (`extensions/drm-harness/src`) | 80959 / 82790 | 97.79% | 13164 / 13797 | 95.41% |
| `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` (changed) | 416 / 422 | 98.58% | 71 / 74 | 95.95% |

The report was copied to `coverage/lcov.info`; `cmp` finds equal bytes. Skipped test: the same one as in the baseline.
