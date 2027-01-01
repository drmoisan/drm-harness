# Preflight fixes of remediation cycle 2

Timestamp: 2027-01-01T16-47
Plan: `.dev/active/1337-parallel-task-and-model-trials/remediation-plan.2027-01-01T16-40.md`

Each fix changes task text or an inventory row. No task was added, removed, or reordered.

- P1-T1, Operands | ambiguous wording | The rule for the first `/` of a one-hyphen option now says that no `=` or `,` stands before that slash. Read literally, the earlier text accepted `-o<other>/a=b`, which the Design section and the current hook decline.
- P1-T1, Operands | ambiguous wording | The end of a `..` segment is now defined. Without the definition, `--exclude=..,b`, which the current hook declines, could be accepted.
- P1-T1, Words | missing test for an existing requirement | The comparison of words must use the exact characters. A probe showed that `-ceq` treats `-m` followed by U+200B as equal to `-m`, so the leg would skip the next operand, and Git would read it as a path.
- `## Requirement Test Inventory` | missing row | Row PF-201 names the test of these three cases, and the acceptance line of P1-T1 names the row.
