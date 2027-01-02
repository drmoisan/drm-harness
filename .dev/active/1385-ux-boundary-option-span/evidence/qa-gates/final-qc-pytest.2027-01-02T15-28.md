# Final QC pytest (issue #1385, P2-T4)

Timestamp: 2027-01-02T15-28
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:SCRATCH/issue-1385-pycov.json (the suite adds `-n auto`)
EXIT_CODE: 0
Duration seconds: 136
Output Summary: 18129 passed, 0 failed, 7 skipped. Line coverage 98.04% (36157 / 36881), branch coverage 95.60% (13440 / 14058).
Pass type: full
Tier: CURRENT
Restart reason: none (first pass)
Trigger files: none
Head: 107d24041ab2d453d8e20cbdb11f9df0ceea4dcc (the record commits after it change evidence files only)

- The measured files are those of the baseline: the totals of statements and branches are equal.
