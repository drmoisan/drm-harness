# pester-files-exceed-60s-with-concurrent-workers (Issue #1376)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1376-pester-files-exceed-60s-with-concurrent-workers/ (Issue #1376)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1376
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1376
- Last Updated: 2027-01-02
- Work Mode: full-bug

## Summary

Four Pester test files take more than 60 seconds in CI since the shards run four test processes at a time. The `pester` suite therefore stays at the slower `CURRENT` test cadence. This is the remainder of #1307.

## Environment

- OS/version: GitHub Actions, Windows runners
- Python version: not applicable
- Command/flags used: `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53242683843`
- Data source or fixture: CI runs 53242683843 (four workers per shard) and 53218578094 (one process per shard)

## Steps to Reproduce

1. Run the command above on a full CI run of `main` at or after `8ae47115e`.
2. Read the outlier list.

## Expected Behavior

Every file in the unit shards takes at most 60 seconds, and the command reports `OUTLIERS_OK`.

## Actual Behavior

The command reports `DIAGNOSTIC_OUTLIER` for four files: `DocsLedgerCommands.UpdateLedger` 91.3 s, `enforce-epic-merge-gate-direct-planner` (Claude) 71.0 s, `DocsPythonTokens` 64.6 s, `hook-dependency-failure.Claude` 61.8 s. With one process per shard they took 41.1, 43.9, 40.4, and 29.8 seconds.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `LANES_OK, DIAGNOSTIC_OUTLIER`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [x] Low

## Suspected Cause / Notes

The increase is probably the load of the concurrent workers. This is an inference from two runs, not a controlled measurement. Cost inside the files: `Test-Json` parses the composed schema on every call (21 cases of up to 8.2 s); one `DocsPythonTokens` case builds 262,144 tokens twice (52.8 s); the two hook files evaluate about 300 short cases one at a time. A full CI run took 11.4 minutes, so this does not threaten the 15-minute limit.

Details: `.dev/active/1307-pester-slow-files-and-lane-tags/evidence/other/residual-follow-up.2027-01-02T03-47.md`. Two smaller defects are recorded there and can be fixed here: `Invoke-TestCadence.ps1 compare -Format evidence` prints a non-fatal PropertyNotFoundException for `reason`, and the `PowerShell CI` bullet of `atomic-plan-contract/SKILL.md` does not name the integration lane job.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: keep the compiled schema between `Test-Json` calls; lower the cost of one token in `Get-DocsPythonToken`
- [ ] Keep the same test cases and results before and after
- [ ] Integration scenario to retest: the diagnose command reports `OUTLIERS_OK` on two full CI runs
- [ ] Do not raise the 60-second limit to hide a slow file

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
