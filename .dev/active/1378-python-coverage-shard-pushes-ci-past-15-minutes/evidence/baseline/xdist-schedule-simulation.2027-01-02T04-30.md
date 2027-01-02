Timestamp: 2027-01-02T04-32
Command: python3 SCRATCH/issue-1378-sim.py
EXIT_CODE: 0
Output Summary: a simulation of the two scheduling modes of pytest-xdist 3.8.0 with the measured test times and 4 workers reproduces the measured tail of `load` and predicts a much shorter one for `worksteal`.

Seconds at which each worker ends, without start and collection:

| Run | Shard | Sum / 4 | `load` | `worksteal` | Measured from the first test |
|---|---|---|---|---|---|
| 53244560893 (slow) | 1 | 162 | 114, 114, 137, 285 | 156, 157, 163, 173 | 300 |
| 53244560893 (slow) | 2 | 350 | 296, 296, 310, 499 | 336, 343, 347, 375 | 550 |
| 53242683843 (normal) | 1 | 131 | 88, 91, 109, 234 | 126, 127, 128, 141 | not measured |
| 53242683843 (normal) | 2 | 245 | 204, 207, 210, 359 | 241, 241, 242, 255 | not measured |

The order of the tests inside a file is taken from the JUnit report, so it is approximate. The steps before the tests take about 60 seconds in each shard job; start and collection take 53 to 80 seconds more on the slow runner.
