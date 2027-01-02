# Shard weights from the concurrent probe runs

Timestamp: 2027-01-01T23-44
Command: pwsh -File SCRATCH/issue-1370-weights2.ps1; python3 SCRATCH/issue-1370-recalc2.py
EXIT_CODE: 0
Output Summary: replaces the weights of 2027-01-01T21-27. Source: runs 53216604426 (newest) and 53211816674, 1008 files each. ConvertFrom-PoshQCShardWeightJson accepts the file; its keys equal the file set of run 53216604426 in ordinal order; an independent recalculation in Python finds 0 differences.

Reason: files that start processes take longer when four processes run at the same time. With the old weights, shards 3, 4, and 6 carried about 23 minutes of test time and shards 1, 2, and 5 about 10 to 13.

Calculated minutes of test time per shard, which four workers share (new medians; total 102.6):

| Weights | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Before | 11.8 | 10.3 | 22.0 | 22.8 | 12.7 | 23.0 |
| After | 17.1 | 17.1 | 17.1 | 17.1 | 17.1 | 17.1 |

Files per shard after: 167, 168, 169, 168, 168, 168. Slowest file: enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1, median 348 seconds; it is the lower bound of its shard. No run has used the new weights yet; the pull request shows the effect.
