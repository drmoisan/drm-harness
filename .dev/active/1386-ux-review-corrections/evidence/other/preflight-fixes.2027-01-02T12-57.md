# Preflight Fixes: Issue 1386, Changes After the First Preflight

Timestamp: 2027-01-02T12-57
Plan: .dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md

No task was added, removed, reordered, or checked. The results named here come from scratch probes of the unchanged gates with in-memory seams; no repository test suite was run.

1. [P1-T6] | literal formatting | The repository validator refused the plan, because the `Context:` block had 7 rows and the limit is 6. The row of `enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1` (Claude) is removed, and the `Seams` text names that file.
2. [P1-T6] | incomplete seam list | The `Seams` text also names `enforce-orchestration-preimplementation-gate-epic-scope-targets.Tests.ps1` (Codex) and states that `Find-WorktreeResolutionRoot` returns nothing for the file path. Reason: the matched Codex cleanup file returns the session root for each path. With that seam, a merge in progress admits the file in an epic scope, and the refused Codex row could not pass.

Decision table from both gates, for one `.json` file under a synthetic temporary root:

| Case | No ready checkpoint | Ready single-feature checkpoint |
|---|---|---|
| Claude `Write` and `Edit`, and Codex `Write`, no worktree under the temporary root | admitted | admitted |
| Codex `apply_patch`, no worktree under the temporary root | refused | admitted |
| Each of these tools with a registered worktree under the temporary root | refused | admitted |
| Each of these tools in an epic scope, with and without a merge in progress | refused, `target-unresolvable` | refused, `target-unresolvable` |
