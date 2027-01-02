# Preflight Fixes - Remediation Plan, Cycle 4 (Issue #1327)

Timestamp: 2027-01-02T01-59
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-02T00-30.md
Command: single-pass preflight; plan validation with the installed MCP validator (artifact type plan) and with the branch Python CLI (module scripts.dev_tools.validate_orchestration_artifacts, subcommand plan), before and after the fixes
EXIT_CODE: 0
Output Summary: Both validators pass on the edited plan. Seven trivial fixes were made in task text, plan prose, and the test inventory. No task was added, removed, or reordered. Two substantive defects were returned to the planner and are not fixed here.

## Fixes

1. P2-T1 | unsatisfiable acceptance wording | The acceptance required every new case that names a finding to fail. Several new rows assert results that hold today (the row `a body with a parenthesized pattern and two arms` of R-003, the `returns no body for <Form>` row of R-004, the `keeps the text of <Form>` rows of R-005). The acceptance now names the rows that fail (corrected results of F16 to F19 and the cases that read the new outputs or functions), the rows that pass, and records the row of R-008 as observed. The fail-before requirement per finding is unchanged.
2. P2-T1 | evidence heading | The fail-before artifact headings gain F19, because R-006 is an F19 row.
3. P2-T2 | unsatisfiable acceptance wording | The acceptance required each stated case of F16, F17, F18, and rule U to fail. The comparison rows of R-017 to R-019 and the rows of R-021 state results that the inputs list as correct today. The acceptance now requires the two aggregate table cases and the updated stated row of `PT` to fail, the rows that are correct today to pass, every other new named case to be recorded as observed, and at least one failing case under each of F16, F17, and F18.
4. P2-T3 (and P2-T4, which refers to it) | unsatisfiable acceptance wording | The acceptance required every new row that expects a denial to fail. The inputs record that a heredoc with a backslash in its delimiter is read fail closed today, so a row of R-024 can be denied before the change. The acceptance now requires the rows of R-022 and R-025 to fail, the rows of R-023 to pass, and each row of R-024 to be recorded as observed.
5. `### Existing tests that assert the changed behavior` | test disposition | The tree holds three `hook-dependency-failure` suites, two of which name the boundary hook; the plan now names those two by path. `tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1` names `enforce-ux-write-boundary.ps1`, which P1-T2 edits, and was not listed; it is added as unchanged, with the reason.
6. `### Refusal-rate measurement (R-C)` | determinism | The transcripts grow between the before step and the after step. The plan now states that the after step classifies only the commands whose hash the before step recorded, so both files report the same `COMMANDS:` count.
7. `## Requirement Test Inventory` | missing rows | PF-001 (the F17 comparison rows of the inputs that R-018 does not name) and PF-002 (the F18 comparison row with a line feed escape and no escaped apostrophe) are added, owned by P2-T2 and P2-T5, in the existing `GT` case `returns the stated result for <Form>`.

## Substantive defects returned (not fixed)

- Rule U and the parser entry: an unresolvable text returns no target, and the entry files give an unresolvable record no path, so a literal or `~/` receipt-store operand in such a text is not denied when no run is active. For texts that are read exactly today this is a regression against AC-38.
- Rule G: the derivation does not state whether the slot of an `expansion` or `arithmetic` frame is a text slot for an `inside` row.

## Search record for the test-disposition check

SearchScope: tests/, extensions/drm-harness/test, extensions/drm-harness/src, packages, scripts, config (tracked files of the worktree)
SearchPatterns: ux-write-boundary-command, enforce-ux-write-boundary, ConvertTo-UxWriteBoundaryCommandText, Get-UxWriteBoundaryCommandTarget
SearchResult: the suites the plan names, plus tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1 (fix 5) and config/harness-parity-matrix.json (hook registration records only; no twin file is listed there)
