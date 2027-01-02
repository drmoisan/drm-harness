Timestamp: 2027-01-02T01-23
Command: SCRATCH/orch-sync.sh and SCRATCH/x-pester.sh: format (non-writing), analyze, and leak scan; run-test-suite.sh pester (selection, then full with -DurationLimitMinutes 90); run-test-suite.sh pytest (six files); run-test-suite.sh bats
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: merge of origin/main 33276909d (issue #1298) into the branch; merge commit 934589c21
Trigger files: none
Duration seconds: 580
Output Summary:
- Overlap: no path outside the feature folder is changed both by this branch and by the merged #1298 or the pushed #1307 branch (e5f524bec).
- Static: format 0 files would change, analyzer 0 findings, leak scan 0 failures.
- Full Pester run on 934589c21: exit 0, 41948 passed, 0 failed, 19 skipped. Repository line coverage 97.24 percent (55267 of 56835 lines). The nine measured copies keep the figures of pester-full, and no changed executable line is uncovered.
- pytest: 51 passed, 0 failed. bats: exit 0.
- An earlier selection run of five test folders exited 1 with 7 failed rows. One row needs a Python interpreter on PATH, which that run did not supply. Six rows of tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1, a file of main that this branch does not change, failed because the development-docs module was not visible in that shard. Both files pass alone (82 passed) and in the full run.
- The bats run changed the mode of 14 tracked fixture and helper files. The modes were restored; no content changed.
- Drift: Invoke-ParallelDriftDetection.ps1 for item 1367 on 934589c21 against merge base 33276909d returned no_escape.
