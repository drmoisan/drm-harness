# Preflight Fixes - Issue #1328

Timestamp: 2026-12-31T01-52
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. [P1-T4] | ordering (validator-blind, changed existing behavior) | Added an `Existing tests:` line naming `test_execution_environment_brief_contracts.py` (`test_brief_copies_are_byte_identical`) as an expected intermediate failure in the task check until [P1-T7] renders the `.claude` copies, required to pass at the [P1-T12] gate. The acceptance condition is unchanged.
2. [P2-T2] | acceptance condition unsatisfiable at its cadence point | The 85% line-coverage figure for the hook is now read from the full `pester` gate of [P3-T1], because a task check measures no coverage under `## Test Cadence (Mandatory)`. The threshold and the asserted value are unchanged.
3. [P1-T11] | literal clarification | Stated that "base table model under each `fable_policy`" includes the existing `disabled` clamp of the `fable` cell to `opus` that applies to every non-overlay agent (`test_disabled_clamps_fable_cell_to_opus`). The asserted intent (no overlay effect for the three agents) is unchanged.
