# Remediation Inputs - Issue #1354 (CI failure, cycle 1)

Remediation-Mode: design

- Issue: #1354
- Pull request: #1357
- Head SHA: 061797789b36a4c5ec9985803adba6dcb7ab7354
- Failing check: `poshqc / PowerShell QC shard 3` (the checks `poshqc / PowerShell QC` and `CI Required Gate` fail only because of it)
- Failing job: https://github.com/drmoisan/drm-harness/actions/runs/53088897463/job/164395815715
- Shard result: 5828 passed, 2 failed, 10 skipped

The mode is `design` because the file to fix is not in the branch diff.

## Finding CI-1 (Blocking)

Finding-Scope: contained
Remediability: autonomous

Two cases of `RE-SAMPLE prints a sample for seed <Seed> and reads no label file` in
`tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` fail at line 79:

```
Expected Read-ReviewFindingSource in module PoshQC to be called 0 times exactly, but was called 1 time
Performed invocations:
[*] Read-ReviewFindingSource -Root 'given'
```

### Cause

The assertion is `Should -Invoke Read-ReviewFindingSource -Times 0 -Exactly -ParameterFilter { $Path }`. The
only recorded call passes `-Root` and no `-Path`, so the filter is true only when `$Path` resolves to a value from
an outer scope. `tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1` line 24 sets
`$script:Path` in `BeforeDiscovery`. It is the only test file that assigns `$script:Path`.

The two files must run in one process, in that order, for the failure to occur. The `shard-files.json` artifacts show:

| CI run | Issue824 file | ReviewFindingReport file | Result |
|---|---|---|---|
| 53084371080 (main, dfceb57c3) | shard 3 | shard 2 | pass |
| 53088897463 (this pull request) | shard 3 | shard 3, later | fail |

This branch adds one test file (968 to 969), which changes the weighted shard allocation. The order dependence
existed before this branch and is not caused by the production change. A re-run of the job would allocate the same
shards and fail again. A local run of the selection below on 2027-01-01 at the same head reproduced both failures: the
shared shard reported 201 passed and 2 failed. The orchestrator's time limit ended that run before it merged its results,
so the plan must record a complete fail-before run.

### Required correction

Make the assertion independent of outer-scope variables. Suggested form, which keeps the meaning "reads no label file":
assert that `Read-ReviewFindingSource` was called exactly once in total (no filter) and exactly once with
`$Root -ceq 'given'`. Check the other `{ $Path }` and `{ $Root }` filters in the same file for the same dependence.
Do not weaken the assertion, change shard weights, or change production code.

### Local reproduction

The local launcher uses 4 worker shards on this host. With three heavier files in the selection, the two files share the
fourth shard:

```
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1 tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1 tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1 tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1 tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1
```

The run takes more than 175 seconds on this host. Expected before the fix: the two RE-SAMPLE cases fail. Expected after the fix: exit 0. Confirm the shared shard from
the shard manifests under `artifacts/pester/parallel/`.
