Timestamp: 2027-01-01T03-58
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (working directory = this worktree; worktree .venv/bin appended to PATH)
EXIT_CODE: 0
Output Summary:
- CI baseline fell back: local-fallback, CI_BASELINE_UNAVAILABLE, BASELINE_NO_GREEN_RUN (evidence/baseline/ci-baseline.pester.*.md)
- run targeted this worktree: shard logs and merged reports were written under artifacts/pester/ of the worktree
- Invoke-PoshQCParallelTest: workers=4, exit code=0, all 4 shards exit 0
- tests: 35897; passed 35874; failed 0; errors 0; not run 23 (19 testcases recorded as Skipped)
- repository line coverage: 97.15% (53400 covered, 1565 missed)
- .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 line coverage: 96.79% (271 covered, 9 missed)
Duration seconds: 589
Pass type: full
Tier: CURRENT
