Timestamp: 2026-12-31T20-07
Command: Invoke-PhaseGate.ps1 run 2 ce40f18b300c10582f0d2d27886c91a72b914577 (result file artifacts/phase-gates/phase-gate.P2.2026-12-31T19-54-01-329.json)
EXIT_CODE: 0
Output Summary:
This is one gate on one machine. All times are clock readings on 2026-12-31 (UTC).

| Measure | Value |
|---|---|
| Gate start and end | 19:54:01 to 20:03:54 |
| Total gate seconds | 593 |
| pester run / queue seconds | 575 / 1 |
| pytest run / queue seconds | 7 / 1 |
| jest-extension run / queue seconds | 5 / 0 |
| Checkout preparation seconds (remainder) | about 4; the first use of the checkout in P2-T3 took about 15 |
| Repeated gate runs | 0; the first run passed |
| P3-T1 start and end | 19:53:36 to 20:06:00 |
| Seconds of overlap with P3 tasks | 593 (P3-T1 only) |
| Seconds P3 task checks waited for the machine lock | 0, because they used a different lock (see below) |
| Load average, 8 cores | 10.5 at the gate start; 18.8 (5-minute average) at the gate end |

Use of the overlap:

- 80 seconds: P3-T1 edits, generation, and lint.
- 145 seconds: P3-T1's Pester check waited for machine memory before it could start.
- 368 seconds: P3-T1's own Pester check ran beside the gate's Pester run.

Comparison with the inline equivalent (static stages plus run seconds): the static stages took 217 seconds in both forms. Inline: 217 + 587 = 804 seconds. Concurrent: 217 + 593 = 810 seconds. The gate itself was 6 seconds slower than its inline equivalent; the time it can save is the overlap.

Limits of this measurement:

- The gate used the machine-wide lock and the P3 task checks used a worktree-local lock, so they did not wait for each other. Under the normal single lock, P3-T1's Pester check, ready at 19:55:20, would have waited for the gate's Pester run to end, about 500 seconds. The useful overlap would then have been about 80 seconds of editing, not 593 seconds. The measured lock wait of 0 does not show this cost.
- The two Pester runs competed for the processors, and suites of other worktrees also ran, so the run seconds are higher than on an idle machine. The gate's Pester union (575 seconds) was not also run inline, so the slowdown caused by the overlap is not known.
- While a task check of P3 ran, no P3 file could be edited, because the check reads the working tree. The gate checkout does not have this limit.
Duration seconds: 593
