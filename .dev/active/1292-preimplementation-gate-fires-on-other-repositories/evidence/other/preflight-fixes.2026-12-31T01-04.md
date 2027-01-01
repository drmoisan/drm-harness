# Preflight Fixes (Issue #1292)

Timestamp: 2026-12-31T01-04
Plan: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/plan.2026-12-30T19-34.md

Each fix edits task text only. No task was added, removed, or reordered.

1. [P1-T2] | validator-blind defect (test isolation guard) | The new suite dot-sources the Claude gate, so `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` (rows AC-4 and AC-6) requires the baseline isolation form and a probe row. The task text now requires `Register-EpicStateBaselineMock` with the Claude seams and the `Get-CheckpointContent` seam list and a `baseline mock interception probe` row, and adds the discovery guard suite to the task check.
2. [P1-T4] | validator-blind defect (test isolation guard) | The new parity suite reads the `-epic-scope.ps1` copies, whose read seams would enter the guard's loaded-source closure through a `hooks/<name>.ps1` literal. The task text now requires hook paths built from `Join-Path` segments, as `enforce-orchestration-preimplementation-gate.EpicScopeHelperParity.Tests.ps1` does, and adds the discovery guard suite to the task check.
3. [P1-T5] | validator-blind defect (test isolation guard) | Same compliance requirement as fix 1 for the Codex predicate suite; the discovery guard suite is added to the task check.
4. [P2-T1] | validator-blind defect (test isolation guard) | Adds the `baseline mock interception probe` row that the discovery guard (row AC-6) requires of a suite using the helper form.
5. [P2-T2] | validator-blind defect (test isolation guard) | Adds `Register-EpicStateBaselineMock` with the Codex seams and the probe row to the Codex gate-row suite.
6. [P3-T2] | literal consistency | The Codex gate carries the same issue #539 comment stating that the index-0 pattern text is unchanged; the task text now updates it in place without adding a line, so the Codex gate stays at 500 lines.
7. [P3-T2] | missing existing-test disposition | Adds `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`, which also asserts the Codex gate at or under 500 lines and root-to-bundle byte identity, as unchanged.

## Second preflight pass

Timestamp: 2026-12-31T01-12

Fixes 1 to 7 above were re-checked against the tree and kept. The following fixes were added in this pass; each edits task text only.

8. [P3-T1] | missing existing-test disposition | Adds `.EpicScopeTargets.Tests.ps1` and `.EpicScope.Tests.ps1` (rows with `/outside/elsewhere` and `/synthetic-worktrees/epic-other` selectors that fail condition 5 under the helper's `$null` seam), `.AttributionTrailer.Tests.ps1` (its `-C /repo/wt` row is exempt staging), and the listing-count rows of `.ParallelRecords.Tests.ps1`, `.CleanupTargetUnresolved.Tests.ps1`, and `hook-epic-bound-child.Tests.ps1` (Write paths or direct function calls) as unchanged.
9. [P3-T2] | missing existing-test disposition | Adds the Codex `-operands.Tests.ps1` (shared cases; the only gated git row, `git -C $W add x`, fails condition 1 before any listing, so its listing counts hold) and the Codex `-cleanup-target-unresolved.Tests.ps1` (direct function call) as unchanged.
