# Final full Pester run (issue #1364)

Timestamp: 2027-01-01T18-14
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`
EXIT_CODE: 0
Output Summary: 37,012 tests: 36,989 passed, 0 failed, 19 skipped, 4 not run. Line coverage 97.17 percent (53,798 of 55,365). Both full-run targets are met.
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 530.5

| Figure | Before (P0-T2, same worktree) | After | Target |
|---|---|---|---|
| Wall time without queue wait | 569.8 s | 530.3 s | at most 604 s (AC-25): met |
| Peak of workers plus runner (RSS) | 11,727 MB | 4,228 MB | at most 8 GB (AC-24): met |
| Peak of the workers (RSS) | 11,584 MB | 3,875 MB | |
| Peak of the runner | 146 MB | 728 MB | |
| Largest worker | 3,576 MB | 1,638 MB | |
| Least available memory of the machine | 6,752 MB | 12,986 MB | |
| Load average: start, mean, maximum | 4.5, 6.2, 14.4 | 1.4, 6.2, 8.8 | |

- 20 batches ran on 4 workers. The worktree's `.venv/bin` was first on PATH, as P0-T2 states.
- The tests themselves take most of the time: their sum is 1,815 s, or 454 s for each of 4 workers. The preparation of coverage takes 16 s. During 86 s at the end and between batches, fewer than 4 workers ran.
