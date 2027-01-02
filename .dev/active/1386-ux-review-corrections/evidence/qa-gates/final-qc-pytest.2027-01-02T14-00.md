# Final QC: full pytest run, second pass (issue #1386)

Timestamp: 2027-01-02T14-00
Head: 863578236e98bc22dfb5d1d928df7ebce15c1667
Command: `env -u VIRTUAL_ENV sh run-test-suite.sh pytest --cov=src --cov=scripts.dev_tools --cov=packages/discovery-runtime/src --cov=.claude/lib/docs/python --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json` (the suite adds `-n auto`; the folders were given as absolute paths of the worktree)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`
Duration seconds: 134
Output Summary: 18129 passed, 0 failed, 7 skipped. Repository line coverage 98.04 percent (36157 / 36881) and branch coverage 95.60 percent (13440 / 14058). The terminal table prints the same totals: 36881 statements, 724 missed, 14058 branches, 97 percent combined.

Count difference to the reference of [P0-T3] (18129 passed, 0 failed, 7 skipped): none. The coverage figures equal the reference figures. No Python file changes in this item.
