# Preflight Fixes

Timestamp: 2026-12-31T01-37
Plan: .dev/active/1293-coordinator-cannot-adopt-external-child/plan.2026-12-30T20-22.md

## Fix 1

- Location: [P1-T2]
- Defect class: stale or incomplete anchor (seam set named for "as enforce-epic-merge-gate.Tests.ps1 does")
- Observation: `Invoke-EpicMergeGateDecision` reads the item target, the child and epic checkpoints, and the docs-only seams before and after the parallel branch. The `BeforeAll` block of `tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1` mocks `Resolve-EpicMergeGateItemTarget`, `Invoke-DocsOnlyGhExe`, `Invoke-DocsOnlyGitExe`, and the `WorktreeItemResolution` and `WorktreeRunResolution` module seams, and each case mocks `Get-ChildOrchestratorCheckpointContent` and `Get-EpicOrchestratorCheckpointContent`. The task named only two of these seams.
- Change made: the task text now names the full seam set of that file. The cases, the asserted outcomes, and the "mocks only" condition are unchanged.

## Validator Runs

- `mcp__drm-harness__validate_orchestration_artifacts` (`artifact_type: plan`): ok.
- Branch-current Python CLI `scripts.dev_tools.validate_orchestration_artifacts plan`: `plan validation passed`, exit 0.
