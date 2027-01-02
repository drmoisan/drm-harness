# Preflight Fixes (Remediation Plan, Cycle 1)

Timestamp: 2027-01-02T11-33
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/remediation-plan.2027-01-02T11-17.md

PREFLIGHT: ALL CLEAR
CONVERGENCE: NO FURTHER ROUNDS EXPECTED

No suite was run. The Python CLI validator (`plan` subcommand) exited 1 before the edits with the three G15 findings below, and exits 0 after them. The installed MCP validator reported no finding in either state.

## Fix 1

- PREFLIGHT-FIX: [P1-T1] | G15 context block | added the `Context:` block with three `Edit`, one `Match`, and two `Test` rows

## Fix 2

- PREFLIGHT-FIX: [P1-T2] | G15 context block | added the `Context:` block with one `Edit` and one `Test` row

## Fix 3

- PREFLIGHT-FIX: [P1-T3] | G15 context block | added the `Context:` block with one `Edit` and one `Test` row

## Design check

| Input | Task | Test that fails when the rule is broken |
| --- | --- | --- |
| F1, a member named `Keys` | P1-T1 | R-001, R-002, R-003 |
| F2, tab, marker alone, and the folder reader at every nesting level | P1-T1 | R-004 to R-007, R-020 to R-025 |
| F3, row A02 | P1-T3 | R-016 |
| F4, an object whose members state nothing | P1-T1 | R-008 to R-011 |
| F5, trailing dots | P1-T2 | R-013 to R-015 |
| Superseded guard text in the main plan | P1-T3 | R-026 (record check) |
| `user-story.md`, first and fourth criterion | P2-T2 | R-017, R-018 |

Confirmed against the tree: both section readers and their patterns; the seven subsections of `## Proposed Behavior`; the manifest path rule, which admits a file named `Keys` at the root and a path with a line end, so each input place of [P1-T1] can pass through the writer; the four places of the leading-blank form in the main plan; and the named existing tests. The guard judges each input line before the list marker is added, so an item whose first line is `## b` gives `- \## b`.
