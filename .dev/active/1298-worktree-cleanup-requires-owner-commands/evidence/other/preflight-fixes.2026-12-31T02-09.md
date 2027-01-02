# Preflight Fixes (round two)

Timestamp: 2026-12-31T02-09
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/plan.2026-12-30T20-22.md

Each fix edits task text only; no task was added, removed, or reordered.

1. [P3-T1] | literal alignment with the cited criterion | The row list now names one `Pending` row for each of `Listing`, `RunRecord`, `Status`, `MergeAncestor`, and `HeadAncestor`, which AC-16 (already cited by the task) requires; the task's implementation text already stated `Pending` per git fact.
2. [P5-T3] | test-file citation correction | The AC-9 rows (`planner_worktrees`, `parallel-planner-state.json`, `cleanup-merged-worktrees`, absence of `--apply` and `scratch worktrees`) stay in `parallel-orchestrate-run-closing.Tests.ps1`; the AC-15 rows (helper in substeps 1 and 4, both proceed codes, deferral naming the code) go into a `Context 'run closing helper'` of `worktree-cleanup-skill-text-contract.Tests.ps1`, the suite AC-15 names. The set of assertions is unchanged.
3. [P5-T5], [P5-T6] | validator-blind task-check ordering | [P5-T5] asserted the D form over the five files of AC-26, but `.claude/skills/epic-plan/SKILL.md` still holds the plain form until [P5-T6] regenerates it, so the [P5-T5] task check could not pass. [P5-T5] now covers the four files edited by [P5-T3] to [P5-T5], and [P5-T6] adds `.claude/skills/epic-plan/SKILL.md` to the same `Context 'D form'`. The assertions present at the [P5-T8] phase gate are unchanged.
