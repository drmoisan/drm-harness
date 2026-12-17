# Coverage delta against the Phase 0 baseline (P2-T6)

Timestamp: 2026-12-17T18-36
Command: comparison of the greatest `pester-baseline.*.md` (evidence/baseline, 2026-12-17T18-19) with the greatest `pester-final.*.md` (evidence/qa-gates, 2026-12-17T18-36), both read from the one full gate run each
EXIT_CODE: 0
Output Summary: No new failing test (0 failed in both runs), no per-file or repo-wide coverage drop, and the 85% line threshold is met (97.07%).

| Measure | Baseline | Post-change | Delta |
|---|---|---|---|
| Tests | 34447 | 34447 | 0 |
| Failed | 0 | 0 | 0 |
| Skipped | 18 | 18 | 0 |
| Repo-wide line coverage | 97.07% (52015/53586) | 97.07% (52015/53586) | 0.00 |
| scripts/ci/NpmAuditGate.psm1 | 100.00% (161/161) | 100.00% (161/161) | 0.00 |
| scripts/ci/Invoke-NpmAuditGate.ps1 | 90.91% (50/55) | 90.91% (50/55) | 0.00 |

No production source file changed. The only changed test file edits the assertions of one existing test with no new branch, so new-code coverage is not applicable. The 90.91% figure of Invoke-NpmAuditGate.ps1 is the unchanged pre-existing value (the 85% threshold is met). Branch coverage is not measured by Pester.
