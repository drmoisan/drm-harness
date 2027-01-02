# Final QA confirmation pass: pytest (issue #1327)

Timestamp: 2027-01-01T21-26
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1327-pytest-confirm.json` (the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Head SHA: 68a0ce773d9ed2fe848579ce8b40b8908d100198
Pass type: confirmation
Tier: CURRENT
Restart reason: none. This pass follows the merge a92222af0 of the integration branch and commit fc4a29d38; no full run had been made on this tree.
Trigger files: none
Duration seconds: 136

Output Summary:

- Run started 2027-01-01T21-09 UTC and ended 2027-01-01T21-11 UTC (pytest session 133.59 s).
- 17956 passed, 7 skipped, 0 failed.
- `scripts.dev_tools` line coverage: 18504 of 19122, 96.7681% (96.77%); branch coverage: 6534 of 7030, 92.9445% (92.94%). Thresholds: line at least 85%, branch at least 75%.
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py`: line 111 of 113, 98.23%; branch 16 of 18, 88.89%.
- Queue timeouts (launcher exit 75): 0.

## Comparison

| Run | Passed | Failed | Skipped | Line coverage | Branch coverage |
| --- | --- | --- | --- | --- | --- |
| Phase 0 baseline (`pytest-baseline.2027-01-01T10-21.md`) | 17814 | 0 | 7 | 18346 of 18964, 96.7412% | 6468 of 6964, 92.8777% |
| Previous final pass at 85b6a6360 (`pytest-final.2027-01-01T18-02.md`) | 17816 | 0 | 7 | 18347 of 18965, 96.7414% | 6468 of 6964, 92.8777% |
| This pass at 68a0ce773 | 17956 | 0 | 7 | 18504 of 19122, 96.7681% | 6534 of 7030, 92.9445% |

- No new failing test and no repo-wide drop.
- Per-file comparison of the JSON report of this pass with SCRATCH/issue-1327-pytest-baseline.json and with SCRATCH/issue-1327-pytest-final.json (233 files in each earlier report, 235 in this one): no file is absent and no file has a lower line or branch percentage than in either earlier report.
- The added tests and the two added files come from the merge a92222af0 of the integration branch.
