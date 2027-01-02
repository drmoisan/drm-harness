Timestamp: 2027-01-02T04-29
Command: gh run download and gh api (jobs, logs) for runs 53244560893 and 53242683843, and the job times of 30 successful full runs
EXIT_CODE: 0
Output Summary: the tests of shard 2 are 95% done after about 5 minutes; the last 5% take 4 more minutes, because few workers still have tests.

Shard job, run 53244560893 (slow runner; total of the run 15.4 minutes):

| Shard | Tests | Sum of test time (s) | Pytest elapsed (s) | Workers | Start to first test (s) | 95% done to end (s) |
|---|---|---|---|---|---|---|
| 1 | 8,684 | 650 | 353 | 4 of 4 | 53 | 71 |
| 2 | 9,029 | 1,401 | 630 | 4 of 4 | 80 | 254 |

Run 53242683843 (normal runner; total 11.3 minutes): the sums are 522 and 980 s; elapsed 287 and 450 s. Runner factor: 1.4.

Slowest tests: 60, 50, 49, 39, 36 s. Slowest file: test_blast_radius_historical_runs.py, 253 s.

Sum of test time by shard with the times of run 53244560893:

| Split | Shards | Seconds |
|---|---|---|
| By file size (today) | 2 | 650, 1,401 |
| By file time (weights from run 53242683843) | 2 | 1,025, 1,025 |
| By file size | 3 | 823, 553, 674 |
| By file time | 3 | 683, 704, 663 |

Job times in 30 full runs, minutes (minimum, median, maximum):

| Job | Min | Median | Max |
|---|---|---|---|
| Python 3.13 coverage shard 1 | 4.2 | 7.8 | 10.9 |
| Python 3.13 coverage shard 2 | 4.3 | 6.4 | 11.5 |
| Shell Coverage (Bats + kcov) | 6.2 | 8.6 | 10.5 |
| Code Quality & Tests (3.12) | 4.5 | 6.7 | 8.0 |
| Code Quality & Tests (3.11) | 3.6 | 5.0 | 6.5 |
| Code Quality & Tests (3.13), the combine job | 1.2 | 1.6 | 1.9 |

After a Python shard come the combine job and the gate, about 2.5 minutes. After Shell Coverage comes only the gate, about 0.5 minutes.
