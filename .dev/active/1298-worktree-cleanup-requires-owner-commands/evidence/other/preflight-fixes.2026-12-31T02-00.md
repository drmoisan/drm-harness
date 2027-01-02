# Preflight Fixes

Timestamp: 2026-12-31T02-00
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/plan.2026-12-30T20-22.md

Each fix edits task text or preamble only; no task was added, removed, or reordered.

1. Conventions preamble | validator-blind tool-route fact | Added that the launcher `bats` suite accepts no file selection (`scripts/bash/shell-qc.sh test` accepts only `--coverage`), so a task check or phase gate whose selection includes a bats file runs the whole launcher `bats` suite and records that rule.
2. [P1-T2] | validator-blind existing-test interaction | Each new `*.Standalone.Tests.ps1` suite registers `Mock Get-PlannerWorktreeCheckpointText`, which the planner meta row of `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1` requires of every suite that names a removal gate.
3. [P1-T5] | evidence filename spelling | The B dossier is named `fail-before-exception.<timestamp>.md` (the discovery pattern of `evidence-and-timestamp-conventions`) and carries `WhyFailingRunImpossible:`.
4. [P2-T3] | validator-blind existing-test interaction | The existing-test disposition now states that the seam body keeps one `Get-WorktreeItemLiveRoot` and one `Get-WorktreeRunCheckpointText` call site, which the `adapter shape (AST)` row of `enforce-worktree-removal-gate-planner.Tests.ps1` counts as two.
5. [P3-T5] | validator-blind existing-test interaction | Each new `*.LongPaths.Tests.ps1` suite registers `Mock Get-PlannerWorktreeCheckpointText` and `Mock Get-StandaloneWorktreeCheckpointText`, which the planner meta row and the [P3-T3] meta row require.
6. [P5-T1] | hedge removed; citation correction | `remove_detached_worktree` has no removal call of its own (it calls `remove_worktree_safe`), so `cleanup_worktrees_detached_lib.sh` is unchanged and only `cleanup_worktrees_actions_lib.sh` is copied to the bundle. The AC-24 assertion is unchanged.
7. [P6-T4], [P6-T6] | evidence field completeness | Added the runtime-tier evidence fields `Restart reason:`, `Trigger files:`, and `Duration seconds:` to [P6-T4]; [P6-T5] already says "the same fields", and [P6-T6] now carries the [P6-T4] pass fields.
8. [P6-T7] | non-canonical evidence path | `<FEATURE>/evidence/coverage/coverage-comparison.<timestamp>.md` replaced with `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md`. EVIDENCE_LOCATION_OVERRIDE_REJECTED: `<FEATURE>/evidence/coverage/` (named by spec AC-33 and the plan) replaced with `<FEATURE>/evidence/qa-gates/`.
