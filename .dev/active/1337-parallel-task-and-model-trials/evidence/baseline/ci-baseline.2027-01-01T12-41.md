# Baseline of the Pester and pytest suites (P0-T2)

Timestamp: 2027-01-01T12-41
Command: `Invoke-TestCadence.ps1 baseline -Format evidence -Suite pester` and the same command with `-Suite pytest`, then one local run of each suite through `run-test-suite.sh`
EXIT_CODE: 3 for each CI baseline command; 0 for each local run
Output Summary: no CI baseline exists for the merge base, so each suite has one local run at the unchanged tree. Both passed.

## CI baseline result

- Merge base: `49e2fdcf90266083dd0d7efd4d952909058ae284`
- `pester`: source `local-fallback`, reason `CI_BASELINE_UNAVAILABLE`, detail `BASELINE_NO_GREEN_RUN`
- `pytest`: source `local-fallback`, reason `CI_BASELINE_UNAVAILABLE`, detail `BASELINE_NO_GREEN_RUN`

The CI run of that commit on `main` (53131826180) failed in the jobs `harness-self-test / powershell-reference / PowerShell QC` and `harness-self-test / verify`. This branch did not cause that failure. The result permits one local run of each suite.

## Local run

| Suite | Command | Exit | Passed | Failed | Skipped | Line coverage | Branch coverage | Elapsed seconds (with queue) | Run seconds |
|---|---|---|---|---|---|---|---|---|---|
| `pester` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 0 | 36857 | 0 | 19 | 97.16% (53580 of 55145) | not measured | 942 | 571 |
| `pytest` | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch` | 0 | 17679 | 0 | 7 | 98.02% (35901 of 36625) | 95.56% (13314 of 13932) | 608 | 135 |

The Pester coverage is a merge of the four shard reports; each line counts once.

## Per-file figures

| File | Line coverage |
|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.74% (178 of 184) |

The new files of this change have no figures before the change: `TaskTrialPlan.psm1`, `TaskTrial.psm1`, `TaskTrialRecord.psm1`, and `Invoke-TaskTrial.ps1` below `scripts/dev-tools/`, and `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`.
