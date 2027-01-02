# Phase 0 Pester baseline

Timestamp: 2027-01-01T19-48
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (PATH with the worktree .venv/bin appended)
EXIT_CODE: 1
Duration seconds: 1114
Output Summary:
- pass 38058, fail 2, skipped 19, total 38079 (from the four shard JUnit files)
- repo-wide line coverage 97.23% (55457/57037, 549 files)
- .claude/lib/ux-evidence/UxPenpotJournal.psm1 line coverage 92.05% (139/151)
- shard 3 exited 2, so the run wrote no merged artifacts/pester files; coverage is the per-line union of the four shard powershell-coverage.xml files (a line counts as covered when any shard executed it), computed by SCRATCH/issue-1369-cov.py
- both failures exist before any change of this item, and neither file is in the Write Set:
  - tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1 :: keeps enforce-orchestration-preimplementation-gate.ps1 at or under 500 lines in the repository and the bundle (got 501)
  - tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 :: parse-checks each root and bundled hook and keeps every file within 500 lines (got 501)
- cause: .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 has 501 lines on origin/epic/ux-gated-workflow-integration (500 on origin/main)
