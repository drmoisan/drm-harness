Timestamp: 2027-01-01T06-19
Command: read the phase-gate result files and the gate evidence of Phases 1 to 4
EXIT_CODE: 0
Output Summary:
- 668 seconds saved in total by the three concurrent gates, measured as gate time during which the executor did other work. No gate saved nothing. The Phase 1 gate saved 23 of its 79 seconds.

| Gate | Form | Start to end (UTC) | Duration s | Suites ran s | Launcher queue s | Overlapped work s | Task check waited for the lock s | Inline equivalent s | Saved s |
|---|---|---|---|---|---|---|---|---|---|
| P1 | concurrent | 04:43:33 to 04:44:52 | 79 | 4 | 74 | 23 | 56 | 79 | 23 |
| P2 | concurrent | 04:55:34 to 05:00:23 | 289 | 124 | 165 | 289 | 0 | 289 | 289 |
| P3 | concurrent | 05:10:30 to 05:16:26 | 356 | 164 | 192 | 356 | about 227, while text was written | 356 | 356 |
| P4 | inline | 06:12:04 to 06:15:34 | 210 | 196 | 14 | 0 | 0 | 210 | 0 |
| Total | | | 934 | 488 | 445 | 668 | about 283 | 934 | 668 |

- The inline equivalent is the same run without overlap. It was not measured separately.
- 431 of the 724 seconds of the concurrent gates were launcher queue time caused by suites of other worktrees. Most of the saving is therefore waiting time that the executor did not spend idle; on an idle machine the three gates would have taken about 292 seconds.
- In Phase 1 the next task check needed the same lock, so 56 seconds of that gate gave no benefit.
- Suite and queue seconds are rounded per suite, so they can differ from the duration by one second.
- The Phase 3 gate passed while a hook defect existed, because the scan `enforcement-hooks-no-python-invocation.Tests.ps1` reads the whole hook tree and names no changed file, so the selection rule did not include it. Phase 4 found and corrected the defect.
