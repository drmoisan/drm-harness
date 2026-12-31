Timestamp: 2026-12-31T21-20
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 964
Output Summary:
- Commit under test: 42f94d32b7cb55f61b2aa71101bfad2d8bbcc584. The later P4 commits change only the feature folder.
- 34649 cases reported: 34631 passed, 0 failed, 18 skipped. Four more cases were discovered and not run. Four shards, each exit 0. One attempt, no repeats.
- Repository line coverage: 97.05 percent (52231 of 53819 lines). Threshold 85: met. Pester measures no branch coverage.
- `.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` (new): 91.05 percent (173 of 190). The 17 uncovered lines are the default process seam, which starts real processes (11 lines), five other default seam bodies (write, remove, state directory, clock, sleep), and the script entry.
- `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`: 99.64 percent (280 of 281); CI baseline 99.64.
- No module was split from Invoke-PhaseGate.ps1.
- Baseline source: CI (run 52841640722 on e263b616), 34480 passed, 97.15 percent. No drop is judged here; the CI-to-CI judgment is made at S9.
- For information, five files read lower in this local run than in the CI baseline. None is changed by this branch, or by the merge that moved the base from e263b616 to 9aec8aca0. The cause was not established.
  - .claude/lib/hook-dispatch/HookDispatchRunner.psm1: 98.82 to 82.35
  - .codex/hooks/hook-dispatch.ps1: 99.35 to 92.90
  - scripts/dev-tools/Measure-HookProcessCost.ps1: 86.36 to 31.82
  - .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1: 96.90 to 96.51
  - scripts/dev-tools/new-claude-worktree-session.ps1: 61.33 to 58.67
