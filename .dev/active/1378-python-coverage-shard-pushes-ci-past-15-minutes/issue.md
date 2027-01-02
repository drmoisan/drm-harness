# python-coverage-shard-pushes-ci-past-15-minutes (Issue #1378)

- Issue: #1378
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1378
- Work Mode: full-bug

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

## Source
From: .dev/potential/2027-01-01-python-coverage-shard-pushes-ci-past-15-minutes.md
