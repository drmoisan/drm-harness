# pester-runs-exhaust-memory-and-time (Issue #1364)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1364-pester-runs-exhaust-memory-and-time/ (Issue #1364)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1364
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1364
- Last Updated: 2027-01-01
- Work Mode: full-bug

## Summary

Every local Pester run, including a run of one test file, instruments the whole PowerShell code base for coverage in every worker process, and a worker is never restarted, so its memory grows for the whole run. A selection of 871 test files used about 18 GB, filled the swap space, and was stopped after 32 minutes with 506 files finished. The owner requires that no local test run takes 32 minutes and that the runs become much more efficient.

## Environment

- OS/version: Debian 13, 8 logical processors, 24 GB memory, 12 GB swap
- Python version: not applicable (Pester suite, PowerShell 7)
- Command/flags used: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <files or folders>`
- Data source or fixture: the repository's own Pester suite (36,947 tests)

## Steps to Reproduce

1. Run the launcher `pester` suite with `-TestPath` and one to five test files, and read the worker logs under `artifacts/pester/parallel/shard-<i>/shard.log`.
2. Sample the resident memory of the `ShardIndex` processes during the run.
3. Repeat with `-TestPath` and the folders `tests/scripts/claude-hooks`, `codex-hooks`, `claude-runtime`, `dev-tools`, `harness-generation`, and `claude-lib`, next to other work on the machine.

## Expected Behavior

- A scoped run takes roughly as long as its tests, and its memory use is in proportion to its selection.
- A worker's memory stays bounded however many files the run selects.
- A run that no longer progresses, or that would exhaust memory, is refused or stopped with a clear message instead of blocking the machine test queue.

## Actual Behavior

- Scoped runs: the log reports `Code coverage population: source=config; files=546` and about 102,600 analyzed commands in every worker. Each worker reached 1.0 to 1.3 GB, and about 40 seconds passed, before its tests ran. One observed scoped run took about 105 seconds, while the test time reported by workers in such runs was 6 to 18 seconds.
- Large selection: four workers held 2.3 to 4.7 GB each after 11 minutes and up to 5.6 GB each after 14 minutes. Swap was full and the files ran several times slower than in normal runs. The full suite had finished in 604 seconds with 4 workers 20 minutes earlier.
- Queue: the launcher admits runs by processor load only. Three other worktrees waited behind this run for about 32 minutes. Nothing limited its memory or its duration.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `Covered 0% / 0%. 102,633 analyzed Commands in 546 Files.` for a worker that ran one test file in 14.5 seconds

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Each orchestrated item makes dozens of scoped runs, and every one pays the coverage setup in up to four processes.

## Suspected Cause / Notes

- `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` enables coverage for every run, and `Get-PoshQCParallelShardArgument` in `PoshQC.Parallel.psm1` has no way to turn it off. The test cadence contract needs coverage only for full runs, remediation gates, and the T6 selection run in coverage mode.
- `Invoke-PoshQCParallelTest` starts exactly one process per worker, so a process keeps everything Pester, the mocks, and the loaded scripts hold until the whole run ends. What holds the memory within a worker is not yet established; measure it before choosing the fix.
- The stopped run was also broader than its purpose: a sync check selected whole folders.
- Related: #1307 (slow test files and lane tags) shortens individual slow files. #1339 added processor-based admission.

## Proposed Fix / Validation Ideas

- [ ] A scoped run collects no coverage unless it asks for it; every contract step that needs coverage asks for it explicitly, and a full run still collects coverage with unchanged results.
- [ ] Bound worker memory, for example by dividing the files into more batches than workers and giving each batch a new process, with measurements that weigh the added start cost.
- [ ] Admission considers available memory as well as processor load, and a run has a duration limit and a progress check that end it with a clear message and release the queue.
- [ ] A sync check that selects far more files than the changes need is reported before it starts.
- [ ] Before and after measurements of wall time and peak memory for one file, for a typical task selection, and for the full suite. Targets: a one-file run within 15 seconds more than its tests; peak memory of a full run within 8 GB; a full run no slower than 604 seconds on this machine and faster if possible.
- [ ] No test is removed, skipped, or weakened, and the merged test count and the coverage result of a full run stay the same.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
