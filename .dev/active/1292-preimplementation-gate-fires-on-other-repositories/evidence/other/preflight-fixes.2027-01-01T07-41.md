# Preflight Fixes (Issue #1292, superseding plan)

Timestamp: 2027-01-01T07-41
Plan: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/plan.2027-01-01T02-27.md

Each fix edits task text only. No task was added, removed, or reordered. [P1-T4] inherits both fixes through its requirement of the same rows as [P1-T2].

1. [P1-T2] F28 | test that does not reach the named condition | A probe of both gates shows that `Get-OrchestrationCommandTarget` targets compared with the session root under OrdinalIgnoreCase reject a case variant of the session root at condition 2, before the listing. F28 was the only row cited by R-029 for case-insensitive containment, so that property of condition 4 had no row that could fail. F28 now also covers a case variant of the registered worktree root, and states which spellings assert one listing call.
2. [P1-T2] F5 | missing boundary value | The filesystem root `/` is an ancestor of the session root, and a containment check that appends a slash to it does not match. F5 is now parameterized over the parent directory and `/`.
