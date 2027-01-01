# Preflight Fixes — Issue #1294 (round three)

Timestamp: 2026-12-31T01-56
Plan: .dev/active/1294-parallel-default-maximum-concurrency/plan.2026-12-30T19-37.md
Validator: `scripts/dev_tools/validate_orchestration_artifacts.py plan` (branch-current, Poetry), EXIT_CODE: 0 before and after the fixes.

## Round-Two Defects Re-Checked

- [P2-T4] durable-record `scheduling_mode` producer: resolved. `Invoke-ParallelAdmissionRecord` passes the entry's optional top-level `scheduling_mode` to `New-ParallelSchedulingRecord -SchedulingMode`, and `Invoke-ParallelAdmission.Tests.ps1` gains the `Describe 'record'` cases (speed_first key present; seed fixtures byte-identical). The existing case "prints the scheduling record content and runs no git command" and the Integration case "builds the committed scheduling record" keep their assertions because their entries carry no `scheduling_mode`.
- [P4-T2] AC-2 "pass it to the scheduling entry point" token: resolved. The token "pass scheduling_mode to the scheduling entry point as -Mode" is added to the `SurfaceToken` lists of `.claude/skills/parallel-plan/SKILL.md` and `.claude/agents/parallel-planner.md`, which the suite checks in the source and the bundle copy; P4-T4 and P4-T5 state the same text.

## Fixes Applied In Place

1. [P4-T4] Literal alignment with the asserted token. The task prose read "record `scheduling_mode` on the planner checkpoint, manifest, and `parallel-scheduling.json`", while the P4-T2 token is "record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json". Change: the prose now reads "the manifest". The asserted token is unchanged.
2. [P4-T4] Citation completion (files already in the task's file set). The pinned rule paragraph containing "Hard classes are always edges" exists in `.claude/skills/parallel-plan/SKILL.md` (`## Cohort Seeding`) and `.claude/skills/parallel-add/SKILL.md` as well as `parallel-run`, and all three are `PinnedFile` entries of the wording test; the task named the pinned paragraph only for `parallel-run`. Change: the task states that the pinned rule paragraph of `parallel-plan`, `parallel-add`, and `parallel-run` carries the two P4-T2 rule elements. The acceptance (wording test passes for the eight files) is unchanged.
3. [P4-T5] Citation completion (files already in the task's file set). Both agents carry the pinned rule paragraph with "Hard classes are always edges". Change: the task states that each agent's pinned rule paragraph carries the two P4-T2 rule elements. The acceptance is unchanged.

## Substantive Defects Returned (not fixed in place)

See the preflight return: P2-T4 (AC-13 directory scope has no asserting test).
