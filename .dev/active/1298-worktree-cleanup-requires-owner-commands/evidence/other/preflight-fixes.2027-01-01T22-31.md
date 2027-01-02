# Preflight Fixes

Timestamp: 2027-01-01T22-31
Plan: .dev/active/1298-worktree-cleanup-requires-owner-commands/remediation-plan.2027-01-01T22-20.md

1. [P0-T1], imprecise file scope. The write set holds two suites that this cycle creates, which cannot be checked before they exist. The task now names the PowerShell files that exist before the cycle.
2. [P1-T3], missing test. The D2 rule for a listed root outside the live set had a row for the standalone branch only (R-020). PF-001 adds the row for a parallel record.
3. [P1-T3], missing test. The rule that readable checkpoints without a record of the target permit the removal had a row for the standalone branch only (R-018). PF-002 adds the row for a parallel record.

No task was added, removed, or reordered. No write-set entry changed.
