# Baseline Comparison ([P4-T4])

Timestamp: 2027-01-01T00-18
Command: python3 SCRATCH/issue-1287-pester.py; python3 SCRATCH/issue-1287-cmp.py; python3 SCRATCH/issue-1287-py.py final (comparison of the [P4-T2] and [P4-T3] reports with the [P0-T2] and [P0-T3] reports)
EXIT_CODE: 0
Output Summary: No new failing test and no repo-wide coverage drop in either gate; all thresholds are met. Baselines: evidence/baseline/pester-baseline.2026-12-31T23-18.md and evidence/baseline/pytest-baseline.2026-12-31T23-23.md.

| Gate | Measure | Baseline | Post-change | Change | Threshold | Result |
|---|---|---|---|---|---|---|
| Pester | passed | 34466 | 34480 | +14 (the new suite) | - | PASS |
| Pester | failed | 0 | 0 | 0 | 0 new failures | PASS |
| Pester | skipped | 18 | 18 | 0 | - | PASS |
| Pester | line coverage | 97.07% (52059 of 53629) | 97.07% (52059 of 53629) | 0 | 85% | PASS |
| pytest | passed | 17147 | 17147 | 0 | - | PASS |
| pytest | failed | 0 | 0 | 0 | 0 new failures | PASS |
| pytest | skipped | 6 | 6 | 0 | - | PASS |
| pytest | line coverage | 98.00% (35416 of 36140) | 98.00% (35416 of 36140) | 0 | 85% | PASS |
| pytest | branch coverage | 95.50% (13122 of 13740) | 95.50% (13122 of 13740) | 0 | 75% | PASS |

- Per-file coverage: N/A - no production file changed.
- New-code coverage: N/A - no production file changed.
- PowerShell branch coverage: not measured by Pester, so no branch gate applies.
- The per-file PowerShell line figures of the two reports are equal for all 520 measured files.
