# Full pytest suite

Timestamp: 2027-01-02T00-17
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:SCRATCH/full-cov.json
EXIT_CODE: 0
Output Summary: 17688 passed, 0 failed, 7 skipped. Line coverage 98.02% (35901 of 36625), branch coverage 95.56% (13314 of 13932).
Pass type: full
Tier: CURRENT
Restart reason: a first green run (17688 passed, 7 skipped) was called without --cov and measured no coverage, so the suite was repeated on the same tree
Trigger files: none
Duration seconds: 181

CI baseline (run 53187705660): 17699 passed, 0 failed, 7 skipped; 98.02% of lines, 95.56% of branches. The 11 missing tests are the two integration-lane files, which run only in CI. No Python file changed.
