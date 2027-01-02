# Fail-before run of the F7 and F8 rows (issue #1385, P1-T2)

Timestamp: 2027-01-02T13-15
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the five reader suites and the two enforce-ux-write-boundary.Tests.ps1 files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 2056 tests: 1958 passed, 98 failed. Each failed case is a new F7 or F8 row, or a PlainForms row moved for F8. Every admitted row and every unchanged row passes. Head 11ef08c16d585b4c04e0f2338015733cba964950 with the new rows in the working tree.

Named expected failures. Each reader-suite case fails once for `.claude/hooks` and once for `.codex/hooks`, and each decision case once for each runtime.

- `decides <Position> as true` (11 rows, 22 cases): a span before t in a cluster of cp; before t in a cluster of mv with an attached folder; as a whole short option of cp; as the name of a long option of cp; in the name of a long option of mv; in the option-like token after a separate -S of cp; before i in a cluster of sed; in the name of a long option of sed; between e and i in one token of sed; in an option-like token of sed after --; in an option-like script of sed -i after --.
- `states <Item> in the help block` (2 rows, 4 cases): the name rule of rule M; the old-form rule of rule M.
- `gives a record and the exact targets for <Form>` (25 rows, 50 cases): the 21 rows moved from `gives a record and no target for <Form>`, and the new rows a literal operand of rm after a span, a literal redirection operand beside a span, a span before t in a cluster of cp, and a span before i in a cluster of sed.
- `denies <Form> with a run before G4 with <Code>` (4 rows, 8 cases): a span before t in a cluster of cp, as the name of a long option of mv, and before i in a cluster of sed with the not-derivable code; the sed row with a production path with the production code.
- `denies <Form> <with and without a run> with UX_BOUNDARY_RECEIPT_STORE_WRITE` (3 rows, 2 states, 12 cases): cp cluster, mv long option, sed cluster.
- `denies a literal operand in a sibling worktree beside a span` (2 cases).

Rows that pass before the edit, as expected: the 7 rows that stay in `gives a record and no target for <Form>`, the 6 new not-counted positions, and the admitted rows, the two new ones for sed -n and sed -e included.
