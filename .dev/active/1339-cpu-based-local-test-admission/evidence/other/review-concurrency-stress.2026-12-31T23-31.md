# Concurrency stress run of the admission code (feature review)

Timestamp: 2026-12-31T23-31
Command: python3 SCRATCH/drive.py (starts SCRATCH/worker.ps1 processes that dot-source the two lock helpers of the reviewed head)
EXIT_CODE: 0
Output Summary: 539 admitted runs from 8 concurrent real `pwsh` processes on Linux, with 25 SIGKILLs at random times: 0 budget violations, 0 output-key overlaps, 0 errors, and no starved run.

- State directory: a new directory under SCRATCH with the default file operations (real files). The machine lock directory was not used, and no test suite was started.
- Load: six workers with random costs of 10 to 45 and six shared output keys, one worker of cost 70, and one worker of cost 90 (above the budget of 80). Poll interval 20 to 80 ms.
- For this run only, the queue constants were shortened in the worker process: overdue after 3 seconds, reservation 1 second.

| Observation | Result |
|---|---|
| Admitted runs / kills | 539 / 25 |
| Starts that overlapped another run | 453 |
| Highest summed cost of overlapping runs | 80 (budget 80) |
| Budget violations / same-key overlaps | 0 / 0 |
| Longest wait, small runs | 3.35 s |
| Longest wait, cost 70 | 3.77 s |
| Longest wait, cost 90 | 3.54 s |
| Exceptions from an attempt or a release | 0 |
| Files left at the end | `admission.lock`, `test-suite.lock`, and tickets of killed or finished waiters; no run record |

A second check over the in-memory table of the tests admitted two runs, killed the first, and read the holder text as the hook does. The description was "an unidentified process (stale record for pid 999999)" although the second suite was running. This supports finding CR-2 of the code review.

Limits: Linux only; Windows sharing behavior was not exercised.
