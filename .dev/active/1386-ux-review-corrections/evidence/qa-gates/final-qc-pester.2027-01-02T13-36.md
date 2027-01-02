# Final QC: full Pester run (issue #1386)

Timestamp: 2027-01-02T13-36
Head: 077c20fb083f8564d718c70bc8a10fb128a20ab4
Command: `run-test-suite.sh pester` (launcher, no argument; the `.venv/bin` folder of the worktree appended to PATH)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 571
Output Summary: 1110 test files, 45907 tests: 45894 passed, 0 failed, 13 skipped. Repo-wide line coverage 59242/60859 (97.34%).

| File | Lines covered | Line coverage | Executable lines added | Added lines not covered |
| --- | --- | --- | --- | --- |
| `.codex/hooks/record-subagent-routing-attestation.ps1` | 201/216 | 93.06% | 1 | 0 |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 173/173 | 100.00% | 2 | 0 |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 173/173 | 100.00% | 2 | 0 |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 150/156 | 96.15% | 14 | 0 |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 152/161 | 94.41% | 14 | 0 |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 102/102 | 100.00% | 0 (comment text only) | 0 |

Count difference to the baseline (45501 tests in 1105 files): 406 more tests in 5 new files. 384 are in the new files: ApprovedGates 108 (Claude) and 106 (Codex), `Invoke-UxPenpotAdapter.InputFileForm` 17, `ux-review-corrections-text-contract` 144, and `record-subagent-routing-attestation.UxState` 9. 16 are the new rows of `ux-write-boundary-policy.Tests.ps1`. 6 are rows that `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` derives from the new test files. No test was removed.

Named suites: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 passed, 0 failed; `test-name-uniqueness.Tests.ps1` 5 passed, 0 failed.

The 13 skipped tests are the 13 of the baseline.
