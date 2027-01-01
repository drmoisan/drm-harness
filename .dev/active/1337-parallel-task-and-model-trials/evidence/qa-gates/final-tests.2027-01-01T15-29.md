# Final test runs

Timestamp: 2027-01-01T15-29
Command: the four launcher commands below, run in sequence by `sh SCRATCH/all4.sh final jest` at commit `7eac7398a550b9ffc7103367ff4c74567bf67bf5`
EXIT_CODE: 0 for each
Output Summary: the four full suites passed with zero failing tests. No run was repeated.

| Suite | Command | Exit | Passed | Failed | Skipped |
|---|---|---|---|---|---|
| `pester` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 0 | 36956 | 0 | 19 |
| `pytest` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch -q` | 0 | 17688 | 0 | 7 |
| `jest` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov` | 0 | 7768 | 0 | 1 |
| `jest-extension` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov` | 0 | 7751 | 0 | 1 |

| Suite | Pass type | Tier | Restart reason | Trigger files | Duration seconds (with queue) |
|---|---|---|---|---|---|
| `pester` | full | measured T6, effective CURRENT | none | none | 625 |
| `pytest` | full | measured T6, effective CURRENT | none | none | 784 |
| `jest` | full | measured T0, effective CURRENT | none | none | 126 |
| `jest-extension` | full | measured T0, effective CURRENT | none | none | 36 |

The tier is the result of `Invoke-TestCadence.ps1 resolve -Runtime claude`. The cadence of `pester` and `pytest` is CURRENT with the reason DIAGNOSTIC_FAILED, and that of the Jest suites is CURRENT with the reason TIER_T0, so each suite had one full local run.
