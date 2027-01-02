# Preflight fixes, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-23
Plan: .dev/active/1381-ux-boundary-heredoc-operand/remediation-plan.2027-01-02T09-05.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1381-ux-boundary-heredoc-operand/remediation-plan.2027-01-02T09-05.md
EXIT_CODE: 0
Output Summary: no substantive defect; two trivial statements were corrected in place. The correction was measured on a scratch candidate before any repository file was edited.

## Fixes

- [P1-T3] Size | wrong line count | The measured correction adds three code lines and three help lines, not one line. Six joins of adjacent short statements make room, and the candidate has 499 lines.
- Pre-Mortem, File size | wrong line count | "the added line replaces one" now reads "each added line replaces one".

## Measurement on the scratch candidate

- Planned rows: the 9 and 13 rows of [P1-T1] that fail before and the 4 rows of [P1-T2] that fail before have no such word, or no store recognition, with the uncorrected reader, and have it with the candidate. The 5 rows and the admitted row of [P1-T1] and the 1 row of [P1-T2] that pass before have the same result with both readers.
- Comparison, seed 1382: 9000 texts with a span and 6000 without one. 0 store paths are lost from the merge-base reader to the candidate outside the form that the plan reports apart. The uncorrected reader loses 2917 on the same texts.
- Form reported apart: 267 of 294 texts lose the path, with the uncorrected reader and with the candidate alike. It is the only class of lost path that the measurement found.
- Targets, records, and uncovered forms of the uncorrected reader and of the candidate are equal in all 15000 texts, and `Word` starts with the former words in each.

## Design check

Each requirement of the plan and of finding F6 has an implementing task and a test row or a stated measurement. No row was added to the inventory.
