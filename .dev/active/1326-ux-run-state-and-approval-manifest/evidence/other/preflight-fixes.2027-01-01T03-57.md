# Preflight Fixes: Issue #1326 (repeat preflight after the main sync)

Timestamp: 2027-01-01T03-57
Plan: .dev/active/1326-ux-run-state-and-approval-manifest/plan.2026-12-30T20-18.md
Directive: PREFLIGHT VALIDATION ONLY (single-pass preflight; no task executed, no box checked)

## Fixes Applied In Place

1. [Execution Terms, test naming] | inventory anchor | "The inventory" now means `## Spec Rule Test Inventory` together with the `PF-` rows of `## Requirement Test Inventory`.
2. [Execution Terms, runtime tiers] | missing evidence field | The Phase 0 test-suite baselines record why they are local runs and record `Duration seconds:`, as `## Phase 0 Requirements` of the plan contract now states.
3. [P1-T3] | unsatisfiable literal, meaning preserved | `"fixture": true` cannot be inside a string or other non-object `checkpoint`; the case-level label covers those cases.
4. [P3-T6] | missing self-review rows | The self-review records `Superseded statements` and `Multi-runtime edge values`, which the plan contract now requires.
5. [P1-T1, P1-T2, P1-T3, P2-T1, P2-T2, P2-T3, P2-T4, P2-T5] | missing tests | `## Requirement Test Inventory` was added with rows PF-001 to PF-014. Each row names tests in a test file that its task already creates.

Substantive defects are returned in the preflight result and are not applied here.
