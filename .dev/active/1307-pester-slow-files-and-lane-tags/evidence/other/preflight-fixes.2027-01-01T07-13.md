# Preflight Fixes (Issue #1307)

Timestamp: 2027-01-01T07-13
Plan: .dev/active/1307-pester-slow-files-and-lane-tags/plan.2027-01-01T01-58.md

Each entry is a trivial defect fixed in place. No task was added, removed, split, or reordered.

- P1-T1 | superseded statement | The task now restates the header and `BeforeDiscovery` comments of the Discovery suite, which describe a discovery-phase probe-seam scan that R8 removes.
- P2-T1 | superseded statement | The task now restates the header sentence of `TestCadenceDiagnostic.Tests.ps1` that no test reads a file, because the `TCD-LANES-REPO-FILE` rows read committed files.
- P2-T5 | superseded statement | The docs-only item now names its two ruleset statements (eight currently required contexts, docs-only head blocked under the 20-context ruleset), which the confirmed single-context ruleset makes false.
- P3-T1 | superseded statement | The task now restates the headers of the four source files, which describe the blocks that move.
- P3-T1 | missing test named in acceptance | The acceptance now includes the epic-state Discovery rows of both `codex-hooks/hook-dispatch` files, because the new file is in a guarded folder and dot-sources a hook file.
- R-036 | wrong inventory row | The row now covers the two parity files and the two codex hook-dispatch files.
