# CI probe comparison

Timestamp: 2027-01-01T23-45
Command: python3 SCRATCH/issue-1370-cmp.py 53216604426 53187705660; python3 SCRATCH/issue-1370-jobs.py 53216604426 53187705660
EXIT_CODE: 0
Output Summary: the accepted run is green. Each count or coverage difference comes from the PoshQC and workflow files of this item.

- Accepted: https://github.com/drmoisan/drm-harness/actions/runs/53216604426 (74acabe22)
- Compared with: https://github.com/drmoisan/drm-harness/actions/runs/53187705660 (merge base 245f8a0f1)

Orchestrator decision: 4 Windows workers with the default batch size; 3 Linux workers with `-FilesPerBatch 500`; runner limit 12 minutes; job limit 15 minutes.

| Figure | Accepted | Merge base |
|---|---|---|
| Windows tests: discovered / executed / skipped / failed | 37918 / 37899 / 19 / 0 | 37872 / 37853 / 19 / 0 |
| Windows test files | 1008 | 1005 |
| Linux tests (files) / skipped / failed | 19667 (452) / 8 / 0 | 19667 (452) / 8 / 0 |
| Lines covered / missed | 54918 / 1521 (97.31%) | 54898 / 1521 (97.30%) |
| Production files in coverage | 538 | 538 |
| Jobs shard 1 to 6, minutes | 7.5, 4.3, 7.1, 7.5, 4.7, 8.4 | 13.6, 17.6, 11.9, 10.8, 17.2, 18.4 |
| Static / Linux / merge job, minutes | 8.5 / 8.3 / 2.2 | 4.7 / 9.7 / 2.0 |
| PoshQC group, first start to last end, minutes | 11.3 | 24.4 |
| Coverage preparation per shard, seconds | 23 to 33 | not applicable |
| Slowest file (EpicStateIsolation.Discovery), Windows / Linux seconds | 371 / 314 | 333 / 124 |

Added tests, 46: ParallelCoverage 2, ParallelOuterShard 19, ParallelSchedule 5, ParallelScoped 4, ParallelTestRegistry 4, CiJobTimeLimit 6, PoshQcWorkflow 6. No other file has a different count.

Per-file line coverage differs in three files only, all changed by this item (covered / missed): PoshQC.Parallel.psm1 234/5 against 217/5, PoshQC.ParallelCoverage.psm1 112/1 against 108/1, PoshQC.ParallelSchedule.psm1 65/0 against 66/0.

Limits: the slowest recorded time of the slowest file (655 s) plus preparation (33 s) is 688 s, below the 12-minute limit (720 s), with a small margin.

## History of the causes

| Run | Result |
|---|---|
| 53207536075 | Shard 3: child processes raced in the creation of the Pester registry key. Shard 5: a process-reduction ledger record did not match the changed brief. Linux: stopped at the 12-minute limit. |
| 53209172958, 53210091987 | The registry fix checked the key with `Test-Path`, which some tests mock; it was replaced by one create-or-open call. `DOTNET_TieredPGO=0` gave no gain and was removed. |
| 53211816674 | All six shards passed. The Linux job reached its limit again. |
| 53213475870 | Diagnostic run of the Linux suites without the runner: 1 process 11.5 min, 2 processes 6.6, 4 processes 8.8. Its jobs ended with exit code 1, so it shows times only. |
| Local measurement | Same 617 tests: about 20 s of processor time with a short command, about 32 s with the file list in the command text. The children now read the list from a file. |
| 53216604426 | Accepted. Linux runner time: 3 workers 466 s and 4 workers 462 s on the same processor type; 4 workers with batches of 50, 508 s; 2 workers 368 s on a different processor type. |

Runners have different processor types, so times from different jobs and runs are not directly comparable. The shard times above use the old weights; the newest `evidence/other/shard-weights.*.md` has the new ones.
