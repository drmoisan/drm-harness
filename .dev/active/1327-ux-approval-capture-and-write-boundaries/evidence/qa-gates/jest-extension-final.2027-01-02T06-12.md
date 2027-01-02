# jest-extension-final (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T06-12
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-r4-final` (the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: Full run of the extension Jest suite of the final QA pass: 465 suites passed; 7920 tests passed, 1 skipped, 0 failed. Line coverage 97.78 percent and branch coverage 95.41 percent.

Head: 1fa1f566587b823bc54120cccf0f1e0c6c8d7802
Pass type: full
Tier: CURRENT
Restart reason: none. One full run of the cycle; the commits after 1fa1f5665 change evidence and the checkbox state of the plan only.
Trigger files: none
Duration seconds: 46

- The run started 2027-01-02T06-11 UTC and ended 2027-01-02T06-12 UTC (Jest time 45.547 s).
- Test suites: 465 passed of 465. Tests: 7920 passed, 1 skipped (existing skip), 0 failed, 7921 total.
- Failing tests: none.
- Queue timeouts (launcher exit 75): 0.

## Coverage summary

| Metric | Covered / total | Coverage | Threshold |
| --- | --- | --- | --- |
| Statements | 80942 / 82773 | 97.78% | n/a |
| Branches | 13163 / 13796 | 95.41% | at least 75% |
| Functions | 2473 / 2644 | 93.53% | n/a |
| Lines | 80942 / 82773 | 97.78% | at least 85% |

The cycle changes no TypeScript file; each of the two `core.json` pack manifests gained one line.
