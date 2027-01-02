# Shard weights

Timestamp: 2027-01-01T21-27
Command: pwsh -File SCRATCH/issue-1370-weights.ps1; python3 SCRATCH/issue-1370-recalc.py
EXIT_CODE: 0
Output Summary: ConvertFrom-PoshQCShardWeightJson accepts the file; its keys equal the 1005 files of run 53187705660; keys are in ordinal order; an independent recalculation in Python finds 0 differences.

Files per run: 53187705660 has 1005, 53183236543 has 998, 53182870088 has 998, 53180129551 has 991.

Calculated minutes of test time per shard (new medians; total 69.4):

| Weights | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Before | 14.8 | 12.8 | 8.7 | 10.6 | 9.8 | 12.7 |
| After | 11.6 | 11.6 | 11.6 | 11.6 | 11.6 | 11.6 |

Files per shard after: 156, 168, 170, 170, 171, 170. Slowest file: enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 with a median of 513 seconds.
