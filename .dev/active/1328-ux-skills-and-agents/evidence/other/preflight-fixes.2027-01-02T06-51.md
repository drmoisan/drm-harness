# Preflight Fixes - Issue #1328 (repeat on the merged tree)

Timestamp: 2027-01-02T06-51
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. `## Required References` | stale status | #1327 is merged; its names are no longer called provisional.
2. `## To Confirm After #1327 Merges` | stale status | Records that U1 to U10 hold on the merged tree, and states the one reader behavior the plan relies on.
3. [P1-T1], [P1-T10] | missing test (PF-03) | `## Library Use` gains `Bash form:` and a single-quote-free worked block. A synthetic probe of `Invoke-UxWriteBoundaryDecision` showed that a call with nested quoting and an output operator is denied during an active run, and that the single-quoted form is not.
4. [P1-T2], [P1-T10] | missing test (PF-04) | The Penpot observation and payload JSON files go outside the repository. The preimplementation gate treats a JSON file under `.dev/ux/` other than the CD-2 records as an implementation write.
5. [P1-T2], [P1-T10] | missing test (PF-05) | `ux-designer` returns uncovered-event context to the coordinator, which alone writes `ux-state.json`.
6. [P1-T1], [P1-T10] | missing test (PF-06) | `Preview and production code:` names script and JSON files under `.dev/ux/` as implementation writes.
7. [P2-T3] | stale test location | The `NoEnvelope` coverage case moved to `PreToolUseDispatch.Parity.Integration.Tests.ps1`, which is in the integration lane and runs in CI only.
8. `## Pre-Mortem` | stale CI statement | Names the integration lane job, and states that the two new Pester files need no lane, shard, or weight registration.
9. `## Spec Rule Test Inventory` | inventory rows | PF-03 to PF-06 added for the cases above.

No task, acceptance criterion, or scope changed.
Validation: branch-current Python CLI, subcommand `plan`, exit 0.
