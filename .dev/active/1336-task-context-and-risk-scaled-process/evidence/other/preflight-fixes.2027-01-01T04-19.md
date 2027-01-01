# Preflight Fixes — #1336

Timestamp: 2027-01-01T04-19
Plan: .dev/active/1336-task-context-and-risk-scaled-process/plan.2026-12-31T22-50.md

Each entry changes task text, preamble text, or an inventory row. No task was added, removed, or reordered.

- PREFLIGHT-FIX: Order paragraph, P1-T4 (applies to P2-T4 and P3-T4) | incomplete gate condition | stated the inline fallback and its evidence for exit 3 of `Invoke-PhaseGate.ps1 run`
- PREFLIGHT-FIX: P1-T3 | stale text not named | named the "G1 through G14" and "G10 to G14" comments of `plan-gate-discrimination.ts`
- PREFLIGHT-FIX: P2-T3 | wrong anchor | replaced the `Get-CheckpointObjectOrdinalMember` Match row, because that function compares with `-ceq`, and stated the ordinal comparison that spec section 2.5 requires
- PREFLIGHT-FIX: P3-T1 | incomplete comparison rule | stated the ordinal comparison of names and values, and the help text
- PREFLIGHT-FIX: P4-T2 | incomplete section content | stated that the one section keeps the minimal-audit directive
- PREFLIGHT-FIX: P4-T5 | wrong generator condition | stated how existing entries are changed, and that each `find` occurs exactly once after earlier entries
- PREFLIGHT-FIX: R-076 | wrong task list | added P2-T1, which owns the Python completion test
- PREFLIGHT-FIX: PF-001 | missing test row | whitespace-only line ends the block
- PREFLIGHT-FIX: PF-002 | missing test row | zero-width suffix on the compared values
- PREFLIGHT-FIX: PF-003 | missing test row | case-variant keys
- PREFLIGHT-FIX: PF-004 | missing test row | `route_id` of null
- PREFLIGHT-FIX: PF-005 | missing test row | zero-width suffix in the batch-budget check
- PREFLIGHT-FIX: PF-006 | missing test row | directive kept in the small-path section

Observed for the P2-T3, P3-T1, PF-002, and PF-005 entries: in the installed PowerShell, `-ceq` and `-ccontains` return true for `small` against `small` plus U+200B, and `[string]::Equals` with `Ordinal` returns false.
