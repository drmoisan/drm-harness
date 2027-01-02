# Final QC: full Pester run, remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983
Command: `run-test-suite.sh pester` (launcher, no argument; the `.venv/bin` folder of the worktree appended to PATH)
EXIT_CODE: 0
Run finished: 2027-01-02T14-43
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 433
Output Summary: 1110 test files, 46138 tests: 46125 passed, 0 failed, 13 skipped. Repo-wide line coverage 59262/60879 (97.34%).

| File | Baseline [P0-T1] | Post-change | Executable lines added in the cycle | Added lines not covered |
| --- | --- | --- | --- | --- |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 150/156 (96.15%) | 160/166 (96.39%) | 12 | 0 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 152/161 (94.41%) | 162/171 (94.74%) | 12 | 0 |

Repo-wide: 59242/60859 before and 59262/60879 after, both 97.34 percent; the unrounded value rises from 97.3430 to 97.3439.

Count difference to [P0-T1] (45933 tests in 1110 files): 205 more tests. 93 are in the Claude ApprovedGates file, 92 in the Codex ApprovedGates file, and 20 in `ux-review-corrections-text-contract.Tests.ps1`. No test was removed.

Named suites: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 passed, 0 failed; `test-name-uniqueness.Tests.ps1` 5 passed, 0 failed.

The 13 skipped tests are the 13 of the baseline, compared by name. PowerShell has no branch gate.
