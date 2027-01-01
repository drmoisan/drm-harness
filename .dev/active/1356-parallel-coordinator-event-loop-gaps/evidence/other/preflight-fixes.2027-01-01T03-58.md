# Preflight Fixes

Timestamp: 2027-01-01T03-58
Plan: .dev/active/1356-parallel-coordinator-event-loop-gaps/plan.2026-12-31T22-38.md

- `## Conventions` and [P1-T1]: removed the row count 25; the spec event table is the source and now has 26 rows.
- [P1-T1] T16: added the prose checks of the silent-child, held, and owner-decision rows, and of the two definitions. None of them was covered by the backticked-token rule.
- [P0-T2]: the CI baseline evidence filenames now name the suite, as `evidence-and-timestamp-conventions` requires.
- `## Existing Tests That Read the Edited Text`: added `validate-orchestrator-output-resolution.Tests.ps1`, which reads the agent file.
- `## Requirement Test Inventory`: added PF-001, PF-002, and PF-003, all owned by [P1-T1] and [P2-T2].
