Timestamp: 2027-01-02T00-54
Command: run-test-suite.sh pester -DurationLimitMinutes 90
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: pass 1 failed four rows of the isolation discovery guard; pass 2 passed, but the figure of one file was 0.01 points below the baseline
Trigger files: none (the tier is CURRENT)
Duration seconds: 576
Output Summary:
Commit under test: 0860857c7. Result: 41060 passed, 0 failed, 19 skipped (rows of existing suites for another platform or an absent hook; none belongs to this change).
Repository line coverage: 97.24 percent (54978 of 56540 lines).

| Measured copy | Line coverage, percent |
|---|---|
| `.claude/hooks/hook-command-payload.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 100 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 93.15 |
| `.codex/hooks/hook-command-payload.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate-command.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 100 |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 99.48 |

Earlier passes of Phase 2:
- Pass 1, commit 41e76227a: exit 1, 604 s. Shard 1 reported 722 passed and 4 failed; every other shard exited 0. The four rows `AC-4 <Path> complies with the baseline isolation form for every closure seam` failed for three new suites and for `hook-command-consumers.Issue1367.Tests.ps1`, which had the defect since its first commit. The selections of the task checks did not contain the guard, because it finds suites by listing the directory. Corrected in dbd28420f: null baseline mocks in the outermost `BeforeAll`, and the row state in `BeforeEach`. No assertion changed.
- Pass 2, commit dbd28420f: exit 0, 607 s, 41058 passed, 0 failed. `.claude/hooks/enforce-epic-merge-gate.ps1` measured 98.67 percent against the baseline of 98.68: the compacted assignments removed two covered lines, and two old lines had no test. The comparison in CI has no tolerance, so 0860857c7 adds two test rows for these lines.
