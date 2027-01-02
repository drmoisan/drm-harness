# Final QC: full Pester run, second pass (issue #1386)

Timestamp: 2027-01-02T13-57
Head: 93b027b172e5d89795cc652f8a1e886bb70af956
Command: `run-test-suite.sh pester` (launcher, no argument; the `.venv/bin` folder of the worktree appended to PATH)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`
Duration seconds: 432
Output Summary: 1110 test files, 45933 tests: 45920 passed, 0 failed, 13 skipped. Repo-wide line coverage 59242/60859 (97.34%).

| File | Lines covered | Line coverage | Executable lines added | Added lines not covered |
| --- | --- | --- | --- | --- |
| `.codex/hooks/record-subagent-routing-attestation.ps1` | 201/216 | 93.06% | 1 | 0 |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 173/173 | 100.00% | 2 | 0 |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 173/173 | 100.00% | 2 | 0 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 150/156 | 96.15% | 14 | 0 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 152/161 | 94.41% | 14 | 0 |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 102/102 | 100.00% | 0 (comment text only) | 0 |

Count difference to the baseline (45501 tests in 1105 files): 432 more tests in 5 new files. 410 are in the new files: ApprovedGates 121 (Claude) and 119 (Codex), `Invoke-UxPenpotAdapter.InputFileForm` 17, `ux-review-corrections-text-contract` 144, and `record-subagent-routing-attestation.UxState` 9. 16 are the new rows of `ux-write-boundary-policy.Tests.ps1`. 6 are rows that `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` derives from the new test files. No test was removed.

Count difference to the first pass (45907 tests): 26 more, 13 new rows in each ApprovedGates file.

Named suites: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 passed, 0 failed; `test-name-uniqueness.Tests.ps1` 5 passed, 0 failed.

The 13 skipped tests are the 13 of the baseline.
