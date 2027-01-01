# Baseline of the Jest suites (P0-T2)

Timestamp: 2027-01-01T12-41
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage` and `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage`
EXIT_CODE: 0 for each
Output Summary: both suites passed at the unchanged tree.

| Suite | Passed | Failed | Skipped | Line coverage | Branch coverage | Elapsed seconds (with queue) |
|---|---|---|---|---|---|---|
| `jest` | 7766 | 0 | 1 | 98.57% (87952 of 89227) | 94.99% (13849 of 14579) | 241 |
| `jest-extension` | 7749 | 0 | 1 | 97.77% (80354 of 82185) | 95.34% (12969 of 13602) | 71 |

The new TypeScript file of this change is a test, so it has no coverage figure before or after the change.
