# Preflight fixes - remediation plan, cycle 1 (issue #1327)

Timestamp: 2027-01-01T18-36
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T18-12.md
Command: single-pass preflight; `poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` after the edits; a read-only probe of `Get-UxWriteBoundaryCommandTarget` at the branch head for every command text of rows R-001 to R-026
EXIT_CODE: 0
Output Summary: the validator passed before and after the edits. Two trivial defects were fixed in place. No task was added, removed, or reordered. The probe confirmed every fail-before and pass-today prediction of P1-T1 to P1-T4.

## Fix 1 - `### F1`, rule 3 (acceptance condition that the stated design could not meet)

- Defect: rule 3 stated that the existing redirection loop is unchanged. The operator pattern of that loop accepts only non-whitespace characters as the attached operand. The second case of row R-002 (`echo fixture>"out/fixture file.txt"`) produces the operator token with an operand that holds a space, which the unchanged pattern does not match, so the case could not pass after P1-T5. The probe shows the spaced spelling `echo fixture >"out/fixture file.txt"` returns no target at the branch head for the same reason.
- Change: rule 3 now states one change to the loop: the operand part of the operator pattern admits every character. The asserted outcome of R-002 is unchanged.
- Class: unsatisfiable acceptance condition whose correction keeps what is asserted.

## Fix 2 - `## Requirement Test Inventory`, row PF-001 (missing test that an existing task can own)

- Defect: the inputs file asks, for F2, for governed and ungoverned operands. The inventory had a governed row for a modelled command behind a prefix option (R-023) and no ungoverned row for that form.
- Change: added row PF-001 (`env -u FIXTURE_NAME touch docs/fixture.md` gives no output, in the `AC-35` table of both target suites), owned by P1-T3 and P1-T4, and named PF-001 in the text of both tasks. The row passes before and after the correction.
- Class: missing test, owned by an existing task.

## Design check

Requirements listed from `remediation-inputs.2027-01-01T18-12.md` before the inventory was read: F1 (attached `>` and `>>`, the quote rule, `>&` kept, spaced forms kept, notes updated, three byte copies, parser rows for a governed operand, an ungoverned operand, a descriptor prefix, and a quoted argument, one AC-35 row per form on both runtimes); F2 (options and option values skipped, an unknown option before a modelled command, the directory options of `env`, rows for each prefix word with and without options, governed and ungoverned operands, and an unknown option); the two check-offs; the inventory rows; the verification commands; and the Do Not Do list. Each maps to a task and a named test of R-001 to R-028 or PF-001. No requirement is without a task.
