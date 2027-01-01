# pester-runs-exhaust-memory-and-time (Spec)

- **Issue:** #1364
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 0.2

## Context
Every local Pester run measures coverage of the whole PowerShell code base in every worker, and each worker lives until the run ends. Small runs therefore pay a large fixed cost, and large runs exhaust memory. One selection of 871 files was stopped after 32 minutes. The owner requires much more efficient runs.

Environment: Debian 13, 8 logical processors, 24 GB memory, 12 GB swap, PowerShell 7, Pester 6.2.0.

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Repro & Evidence
Reproduction steps are in `issue.md`. Measurements are in `evidence/baseline/measurements-before.*.md` and `evidence/baseline/memory-growth-cause.*.md`.

| Run before the change | Wall time | Peak memory |
|---|---|---|
| One file, 0.77 s of tests | 97.3 s | 1.66 GB (process tree) |
| Full run, 4 workers, under load | 625 s | 11.35 GB (sum of worker RSS) |

## Scope & Non-Goals
- In scope: the local concurrent runner `Invoke-PoshQCParallelTest`, the coverage switch of `Invoke-PoshQCTest`, and the contract texts that ask for a scoped coverage run.
- Out of scope / non-goals: individual slow files and lane tags (#1307), CI coverage speed, MCP runs, permissions.
- Explicitly excluded: `.claude/settings.json`, `settings/pester.runsettings.psd1`, the review hooks, the launcher admission, and the run-scope record.

## Root Cause Analysis
- Coverage is always on. It adds about 1 GB to each worker, about 16 s before its tests, and 61 to 72 s after them. Pester's `Get-JaCoCoReportXml` takes 56 s of that.
- Compiled test code stays in memory for the life of a process, about 8 to 11 MB per test file, with or without coverage. Only ending the process releases it, and the runner starts one process per worker.
- Nothing limits the duration or memory of an admitted run.

## Proposed Fix

### Design summary (what changes where):

**D1. Coverage on request.** `Invoke-PoshQCParallelTest` gets `[switch] $Coverage`. A full run (no `-TestPath`) always collects coverage, and the switch changes nothing there. A scoped run collects coverage only with the switch. `Invoke-PoshQCTest` gets `-DisableCoverage`; its default stays coverage on.

**D2. No old coverage after a scoped run.** Every scoped run deletes `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/powershell-coverage.koverage.xml` after its selection resolves and before coverage preparation or the first worker. In an item worktree, the unchanged review hook then blocks because the report is absent. A scoped run that resolves no file deletes nothing.

**D3. Contract steps ask for coverage.** The remediation gate, the T6 selection run, and the reviewer's re-run use `-Coverage`, placed after the last test path.

**D4. Batches.** The runner divides the files into more batches than workers and runs each batch in a new process.
- Batch count: files divided by 50, rounded up to a multiple of the worker count, never below the worker count and never above the file count. The worker count rule is unchanged, and no more workers run than there are files.
- A batch is the existing shard slice (`-ShardIndex i -ShardCount batches`). Batches start in index order, each by the next free worker.

**D5. Coverage is prepared once.** For a run with coverage:
1. The runner calls `Invoke-PoshQCTest` with its `InvokePester` and `WriteShardFileList` seams. This yields the coverage population, the vendored-exemption report, and the test-file list, and runs no test.
2. The runner calls Pester's `Get-CoverageInfoFromUserInput`, `Get-CoverageBreakpoints`, and `Get-TracerPoint` once and writes the points to one file under `artifacts/pester/parallel/`.
3. Each worker turns Pester's coverage plugin off, loads the points, calls `Start-TraceScript -Points` immediately before `Invoke-Pester`, stops the tracer in `finally`, and writes its hits to its shard directory.
4. The runner unites the hits and writes one report and its Koverage copy.

**D6. Limits.** A run stops after 20 minutes of execution, or after 10 minutes in which no worker log grew and no batch finished. The queue wait is not counted. The longest file took 200 s in the measured full run, and Pester logs a line per finished file, so 10 minutes leaves a margin.

**D7. Memory.** The runner starts a further batch only when at least 2 GB is available. It repeats the check for every batch. A new process has not yet used its memory, so each running batch that started less than 30 seconds ago is subtracted from the available memory as 1 GB. With no batch running it starts one anyway and logs a warning, so a run cannot wait forever.

**D8. Selection size.** A scoped run of more than 200 files logs one line before any worker starts. The line gives the file count and the instruction to name only the test files that the change affects.

**Rejected options**
- Memory in launcher admission: decided before the memory is used, and needs edits in many mirrored files. With D1, D4, and D5 the CPU budget is expected to keep admitted runs within memory (estimate for a full run: 4 to 5 GB, to be confirmed by the after-measurement).
- A new run-record field for coverage: changes a fixed record and both hook families; deleting the files is sufficient.
- A larger garbage-collection budget: no clear gain in the measurement.
- Replacing `Get-JaCoCoReportXml` in CI: not needed for local runs. Possible follow-up, because it costs 56 s per process there.
- A fixed batch count: does not fit both small and large selections.

### Boundaries and invariants to preserve:
- CI, MCP, and the VS Code tasks call `Invoke-PoshQCTest` and keep today's behavior.
- `Test-PoshQCShardCompleteness` proves that every file ran exactly once. No merged file is written when it, a worker, or the merge fails.
- `WorkerCount` in the result and the summary line keeps its meaning: the number of concurrent workers.
- Modules load in Windows PowerShell 5.1: no PowerShell 7 syntax.

### Dependencies or blocked work:
- None. Files that #1307 also edits: `PoshQC.Testing.psm1`, `PoshQC.psm1`, `PoshQC.psd1` (here only if a function becomes public), the PoshQC `README.md`, their bundle copies, and `test_poshqc_bundled_parity.py`. The second item to merge keeps both additions, re-copies the bundles, and rechecks the size of `PoshQC.Testing.psm1`.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
- New: `PoshQC.ParallelCoverage.psm1` (D5) and `PoshQC.ParallelSchedule.psm1` (D4, D6, D7). Names are suggestions.
- `PoshQC.Parallel.psm1`: runner wiring, D1, D2, D8. `PoshQC.Testing.psm1`: only the small parameter additions.
- `PoshQC.psm1` (sub-module list), PoshQC `README.md`, bundle copies, `POSHQC_PARITY_PATHS`, and the extension changelog.
- Skills: `test-execution-policy` (`### Scoped Pester runs`), `powershell-qa-gate`, and `feature-review-workflow`, with their copies. Existing wording stays and `-Coverage` is added beside it.
- The process-reduction patch that records an edited text is updated in the same commit (see the research, `Process-reduction ledger`).
- Text size rule: prefer code to instruction text, and report the net change of instruction text in the pull request.

#### Functions/classes/CLI commands impacted:
- `Invoke-PoshQCParallelTest`, `Invoke-PoshQCTest`, `Get-PoshQCParallelShardArgument`, `Invoke-PoshQCParallelMerge`, and the launcher command `pester -TestPath <files> -Coverage`.

#### Data flow and validation changes:
- Preparation in D5 passes `-DisableKoverageCopy`, so it does not convert an older report.
- With the current settings `Invoke-Pester` ends the process when a test fails. Code that must run after it, including stopping the tracer, is therefore in `finally`. The batch's exit code still reports the failure.
- A covered line is a line with at least one hit command in any batch. This is the rule of today's merge.

#### Error handling and logging updates:
- At a limit the runner starts no further batch and ends each running worker with its child processes. It logs one line with the limit, the elapsed time, and the unfinished batches, writes no merged report, and returns exit code 1, never 75 or 2. The launcher then releases the queue.
- A missing internal Pester function fails the run with a message that names the function. The functions are used only for the supported range, 6.2.0 to 6.99.99.
- An unreadable memory value means no memory check.

#### Rollback/feature-flag considerations (if applicable):
- Reverting the pull request restores today's behavior. No stored data changes.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

| Run | Merged JUnit | Merged coverage files |
|---|---|---|
| Full | written on success | written on success; older files stay on failure, as today |
| Scoped | written on success | deleted; not written |
| Scoped with `-Coverage` | written on success | deleted; written on success |

- The coverage report has the format that `Merge-PoshQCCoverageReport` produces: packages, source files, lines, and LINE and INSTRUCTION counters.
- The points file and the hits files are internal to one run.

#### Required configuration keys and defaults:
- No configuration file changes. Parameters of the runner: duration limit 20 minutes, progress limit 10 minutes. Constants: 50 files per batch, 2 GB reserve, 200 files for the message.
- Memory source: `MemAvailable` in `/proc/meminfo` on Linux, the .NET garbage collector's memory information elsewhere.

#### Backward-compatibility expectations:
- LINE results are the union over all batches, as today.
- Discovery code of the first test file in each process is now traced, because Pester starts its own tracer after that discovery. This can only add hits.
- INSTRUCTION covered can be higher than today: today's merge takes the largest count per line over the shards, and the new report takes the union.

#### Performance constraints (latency/throughput/memory):
- See AC-23 to AC-26.

## Assumptions, Constraints, Dependencies
- Assumptions: a worker needs about 0.4 s to load the points and stays at 200 to 240 MB before its tests, as measured.
- Constraints: no new dependency; file-size limits apply to the new modules.
- External dependencies: internal functions of Pester, limited to the supported range.

## Data / API / Config Impact
- User-facing or API changes: `-Coverage` and the two limit parameters on the runner; `-DisableCoverage` on `Invoke-PoshQCTest`.
- Data or migration considerations: a scoped run removes the coverage files of an earlier full run, so final-QC figures are recorded before any later scoped run.
- Logging/telemetry updates: one line each for a limit stop, a low-memory start, and a large selection.
- Compatibility notes: the run-scope record, shard manifests, and launcher exit codes keep their format and meaning.

## Test Strategy
- Regression tests to add or update: runner, scoped-run, coverage, and schedule tests under `tests/scripts/powershell/PoshQC/`. Existing tests that pin the replaced worker coverage files, the blocking wait, or the number of processes are updated with assertions of equal strength.
- Unit tests: inject processes, polling, time, memory text, and file access. Use no temporary files and no real waiting. The limits use their own time source, because an existing test fixes the number of `Clock` reads.
- Edge cases and negative scenarios: fewer files than workers, batch-count boundaries, a selection of exactly 200 files, failed worker, missing hits file, missing Pester function, each limit at its boundary, unreadable memory, and low memory with and without a running batch.
- Coverage impact: line coverage of each new or changed module at least 85%, with no regression on changed lines.
- Toolchain commands to run: format, lint, and test for PowerShell; the bundle parity test and wording tests; `Invoke-HarnessGeneration.ps1 -Check`.
- Manual validation: before and after measurements, and one full run on the base and on the head for the comparisons in AC-10 and AC-11.

## Acceptance Criteria

Coverage on request
- [x] AC-01: A scoped run without `-Coverage` starts no coverage work in the runner or any worker, succeeds when its tests pass, and writes the merged JUnit report.
- [x] AC-02: After a scoped run without `-Coverage`, no merged coverage file exists, including when one existed before. For a changed PowerShell file in an item worktree, the unchanged review hook blocks with its "absent" reason.
- [x] AC-03: A scoped run with `-Coverage` writes the merged coverage report and its Koverage copy, and they contain the hits of its selection. If the run fails, neither file exists.
- [x] AC-04: A full run without the switch collects coverage, and adding the switch changes nothing.
- [x] AC-05: `Invoke-PoshQCTest` collects coverage by default and collects none with `-DisableCoverage`. `settings/pester.runsettings.psd1` is unchanged.

Coverage preparation and results
- [x] AC-06: In a run with coverage, the points are prepared once in the runner, and no worker parses the coverage population or writes a coverage report.
- [x] AC-07: The tracer is stopped when `Invoke-Pester` throws or exits.
- [x] AC-08: If a required internal Pester function is missing, the run returns a non-zero exit code, starts no worker, and names the function.
- [x] AC-09: The report shape is unchanged for its readers: the review hooks, `Get-PoshQCCoverageLineSummary`, and `Invoke-TestCadence.ps1` read the new report without a change to them.
- [x] AC-10: For unchanged files, a full run measures the same set of lines as the base run. No line covered in the base run is lost, except lines whose coverage is shown to vary between runs of the same code. Each exception is listed with that evidence.
- [x] AC-11: The merged test count of a full run equals the base count plus the tests added by this item. No existing test is removed, skipped, or weakened; each changed assertion is listed in the pull request with its reason.

Batches
- [x] AC-12: The batch count follows D4, including the worker-count minimum, the file-count maximum, and rounding to a multiple of the worker count.
- [x] AC-13: Batches start in index order, each in its own process, as soon as a worker is free, and never more at once than the worker count. `WorkerCount` in the result reports concurrent workers.
- [x] AC-14: A missing or repeated test file fails the completeness check, and no merged file is written.

Limits, memory, and selection size
- [x] AC-15: When the duration limit is reached, the runner behaves as stated under "Error handling and logging updates" and returns exit code 1.
- [x] AC-16: When the progress limit is reached, the runner behaves in the same way. Growth of any worker log or a finished batch restarts that limit.
- [x] AC-17: After a limit stop, no worker or child process of a worker remains, and the next queued run can start.
- [x] AC-18: With less than 2 GB available, no further batch starts while another batch runs. With no batch running, one starts and a warning is logged.
- [x] AC-19: An unreadable memory value neither delays nor fails the run.
- [x] AC-20: A scoped run of more than 200 files logs the message of D8 before the first worker starts. A run of 200 files does not.

Contract texts
- [x] AC-21: The texts for the remediation gate, the T6 selection run, and the reviewer's re-run each lead to `-Coverage` for a scoped Pester run, and no other scoped step asks for it. The wording and process-reduction ledger tests pass.
- [x] AC-22: PoshQC bundle copies, skill copies, and generated files are in sync. The new modules are in the parity list. The pull request reports the net change of instruction text.

Measured targets on 8 processors and 24 GB (a missed target is reported with its measurement and is not changed)
- [x] AC-23: A one-file scoped run without coverage ends within 15 s more than its tests (before: 96.5 s more).
- [x] AC-24: Peak memory of a full run is within 8 GB, as the sum of worker RSS plus the runner (before: 11.35 GB for the workers).
- [x] AC-25: A full run is no slower than 604 s, and faster if possible (before: 625 s under load). Machine load is recorded with the result.
- [x] AC-26: Wall time and peak memory of the same typical five-file selection are reported before and after the change.

Delivery
- [ ] AC-27: CI is green on the pull request head.
- [x] AC-28: The branch does not change `.claude/settings.json`.

## Risks & Mitigations
- A Pester update changes an internal function. Mitigation: the supported range and AC-08.
- An old coverage file is missing when a reader in the session root expects it. There the review hook makes no absence check and uses only the audit verdict, as today. Mitigation: reviews of an item run against its item worktree.
- A limit ends a slow but healthy run on a loaded machine. Mitigation: both limits are parameters, and the message names the unfinished batches.
- Many small processes add start cost. Mitigation: 50 files per batch, and the full-run measurement.

## Rollout & Follow-up
- Release/rollout steps: merge through the normal pull request. Destination repositories receive the change with the next push-down.
- Post-fix monitoring or clean-up tasks: consider a faster report writer for CI as a separate item.
- Links: issue #1364; related #1307 and #1339; `research/2027-01-01-runner-contracts-research.md`.
