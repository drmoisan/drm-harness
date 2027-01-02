# Acceptance criteria status after remediation cycle 3 (issue #1327, [P3-T2])

Timestamp: 2027-01-01T23-46
Command: read of the two condition lines (`grep -c` of `DIFFERING_ROWS: 0` in `evidence/other/probe-table.2027-01-01T23-28.md` and of `UNSTATED_CHANGES: 0` in `evidence/other/appendix-b-recheck.2027-01-01T23-28.md`, the greatest file of each name); read of `artifacts/pester/pester-junit.xml` of the P2-T9 remediation gate run (commit 761d3d1fb) for the cases of rows R-001 to R-028; checkbox count of `spec.md` and `user-story.md`; `git diff` of the two files
EXIT_CODE: 0
Output Summary: both conditions hold, so AC-35 of `spec.md` and the user-story criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" are checked, with no text change (the diff of the two files is the checkbox state of those two lines only). Both had been left unchecked by the third review for findings F12, F13, and F14. Every case that the two check-offs rest on passed in the P2-T9 run (5562 tests, 0 failures). `spec.md`: 86 criteria, 82 checked, 4 unchecked (AC-59 to AC-62, pending integration CI). `user-story.md`: 23 criteria, 22 checked, 1 unchecked (the last criterion, pending integration CI).

## Conditions

| Condition | Artifact | Line | Holds |
| --- | --- | --- | --- |
| No probe row differs from its derived result | `evidence/other/probe-table.2027-01-01T23-28.md` (2448 rows, both copies, the tree of commit 761d3d1fb) | `DIFFERING_ROWS: 0` | yes |
| No APPENDIX-B text changed outside the plan's list | `evidence/other/appendix-b-recheck.2027-01-01T23-28.md` (244 texts, 20 changed, each stated) | `UNSTATED_CHANGES: 0` | yes |

`PT` is `ux-write-boundary-command.ProbeTable.Tests.ps1`, `ST` is `ux-write-boundary-command-scan.Tests.ps1`, `CMD` is `ux-write-boundary-command.Tests.ps1`, all under `tests/scripts/claude-hooks`; `CT` and `XT` are the Claude and the Codex `enforce-ux-write-boundary.Targets.Tests.ps1` suites. Counts are cases in the JUnit file of the P2-T9 run; `PT`, `ST`, and `CMD` run each case once per hook copy.

## Check-off 1: AC-35 (`spec.md`)

| Position of the plan's table `Input positions and dispositions` | Disposition | Inventory rows | Passing cases in the P2-T9 run |
| --- | --- | --- | --- |
| Unquoted `$( )`, `<( )`, `>( )` | reads exactly (unchanged) | R-002, R-003, R-022 | `PT` `has no differing row in the generated probe table` (2 cases, 2448 rows each) and `gives the derived result for probe row <Id>` (522 cases with the two below); every existing row of `CMD`, unedited |
| Unquoted backtick body | a redirection reads exactly; a command word is fail-closed (unchanged) | R-002, R-022 | `PT` table rows of the backtick wrappers; `PT` `returns the stated result for <Form>` (an unquoted backtick body that holds rm) |
| Double-quoted `$( )` and backtick, as a value, an argument, a here-string word, a redirection operand, or an argument of a modelled command; nested | reads exactly | R-002, R-003, R-009, R-012, R-013, R-017, R-023, R-024 | `PT` table and row cases; `ST` `returns the body of <Form>` (30), `blanks the interior of a quoted body and keeps line feeds`; `CT`, `XT` `AC-35 <Outcome> <Command> on a <PathKind> path` (the new rows of R-023 and R-024, within 139 passing `AC-35` cases) |
| `$( )` and backtick in an expanded heredoc body | reads exactly | R-010, R-021 | `ST` `returns the body of <Form>` and `returns no body for <Form>` (16); `PT` `returns the stated result for <Form>` (an expanded heredoc body that holds a touch substitution) |
| Body whose closer is not found | fail-closed | R-014, R-018 | `ST` `marks the body of <Form> as not terminated` (8); `PT` stated row (a quoted body with the word case and no esac before rm) |
| Text after a comment that holds a quote character | reads exactly | R-007, R-008, R-021 | `ST` `blanks <Form> and keeps the text length` and `keeps <Form> that is not a comment`; `PT` stated row (rm before a trailing comment); `CT`, `XT` the row with rm on the line after a comment that holds an apostrophe |
| Text that an unterminated heredoc hides | fail-closed | R-019 | `PT` row cases of the group `Scanner state before a later command` with `touch`; `ST` hidden heredoc text cases |
| `>&` before a substitution | unresolvable redirection record | R-005, R-015, R-026 | `PT` stated rows (3 forms); `ST` `replaces the ampersand of a descriptor-join operator before <Form>` (6) and `keeps the ampersand of <Form>`; `CT`, `XT` `AC-36 denies <Kind>` (24) |
| Single-quoted text, `\$(`, a heredoc body with a quoted delimiter, a comment | no record | R-004, R-011, R-024 | `PT` stated rows (a read-only quoted body, a revision lookup, a message heredoc that names a write command); `ST` `returns no body for <Form>`; `CT`, `XT` the `gives no output for` rows of R-024 |
| An operand with an escaped blank (F12) | one operand | R-006, R-016, R-025 | `PT` stated rows (4 forms); `ST` `returns the tokens of <Form> as before the split` (8) and the unit-token cases; `CT`, `XT` `AC-35 denies <Form> under a file-name pattern` (rm with an escaped space in the file name) |
| The command list of the table follows the parser | n/a | R-001 | `PT` `covers every modelled command of the parser` (2) |
| `-Segment` alone | no lexical pass, fail-closed result kept | R-020 | `CMD` `fails closed for a record without scan text` and `tolerates a null segment list and a null record` (2 each), unedited |

## Check-off 2: the user-story criterion on covered tools and a target that cannot be derived

| Part of the criterion | Inventory rows | Passing cases in the P2-T9 run |
| --- | --- | --- |
| Bash write commands with a visible target are covered | R-001 to R-003, R-006, R-017, R-021, R-023, R-025, R-027 | the cases listed for AC-35; `CT`, `XT` `AC-38 denies <Tool> under the fixture store <StateCase>` (Bash with rm in a quoted substitution, with no run; within 26 passing cases) |
| A target that cannot be derived on a modelled write command is denied while a run is active | R-005, R-014, R-018, R-022, R-026 | `PT` stated rows of R-005, R-018, and R-022; `CT`, `XT` `AC-36 denies <Kind>` (the descriptor-join operator before a substitution; a relative operand after a cd inside a quoted substitution; rm after a comment line) |
| An uncovered form is still reported and not denied | R-028 | `PT` stated row (a package script in a quoted substitution: one uncovered record, no target) |
| Read-only commands and message heredocs give no record | R-004, R-024 | `PT` stated rows and the 8 read-only commands of the table (1152 rows per copy with no record expected); `CT`, `XT` `gives no output for` rows |
| File tools of both runtimes | rows of the first execution | unchanged cases of both entry suites, which passed in the same run |

## Known limits that the check-offs do not cover

- The operand text in the denial reason keeps the blank form of a quoted body in two cases (two tokens of one command with the same blank form; an operand that is a part of a token). The decision is not affected. See `evidence/other/appendix-b-recheck.2027-01-01T23-28.md`.
- The uncovered classes and the DD-9 and DD-12 limits stated in the help blocks of the parser file and the scan file are unchanged by this cycle.
- The probe table holds 72 wrappers and 17 commands. It is evidence for the positions of the plan's table, not a proof for every Bash text.

## Criteria left unchecked

- `spec.md`: AC-59, AC-60, AC-61, AC-62 (pending integration CI).
- `user-story.md`: the last criterion, on the Linux hook-suite job and the Windows shard jobs (pending integration CI).

## Counts

| File | Total | Checked | Unchecked |
| --- | --- | --- | --- |
| `spec.md` | 86 | 82 | 4 |
| `user-story.md` | 23 | 22 | 1 |
