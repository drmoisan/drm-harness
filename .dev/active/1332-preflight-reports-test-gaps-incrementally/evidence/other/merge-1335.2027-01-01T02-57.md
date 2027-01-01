# Merge of Issue 1335

Timestamp: 2027-01-01T02-57
Command: git merge --no-ff --no-commit 651674c511f9308c63a4aee7eec92b12c6ef9431
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: git stopped with four conflicted files, all copies of `atomic-plan-contract/SKILL.md`; all four are resolved.

- Stated `HEAD_1335`: 651674c511f9308c63a4aee7eec92b12c6ef9431. `MAIN_A` is an ancestor of it.
- Conflicted files: the `.claude` and `.agents` sources and the bundle copy of each. Each had one conflict, at the end of `## Non-Overridable Evidence Path Clause`.
- Side of this branch: both repeated Phase 0 paragraphs of that section were deleted (change E of the spec).
- Side of #1335: only the repeated `Output Summary:` paragraph is deleted. `test_output_summary_paragraph_appears_once` requires the three lines above it to stay at the end of the section.
- Resolution: the text of #1335. The three lines repeat `## Phase 0 Requirements` word for word, so no rule changes. The test that requires them is not in the diff of this branch, and #1335 owns it.
- Adjusted to match, in files of this branch:
  - `PCW-INV-PHASE0-ONCE-*` still requires both paragraphs in `## Phase 0 Requirements` and one occurrence of the `Output Summary:` paragraph. It no longer requires one occurrence of the three lines.
  - `spec.md` states that change E is not part of this change.
  - Ledger entry 0019 no longer claims the deletion.
- Ledger numbers: #1335 adds no entry, so 0019 stays free for this branch. It edits entry 0018, because its tier check lies inside the step list that 0018 records. The edits of this branch are recorded by patch 0019 and are reverted first, so entry 0018 needs no further note.
- The contract paragraph that P1-T4 added occurs once in each copy. #1335 changed no text about the baseline.
- Each contract source equals its bundle copy, and each copy holds the `## Final-Phase Self-Review Rows (Mandatory)` heading and the "Requirement test inventory." bullet.
