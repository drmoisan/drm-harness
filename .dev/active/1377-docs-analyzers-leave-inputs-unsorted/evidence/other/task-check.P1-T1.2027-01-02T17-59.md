# Task check P1-T1 [expect-fail] (issue #1377)

Timestamp: 2027-01-02T17-57
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the eight test files of Phase 1>`
EXIT_CODE: 1
ExpectedExitCode: 1

Changed files:
- `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1`

Selection: the changed test files. Rule: the task changes only tests, so the changed files are the selection. The edits of P1-T1 to P1-T5 touch different files, so one run checked the five tasks together.

| Step | EXIT_CODE | Result |
| --- | --- | --- |
| `Invoke-PoshQCFormat` | 0 | 0 files rewritten |
| `Invoke-PoshQCAnalyze` | 0 | 0 findings |
| `pester` selection | 1 | 210 tests in 8 files: 196 passed, 14 failed, 0 skipped; 7 of the failures belong to this task |

Output Summary: each new case fails for the stated reason, and every existing case passes. The command `Get-DocsOrdinalSortedItem` does not exist. The count case received the message for a missing command and not `DOCS_IDENTITY_INPUT_INVALID: Key`. The file has 496 lines.

Expected failures of this task:
- keeps each item with its key in ordinal case order without changing its inputs
- keeps the input order of items with equal keys
- returns an array for an empty collection
- returns an array for one item
- returns an array for a null item
- returns an array for an empty key
- throws when the item and key counts differ
