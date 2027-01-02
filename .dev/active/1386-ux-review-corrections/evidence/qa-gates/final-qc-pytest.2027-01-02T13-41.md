# Final QC: full pytest run (issue #1386)

Timestamp: 2027-01-02T13-41
Head: 10d1ba871a0369f4e45591087efeb0cea6e3dabd
Command: `env -u VIRTUAL_ENV sh run-test-suite.sh pytest --cov=src --cov=scripts.dev_tools --cov=packages/discovery-runtime/src --cov=.claude/lib/docs/python --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json` (the suite adds `-n auto`; the folders were given as absolute paths of the worktree)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 130
Output Summary: 18129 passed, 0 failed, 7 skipped. Repository line coverage 98.04 percent (36157 / 36881) and branch coverage 95.60 percent (13440 / 14058). The terminal table prints the same totals: 36881 statements, 724 missed, 14058 branches, 97 percent combined.

Count difference to the reference of [P0-T3] (18129 passed, 0 failed, 7 skipped): none. The coverage figures equal the reference figures. No Python file changes in this item.
