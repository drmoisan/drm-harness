# Preflight Fixes (Issue #1387)

Timestamp: 2027-01-02T14-03
Plan: .dev/active/1387-release-flow-selects-major-or-minor-bump/plan.2027-01-02T08-44.md
Command: env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>
EXIT_CODE: 0
Output Summary: plan validation passed after the fixes below; no task was added, removed, or reordered.

- P1-T1, P1-T2, P1-T3, P1-T4 | G15 context block | Added one `Context:` block to each task with its edited, matched, and proving symbols.
- P1-T7 | G15 context block | Reworded the task line to begin with `Run`, because the task changes no code. The commands and acceptance are unchanged.
- P1-T2, P1-T6 | unnamed anchor | Named the `PUBLISHING.md` section `### Full release flow`, as in `README.md`, because the P1-T2 tests read a named section before P1-T6 writes it.
- P1-T2 | assertion scope for R-021 | Stated that the removed-option test reads the whole file and matches whole option tokens with exact case. The retained text contains `re-publish`, which a case-insensitive substring search for `-Publish` would match.
- Requirement Test Inventory, P1-T1 | missing test | Added PF-001: the release branch name format is unchanged for `minor` and `major`.
- Requirement Test Inventory, P1-T2 | missing test | Added PF-002: `PUBLISHING.md` drops the manual tag steps and keeps the immutable version note.
