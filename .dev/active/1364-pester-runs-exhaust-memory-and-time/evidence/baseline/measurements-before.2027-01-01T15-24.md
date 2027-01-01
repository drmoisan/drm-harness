# Measurements before the change (issue #1364)

Timestamp: 2027-01-01T15-24
Command: launcher suite `pester` (one file); read-only sampling of a full run of another worktree; a script that calls the coverage functions of Pester 6.2.0 and starts no test
EXIT_CODE: 0
Output Summary: a one-file run takes 97.3 s for 0.77 s of tests, a full run takes 625 s and 11.35 GB, and 56 s of the fixed cost of each worker is one Pester function.

## One test file (`tests/scripts/ci/CiChangeScope.Tests.ps1`, 80 tests)

- Wall time 97.3 s, of which tests 0.77 s. Peak of the worker 1,355 MB, of the process tree 1,656 MB. Load 8.3 to 6.7.
- A probe in the worker showed the managed heap at 1,028 MB at the end, and the number of compiled methods rising from 16,000 to 176,000 between second 30 and second 90.

## Coverage phases, timed alone (529 files, 99,394 commands, no tests, load 5 to 7)

| Phase | Seconds | RSS after |
|---|---|---|
| Parse the files and list the commands | 13.6 | 537 MB |
| Translate to tracer points | 2.0 | 554 MB |
| Coverage report object | 4.5 | 859 MB |
| `Get-JaCoCoReportXml` | 56.3 | 1,151 MB |
| Console report | 4.5 | 1,449 MB |

`Get-JaCoCoReportXml` reads dictionaries through dynamic member names (`$package.Classes.$file.Lines.$line`). PowerShell compiles a call-site rule for each distinct name: 162,000 methods in this phase. A copy of the function that differs only in using index access produced character-identical text for 60 files (timestamps excluded) in 1.1 s instead of 6.8 s, and took 6.6 s for all 529 files.

## Full run (worktree of #1337, 4 workers, 36,979 tests, exit 0, other work active)

- 625 s wall time. Sum of worker RSS 4.3 GB at the start, 11.35 GB at the peak (file `full-run-memory-rss-sum`).
- Per worker (file `full-run-memory-per-worker`): 1.15 to 1.35 GB after startup, 3.1 to 3.5 GB at the end. The growth is spread over the files; no 3-second interval holds more than 150 MB during the tests.
- Every worker needed 61 to 72 s after its last test for the coverage report.
- The workers ended after 398, 435, 442, and 533 s, so three workers were idle for up to 135 s while the last one finished.
