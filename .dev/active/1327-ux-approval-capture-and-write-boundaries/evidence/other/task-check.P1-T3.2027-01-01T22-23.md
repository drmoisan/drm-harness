# Task check [P1-T3] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-23
Command: `git diff -U0 -- .dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md` (working tree against HEAD, before the task commit), and a search of `tests/` for the spec path
EXIT_CODE: 0
Output Summary: 7 lines added and 1 line changed in `spec.md`, in three hunks at the lines of the production table, the test table, and the existing-test-edits table of `## Proposed File Inventory` (between that heading and `## Constraints & Risks`). No acceptance criterion line changed. No test file reads the spec, so the selection is empty.

## Changed files

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/spec.md`: one production row for `ux-write-boundary-command-scan.ps1` in both hook trees; test rows for `ux-write-boundary-command-scan.Tests.ps1`, `ux-write-boundary-command.ProbeTable.Tests.ps1` (part file under AC-57), and `ux-write-boundary-command.ProbeTable.Cases.ps1`; the `cross-tree-helper-identity.Tests.ps1` row now names three twin file names; rows for `ux-write-boundary.Parity.Tests.ps1` and `ux-approve-skill-contract.Tests.ps1` in the existing-test-edits table

## Selection and rule

Rule: for a changed Markdown path, the contract tests that read that path. Search of `tests/` for the spec path: no match. No selected tests; no format, lint, or type step applies to a Markdown file.
