# Final-QC pytest

Timestamp: 2027-01-02T18-04
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1375-coverage.json
EXIT_CODE: 0
Output Summary:
- 18144 passed, 0 failed, 7 skipped (skips declared by existing tests).
- repo-wide line coverage 98.04% (36168/36891); branch coverage 95.61% (13445/14062), from the JSON report.
- integration and golden lanes are excluded by the launcher; CI is their evidence.
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 146
