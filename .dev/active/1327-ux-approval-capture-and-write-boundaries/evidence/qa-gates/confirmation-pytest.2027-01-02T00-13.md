# Final QA confirmation pass, cycle 3: pytest (issue #1327, [P3-T5])

Timestamp: 2027-01-02T00-13
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1327-r3-pytest-confirm.json` (the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Head SHA: a7384e21834d711eb4ad6b0e6a1144a94e7c8ca3
Pass type: confirmation
Tier: CURRENT
Restart reason: none. One full run of the cycle; the commits after 761d3d1fb change the plan, two checkboxes, and evidence only.
Trigger files: none
Duration seconds: 183

Output Summary:

- The admitted run started 2027-01-02T00-09 UTC and ended 2027-01-02T00-12 UTC (pytest session 110.07 s).
- 17956 passed, 7 skipped, 0 failed.
- `scripts.dev_tools` line coverage, read from the JSON report: 18504 of 19122, 96.7681% (96.77%); branch coverage: 6534 of 7030, 92.9445% (92.94%). Thresholds: line at least 85%, branch at least 75%.
- The cycle changes no Python file.
- Queue timeouts (launcher exit 75): 5, each before a suite started (the machine lock was held by suites of other worktrees). Each was repeated unchanged; the sixth call ran.

## Comparison

| Run | Passed | Failed | Skipped | Line coverage | Branch coverage |
| --- | --- | --- | --- | --- | --- |
| Phase 0 baseline (`pytest-baseline.2027-01-01T10-21.md`) | 17814 | 0 | 7 | 18346 of 18964, 96.7412% | 6468 of 6964, 92.8777% |
| Confirmation pass of cycle 2 at 68a0ce773 (`confirmation-pytest.2027-01-01T21-26.md`) | 17956 | 0 | 7 | 18504 of 19122, 96.7681% | 6534 of 7030, 92.9445% |
| This pass at a7384e218 | 17956 | 0 | 7 | 18504 of 19122, 96.7681% | 6534 of 7030, 92.9445% |

- No new failing test and no repo-wide drop.
- Per-file comparison of the JSON report of this pass with SCRATCH/issue-1327-pytest-baseline.json (233 files) and with SCRATCH/issue-1327-pytest-confirm.json (235 files): no file is absent and no file has a lower line or branch percentage than in either earlier report.
