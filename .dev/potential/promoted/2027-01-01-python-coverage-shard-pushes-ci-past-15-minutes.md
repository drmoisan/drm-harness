# python-coverage-shard-pushes-ci-past-15-minutes (Issue #1378)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/ (Issue #1378)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1378
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1378
- Last Updated: 2027-01-02
## Summary

A full CI run on `main` took 15.4 minutes. The repository owner's limit is 15 minutes. One Python 3.13 coverage shard took 11.5 minutes, and the jobs that combine the results wait for it. This is the remainder of #1370.

## Environment

- OS/version: GitHub Actions, hosted Linux runners
- Python version: 3.13
- Command/flags used: the `CI` workflow, job `Python 3.13 coverage shard 2`
- Data source or fixture: runs 53230316499, 53242683843, and 53244560893

## Steps to Reproduce

1. Compare the step `Run tests with Pytest and coverage` of shard 2 in the three runs.
2. Compare the end of that shard with the end of the whole run.

## Expected Behavior

A full CI run finishes within 15 minutes also when GitHub assigns slow runners.

## Actual Behavior

Shard 2 ran 9,028 tests in 450 s in run 53242683843 and the same 9,028 tests in 630 s in run 53244560893. In the second run the shard ended at minute 12.8, `Code Quality & Tests (3.13)` ended at 14.7, and the required gate at 15.4.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `9028 passed, 1 skipped in 629.83s`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

The test count is the same, so runner speed probably explains the difference. The two-way split leaves no reserve for a slow runner. `Shell Coverage (Bats + kcov)` varied from 6.6 to 10.1 minutes in the same runs and is the next longest job.

## Proposed Fix / Validation Ideas

- [ ] Give the Python coverage work more reserve: more shards, balanced by measured time, or parallel workers inside a shard if coverage stays correct
- [ ] Coverage result, thresholds, and the set of tests stay the same, and a check proves that every test runs exactly once
- [ ] Check whether `Shell Coverage` needs the same treatment
- [ ] Integration scenario to retest: two full CI runs; report the total and the longest job, with the reserve that remains for a runner 1.5 times slower

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
