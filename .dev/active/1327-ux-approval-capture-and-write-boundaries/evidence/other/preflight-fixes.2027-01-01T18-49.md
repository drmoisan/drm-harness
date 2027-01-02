# Preflight fix correction - remediation plan, cycle 1 (issue #1327)

Timestamp: 2027-01-01T18-49
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T18-12.md
Command: `poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` after the edit
EXIT_CODE: 0
Output Summary: Fix 1 of `preflight-fixes.2027-01-01T18-36.md` was replaced by a narrower wording before P1-T5 was implemented. The validator passed. No task, inventory row, or asserted outcome changed.

## Correction of Fix 1 - `### F1`, rules 2 and 3

- Defect in the earlier fix: it changed rule 3 so that the operand part of the operator pattern admits every character. Checked against the plan's own false-positive statement, that wording adds a denial the plan excludes: a quoted argument that starts with `>` and holds whitespace (for example a quoted message that begins with `>`) would be read as an operator with an operand. The plan states that a quoted `>` is never read as an operator beyond what the branch already does.
- Change: rule 3 is restored to its original text (the loop and its pattern are unchanged). Rule 2 now also states that one space is inserted directly after each live operator when the character after it is not whitespace, so the operator is a token of its own and its operand, quoted or not, is the next token. Only live operators, read from the masked text, are affected, so no quoted `>` gains a new reading.
- Effect on the asserted outcomes: none. The second case of R-002 passes under this wording, and the spaced spelling `echo fixture >"out/fixture file.txt"` is read the same way.
- Timing: the correction was made after P1-T4 and before any production edit of P1-T5. It is recorded here because it changes design prose of the plan after the preflight pass.
