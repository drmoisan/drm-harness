# Preflight Fixes, Round Two - Issue #1337

Timestamp: 2027-01-01T12-06
Plan: .dev/active/1337-parallel-task-and-model-trials/plan.2027-01-01T06-26.md

| Location | Defect class | Change |
|---|---|---|
| spec API / CLI Surface; P2-T3, PF-007 | Command correction | `git rev-parse --verify` exits 128 for a missing name, and `-q --verify` exits 1. Both were run. The lookups now use `-q`, and a missing branch gets no further command, because `merge-base --is-ancestor` also exits 128 for it. |
| spec API / CLI Surface; P2-T3, PF-006 | Inconsistent wording, missing test | The code table gives `Settle` the code `TRIAL_INPUT_INVALID`, but the exit table did not cover it. Stated exit 3 and added a test row. |
| spec API / CLI Surface; P2-T3 | Inconsistent wording | `git status` of a trial branch runs in the trial worktree, not in the record's worktree. |
| spec Refusal codes | Inconsistent wording | `TRIAL_DEPENDENCY` no longer names test paths, because condition 5 reports them as `TRIAL_SHARED_FILE`. |
| spec Preimplementation gate leg | Incomplete table | Added the Poetry and npm forms to the table that defines W. |
| P1-T1, PF-005 | Missing test constraint | A slice leaves out the master plan's rules and inventory, so its preamble refers the executor to them. |
| P3-T1, PF-008 | Missing test constraint | Stated that the launcher record is marked opaque in the real scanner, and that `-m` and `-F` values are not redirections or operands. |
