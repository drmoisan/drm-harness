# Preflight Fixes

Timestamp: 2027-01-01T09-22
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/plan.2027-01-01T03-52.md

1. Design decision D2, incomplete constraint. The text now states that `Get-StandaloneWorktreeCheckpointText` reads only through `Get-WorktreeRunCheckpointText`. A direct read in a function whose name contains `Checkpoint` is a census seam of the epic-state isolation guard, which requires an exact `$null` mock in every suite that loads a gate. The Diagnostics suite is not edited (AC-34) and would fail that guard.
2. Row PF-003, incomplete task and scope list. The row now covers the adapter suites of [P2-T3] and [P2-T5] and the D2 constraint. The guard test is unchanged.

The round-one defect (`quality-tiers.yml` missing from [P3-T1] and the write set) is resolved in this revision.
