# Baseline: scope

Timestamp: 2027-01-01T19-45
Command: git merge-base origin/main HEAD ; wc -l <files to edit> ; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 0
Output Summary:
- Merge base of origin/main and HEAD: 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1.
- Generation check: exit 0, no drift.
- Logical line counts before the change:

| File | Lines |
|---|---|
| `.claude/hooks/hook-planner-worktree-removal.ps1` | 485 |
| `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | 161 |
| `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` | 500 |
| `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` | 500 |
| `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh` | 451 |
| `quality-tiers.yml` | 126 |
| `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1` | 359 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.EpicAuthorization.Tests.ps1` | 157 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Issue824.Tests.ps1` | 195 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` | 128 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.RelativeRecord.Tests.ps1` | 338 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Tests.ps1` | 493 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.TriggerScoping.Tests.ps1` | 105 |
| `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.WorktreeResolution.Tests.ps1` | 197 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1` | 210 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Issue824.Tests.ps1` | 195 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.ManifestBranch.Tests.ps1` | 95 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` | 132 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.RelativeRecord.Tests.ps1` | 361 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Tests.ps1` | 431 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.TriggerScoping.Tests.ps1` | 124 |
| `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.WorktreeResolution.Tests.ps1` | 180 |
| `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` | 248 |
| `tests/scripts/claude-hooks/CleanupWorktreeManifestGateMatrix.Tests.ps1` | 393 |
| `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1` | 233 |
| `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` | 196 |
