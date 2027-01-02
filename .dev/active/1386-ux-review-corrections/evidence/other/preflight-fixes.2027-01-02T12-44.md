# Preflight Fixes: Issue 1386

Timestamp: 2027-01-02T12-44
Plan: .dev/active/1386-ux-review-corrections/plan.2027-01-02T07-21.md

No task was added, removed, reordered, or checked. The results of the scratch probes named here come from in-memory seams; no repository test suite was run.

1. [P1-T1] | missing guard | States that `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` judges the new suites, names the load form that the existing recorder suite uses, and adds the guard file to the task checks of [P1-T1] and [P1-T2]. Reason: a probe of the guard functions found that a path literal to the recorder makes `Invoke-CodexSubagentAttestationCommand`, the function under test, a seam that needs a null mock.
2. [P1-T6] | incomplete seam list | States that the epic, item, and run checkpoint readers of the gate modules return nothing. Reason: in a probe, the gate accepted the `.json` file of both runtimes while it could read the checkpoints of the live worktree, and refused it when these readers returned nothing. The `.txt` file was accepted in both cases.
3. [P1-T8] | incomplete union | Adds `discovery-capability.Tests.ps1` (Codex hooks), `DiscoveryCapability.Tests.ps1`, and `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, which name a changed file, and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, which reads the new suites.
4. Requirement Test Inventory, R-004 | wrong row | Replaces `NO-TEST:` with the existing test that compares the bundle copies.
5. Requirement Test Inventory, PF-001 | missing row | Adds the row for the `.json` refusal test that the text of [P1-T6] names.
