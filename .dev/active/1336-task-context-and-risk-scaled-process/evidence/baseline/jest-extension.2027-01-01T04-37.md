Timestamp: 2027-01-01T04-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov
EXIT_CODE: 0
Duration seconds: 74
Output Summary:
- 7606 passed, 0 failed, 1 skipped; 454 suites. Three earlier attempts ended with exit 75, a queue timeout of 90 seconds each; they are not failures.
- Repository: line 97.76% (79911 of 81742); branch 95.31% (12849 of 13480).
- extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts: line 100%; branch 100%
- extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts: line 100%; branch 97.43%
- extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts: line 98.98%; branch 96.34%
