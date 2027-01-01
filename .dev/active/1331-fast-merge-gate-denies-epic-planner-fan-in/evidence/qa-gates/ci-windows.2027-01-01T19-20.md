# Windows CI evidence for AC-1, AC-20, and AC-27

Timestamp: 2027-01-01T19-20
Command: gh run download 53183236543 -n poshqc-test-results; counts and coverage read from the JUnit and JaCoCo files
EXIT_CODE: 0
Head: 225f5c646c2ae84ed9406aa78be966a7c385a0e0
Output Summary:
- CI run 53183236543 (pull_request, full run, all checks green): https://github.com/drmoisan/drm-harness/actions/runs/53183236543
- Windows shards 1 to 6: 37735 tests, 0 failures, 0 errors, 19 disabled.
- AC-1: INCIDENT-ADMIT passed for the Claude gate and the Codex gate. The fail-before result is in the earlier feature evidence.
- AC-20: INCIDENT-ADMIT and GATE-K2-READY passed for both gates.
- AC-27, line coverage: helper 165 of 165 (both runtimes); direct leg 219 of 219 (both runtimes); Claude gate 150 of 152, 98.68%; Codex gate 191 of 192, 99.48%. Repository 54675 of 56194, 97.30%. The local baseline was 99.54% for both legs, 98.68% for the Claude gate, 99.47% for the Codex gate, and 97.15% for the repository.
- Coverage gate at S9: not applicable. The baseline evidence of pester and pytest has the source local-fallback, not ci-merge-base.
- The earlier run 53182208976 on a13f4ce3b failed in shard 2 in the step Install PoshQC tooling (PSGallery not found; NuGet reported a missing value for the source option) before any test ran. It is a runner fault, and it used no remediation attempt.
- Base movement: origin/main advanced to 587957258 (#1364) during this run. It shares no changed file with this branch, GitHub reports the pull request as mergeable and clean, and the required check is not strict, so no sync was made.
