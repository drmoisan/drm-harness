# CI measurement of the two full runs (issue #1378)

Timestamp: 2027-01-02T05-32
Command: gh api (jobs, job logs, artifact names) and gh run download for the runs 53251911295 and 53253179078; the same calculation reproduced the baseline figures of run 53244560893
EXIT_CODE: 0
Output Summary: both full runs passed and met every target. No second measure is needed.

Run 1 is 53251911295 on head 42fa50be5, merged with `main` at 8ae47115e. Run 2 is 53253179078 on head b8c9fd7b5, merged with `main` at f9e9681cc (after #1379). The total counts from the first job start to the last job end.

| Figure | Baseline 53244560893 | Run 1 | Run 2 |
|---|---|---|---|
| Total (minutes) | 15.4 | 10.8 | 13.4 |
| Reserve to 15 minutes | -0.4 | 4.2 | 1.6 |
| Longest job (minutes) | coverage shard 2, 11.5 | Shell Coverage, 9.7 | coverage shard 1, 8.7 (also PowerShell QC static, 8.7) |
| Longest wait of one job for a runner (minutes) | not measured here | 0.9 | 3.5 |
| Runner wait of the longest Python shard (minutes) | not measured here | 0.0 | 2.1 |

Run 2 had 2.1 minutes of runner wait on its longest path. Without this wait it takes about 11.3 minutes.

| Python shard | Job (min) | Tests | Sum of test times (s) | First result to end (s) | Worker use | 95% done to end (s) |
|---|---|---|---|---|---|---|
| Baseline, shard 1 | - | 8,684 | 650 | 302 | 0.54 | 71 |
| Baseline, shard 2 | 11.5 | 9,029 | 1,401 | 552 | 0.63 | 255 |
| Run 1, shard 1 | 7.5 | 9,047 | 1,229 | 336 | 0.91 | 66 |
| Run 1, shard 2 | 7.9 | 8,667 | 1,201 | 336 | 0.89 | 131 |
| Run 2, shard 1 | 8.7 | 9,088 | 1,476 | 396 | 0.93 | 79 |
| Run 2, shard 2 | 4.1 | 8,626 | 524 | 157 | 0.83 | 48 |

Runner speed: shard 1 of run 2 had more test time (1,476 s) than shard 2 of the slow baseline run (1,401 s). Its pytest step took 457 s; the baseline took 630 s. This supports the saving, but two runs do not cover every runner speed. A wait for free runners is outside the control of this change.

Criteria:

- AC6, names: the job names and artifact names of run 1 equal those of the earlier pull request run 53242683843 (39 jobs, 13 artifacts). Run 2 also ran the two PowerShell harness self-tests and stored their two coverage artifacts, because `main` had received a change to `harness-powershell.yml` with #1379. This change causes no difference.
- AC7, test ids: both runs have 17,714 distinct ids and no repeated id. The only difference from the baseline is the added test `test_shard_pytest_step_distributes_with_worksteal`.
- AC8, combined Python coverage: 98.02% line (35,901 of 36,625) and 95.56% branch (13,313 of 13,932) in both runs, equal to the baseline. The thresholds are still 85 and 75.
- AC9: both totals are below 15 minutes.
- AC10: the longest Python shard job took 8.7 minutes; the limit is 10.5.
- AC11: the lowest worker use is 0.83; the target is 0.75.
- AC12: no target was missed, so no second measure was decided.

Observation: the shards are divided by file size, so the test time can be uneven. In run 2 the two shards had 1,476 s and 524 s. Time weights would reduce the longer shard further if the reserve becomes too small later.
