# CI failure probe

Timestamp: 2027-01-01T23-45
Command: gh api job logs, job list, and artifact list of run 53207536075
EXIT_CODE: 0
Output Summary: a real run with failing tests shows each required behavior.

Run: https://github.com/drmoisan/drm-harness/actions/runs/53207536075 (86df858ea)

The orchestrator replaced the artificial failing test of P3-T3 by this run, because it had real failures. No failing test was added to the branch.

| Observation | Shard 3 | Shard 5 |
|---|---|---|
| Child exit codes | 29, 0, 0, 0 | 2, 0, 0, 3 |
| Job result | failure; runner exit code 1 | failure; runner exit code 1 |
| Message printed from the child log | `Was not able to create a Pester Registry key for TestRegistry` (Invoke-CiChangeScopeMergeBase.Tests.ps1) | `RTL-BLOCK-ORDER`, `PRC-LEDGER-CHAIN-HOLDS`, and three more failed tests |
| Log artifact | poshqc-shard-logs-3 | poshqc-shard-logs-5 |

- Shards 1, 2, 4, and 6 and the static job passed, and no child logs were uploaded for them.
- The merge check `poshqc / PowerShell QC` failed with `poshqc-static: success; poshqc-shard: failure`.
- The Linux job failed with `The run was stopped at the duration limit of 12 minutes (-DurationLimitMinutes) after 720 s. Unfinished batches: 12.`, printed the log of the stopped child, and uploaded poshqc-linux-hook-logs.

The temporary workflow is removed after this record. `CiTimeProbeFailure.Tests.ps1` was never created; the self-review records the comparison with the merge base.
