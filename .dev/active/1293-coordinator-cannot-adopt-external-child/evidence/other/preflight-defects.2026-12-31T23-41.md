# Preflight Defects (resumed preparation, round two)

Timestamp: 2026-12-31T23-41
Plan: .dev/active/1293-coordinator-cannot-adopt-external-child/plan.2026-12-30T20-22.md (Version 0.4)
Base: origin/main 4b22c27b750af71025c8acc0ffd8bb72f7852fc8

Status: preflight is not cleared. Round one returned 11 substantive defects, and the single permitted planner revision addressed them. Round two returned the signal `PREFLIGHT: REVISIONS REQUIRED` with the one substantive defect below. The run is halted with `blocked_reason: validator_failed`, pending an owner decision on a further revision.

## Remaining Defect

- Location: [P3-T5]
- Defect class: spec rule with no test or check that fails when it is broken (design check)
- Observation: spec "Adoption procedure" item 11 states "Substep 1 text is otherwise unchanged" for `### Run Closing`. The plan states this only as a disposition ("Run Closing substep 1 text is not edited"), and nothing verifies it. `parallel-orchestrate-run-closing.Tests.ps1` RC2 pins only section-wide tokens, such as `git worktree unlock` and `worktree_removed_at`. If the condition "only when the lock reason names the item's own agent" became an unconditional unlock, every existing suite, every [P1-T1] assertion, and [P3-T5] would still pass, although the new item 11 depends on that condition.
- Required change: add this sentence to [P3-T5] before "Acceptance:", and have the evidence record its result: "Confirm also that the text of `### Run Closing` substep 1 (the line starting "1. **Item worktrees.**" up to the line starting "2. **Final status.**") in `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy equals its text at that merge base."
- Placement: the check belongs in [P3-T5] rather than [P1-T1], because every [P1-T1] test must fail before the change. No task is added or reordered, and the write set is unchanged.

Not fixed in place, because the correction changes what is asserted.
