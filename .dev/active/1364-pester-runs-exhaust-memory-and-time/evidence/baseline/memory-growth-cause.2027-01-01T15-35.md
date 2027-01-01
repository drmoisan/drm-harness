# Cause of the memory growth of a worker (issue #1364)

Timestamp: 2027-01-01T15-35
Command: launcher suite `pester -TestPath <160 files>` with coverage switched off in the settings for the measurement (the setting was restored afterwards), and a memory probe loaded into each worker
EXIT_CODE: 1 (the merge requires coverage output; all 5,815 tests passed)
Output Summary: memory grows at the same rate with and without coverage. Compiled test code is what stays in memory. Only a new process releases it.

## With and without coverage

| Run | Files per worker | Worker at start | Growth per file (RSS) |
|---|---|---|---|
| Full run with coverage | about 247 | 1,150 to 1,350 MB | about 8 MB |
| 160 files without coverage | about 40 | about 250 MB | 9 to 11 MB |

- Without coverage, the 160-file run took 44.6 s after its queue wait. Worker peaks were 637 to 822 MB and the process tree peaked at 2,993 MB.
- Live managed memory after a forced collection was 247 to 357 MB per worker at second 30, about 7 MB for each finished test file. This is memory in use, not memory waiting for collection.

## What stays in memory

A walk of one worker's heap near the end found 3.69 million objects in 224 MB. They are the parsed and compiled form of scripts:

- 3,588 compiled script blocks, with 404,081 source positions, their syntax trees, and 258,650 strings;
- the expression trees, call sites, and interpreter instructions built from them;
- 10,402 function objects and 17,829 hashtables.

PowerShell and Pester keep these objects for the life of the process: Pester keeps every executed block until the run ends, and PowerShell keeps compiled script blocks. Coverage adds a fixed amount per worker (about 1 GB), not growth.

Conclusion: turning coverage off removes the fixed cost. Only ending the process bounds the growth, so the files must be divided into more batches than workers.

## Prepared coverage points

- The parent needs about 16 s once to list the commands and translate them to tracer points.
- A worker that loads these points from a file needs 0.4 s and stays at 200 to 240 MB. Today each worker needs about 16 s before and 65 s after its tests, and about 1 GB.

## Larger collection budget (not adopted)

With `DOTNET_GCgen0size` at 64 MB the same 160 files took 42.5 s after the queue wait instead of 44.6 s, with a tree peak of 3,240 MB instead of 2,993 MB. The machine load was also lower in that run, so the difference does not justify the setting.
