# coverage-comparison

Timestamp: 2026-12-31T17-37
Command: sh SCRATCH/issue-1288-covstats.sh shards (merges the four shard coverage reports of the final Pester run with Merge-PoshQCCoverageReport and sums the shard JUnit files); the pytest figures are read from pytest-final.2026-12-31T17-26.md
EXIT_CODE: 0
Output Summary:
- Both Pester runs (baseline and final) had one failing shard, so neither has a merged artifact. Both sides of this comparison are derived from the shard files by the same script.

| Measure | Phase 0 baseline | Final gate | Result |
|---|---|---|---|
| Pester passed | 34433 | 34465 | 32 more tests, no new failure |
| Pester failed | 1 | 1 | the same test on both sides |
| PowerShell repo-wide line coverage | 52014 of 53586, 97.07% (97.066%) | 52057 of 53629, 97.07% (97.069%) | no drop; 1572 uncovered lines on both sides |
| BlastRadiusAccess.psm1 line coverage | 66 of 66, 100.00% | 109 of 109, 100.00% | at or above 85%, no drop |
| Changed and new lines of BlastRadiusAccess.psm1 | not applicable | 0 uncovered lines, 100.00% | covered |
| pytest passed / failed | 17147 / 0 | 17147 / 0 | no new failure |
| Python repo-wide line coverage | 35416 of 36140, 98.00% | 35416 of 36140, 98.00% | no drop |
| Python repo-wide branch coverage | 13122 of 13740, 95.50% | 13122 of 13740, 95.50% | no drop |

- PowerShell has no branch-coverage gate, because Pester does not measure branch coverage.
- Verdict: no new failing test, no per-file drop, and no repo-wide drop. One pre-existing Pester failure remains.
