# Preflight Fixes (second preflight)

Timestamp: 2027-01-01T04-02
Plan: .dev/active/1356-parallel-coordinator-event-loop-gaps/plan.2026-12-31T22-38.md

- [P1-T1] T16: added a key-phrase check for each event row whose reaction has no backticked token or reason name. Such a row could otherwise state a wrong reaction and still pass.
- `## Requirement Test Inventory`: added PF-004, owned by [P1-T1] and [P2-T2], for that check.
- `## Write Set`: added the promotion record `.dev/potential/promoted/2026-12-31-parallel-coordinator-event-loop-gaps.md`. The branch already creates it, so the scope check of [P3-T4] would have failed on it. No acceptance text changed.
