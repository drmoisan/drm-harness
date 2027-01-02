# ci-run-exceeds-fifteen-minutes (Issue #1370)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1370-ci-run-exceeds-fifteen-minutes/ (Issue #1370)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1370
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1370
- Last Updated: 2027-01-01
- Work Mode: full-bug

## Summary

A full CI run takes longer than 15 minutes on every measured run, and one run took 73 minutes. The PowerShell shard jobs are the cause: each runs its test files one after another in one process. The owner set the limit on 2027-01-01: no more than 15 minutes.

## Environment

- OS/version: GitHub-hosted `windows-latest` and `ubuntu-latest` runners (public repository)
- Python version: not applicable
- Command/flags used: `.github/workflows/_poshqc.yml`, `Invoke-PoshQCTest -ShardIndex <n> -ShardCount 6`
- Data source or fixture: CI runs 53187705660, 53186836659, 53183236543, 53182870088, 53180129551

## Steps to Reproduce

1. Start a full CI run on `main` or on a pull request that is not records-only.
2. Read the duration of the `poshqc / PowerShell QC shard` jobs.

## Expected Behavior

A full CI run ends within 15 minutes. A hung or unusually slow job cannot run for an hour.

## Actual Behavior

- The slowest shard job took 18.5, 73.1, 21.0, 21.3, and 21.9 minutes in the five runs.
- The merge job waits for the slowest shard, and jobs also queue for up to 9 minutes when several runs overlap. A run has 38 jobs.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet (job durations in minutes, run 53187705660):

```text
shard   tests  report  total
1       10.7   2.1     13.5
2       14.2   2.5     17.5
3        8.6   2.4     11.8
4        8.2   1.9     10.8
5       13.8   2.4     17.2
6       15.2   2.3     18.4
Linux hook suites               9.7
```

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Every pull request waits for it, at least twice: once on the branch and once on `main`.

## Suspected Cause / Notes

- Measured: about 65 to 68 minutes of Pester file time per run over 1,005 files, in six jobs with one test process each.
- Measured: the coverage report takes 1.7 to 2.5 minutes in each shard.
- Measured: the shards are uneven (8.2 to 15.2 minutes of tests in one run). The stored weights do not match the CI times.
- Measured: one file takes 333 to 395 seconds (`enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`), the ten slowest take about 24 minutes together. Issue #1307 reduces these files.
- Measured: in run 53186836659 the same tests in shard 5 took 3,292 seconds, against 796 seconds in the next run. No single test hung, so the runner was about four times slower. The cause on the runner is not known.
- `_poshqc.yml` sets no `timeout-minutes`.
- Calculated, not measured: with two or more test processes per job, an even split is limited by the slowest file, at about 6 to 7 minutes before #1307.
- Issue #1364 added a concurrent local runner (`Invoke-PoshQCParallelTest`) with one shared coverage preparation. CI does not use it, and it has not been run on Windows.

## Proposed Fix / Validation Ideas

- [ ] Run several test processes inside each shard job, reusing the #1364 runner, with shared coverage preparation
- [ ] Treat the Linux hook-suite job the same way
- [ ] Balance the shards with weights from CI timings
- [ ] Set `timeout-minutes` so that no job can exceed the limit unnoticed
- [ ] Keep the number of tests, the coverage result, and the completeness check unchanged
- [ ] Show two consecutive full CI runs within 15 minutes

## Next Step

- [x] Promote to GitHub issue (bug)
