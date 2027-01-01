# Final QC Pester run

Timestamp: 2027-01-01T20-45
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -Coverage (PATH with the worktree .venv/bin appended)
EXIT_CODE: 1
Pass type: full
Tier: CURRENT
Restart reason: an earlier full pass on the same head lacked the .venv/bin PATH entry, and one Python cross-runtime test failed for that reason only
Trigger files: none
Duration seconds: 623
Output Summary:
- result: NOT PASSED. P2-T2 requires zero failures and this run has 2
- pass 38932, fail 2, skipped 19, total 38953 (from the 24 shard JUnit files)
- repo-wide line coverage 97.26% (56036/57616, 553 files)
- .claude/lib/ux-evidence/UxPenpotJournal.psm1 line coverage 92.94% (158/170)
- shards 11 and 21 exited non-zero, so no merged artifact was written; coverage is computed by SCRATCH/issue-1369-cov2.py from the run's coverage-points.tsv and the 24 shard coverage-hits.tsv files
- head: bd8dcd456, which includes the merge of the integration branch (merge commit 58d0bf8e8)
- both failures are also in the Phase 0 baseline; neither file is in the Write Set:
  - tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1 :: keeps enforce-orchestration-preimplementation-gate.ps1 at or under 500 lines in the repository and the bundle (got 501)
  - tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 :: parse-checks each root and bundled hook and keeps every file within 500 lines (got 501)
- cause: .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 has 501 lines on origin/epic/ux-gated-workflow-integration at 1c48c57cf (500 on origin/main at 245f8a0f1)
- earlier attempts: one full pass without the PATH entry (38931 passed, 3 failed, 768 seconds) and queue timeouts (exit 75, not failures)
