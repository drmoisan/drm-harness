Timestamp: 2027-01-01T20-00
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- This run is an observation, not the baseline. The baseline of pester and pytest is the `ci-merge-base` evidence of CI run 53187705660 (`ci-baseline.pester.2027-01-01T19-57.md`, `ci-baseline.pytest.2027-01-01T19-57.md`).
- A first call of the cadence baseline at 2027-01-01T19-41 returned `local-fallback` for both suites (`CI_BASELINE_UNAVAILABLE`, `BASELINE_NO_GREEN_RUN`), because CI run 53187705660 was still in progress. The local pester run was started for that reason. The CI run then completed with success, and the second call returned `CI_BASELINE_OK`, so no local pytest run was needed.
- Local result on the unmodified tree: 37806 passed, 1 failed, 19 skipped, 24 batches, 4 workers; 584 seconds of wall-clock time, 626 seconds with the queue wait. The runner writes no merged coverage when a batch fails, so no local coverage is recorded.
- The one failure is in `enforce-parallel-drift-gate-helpers.Tests.ps1`, `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`: no command named `python` was on `PATH` in the shell that started the run. It is a condition of the run environment. Later runs put the worktree `.venv` binary directory on `PATH`.
- CI job seconds of run 53187705660: pester shards 1 to 6: 814, 1053, 712, 651, 1035, 1107; pytest coverage shards 1 and 2: 478, 266.
