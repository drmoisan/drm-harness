# Hidden-operand search (issue #1381, AC-5)

Timestamp: 2027-01-02T07-22
Command: sh-launched PowerShell run of SCRATCH/issue-1381-search.ps1 over .claude/hooks (each fixture text read once with Get-UxWriteBoundaryCommandTarget; no command text was run)
EXIT_CODE: 0
Output Summary: 48 fixture texts for the 15 rows of the research table were read once on the reader before any change. 14 hide an operand and are corrected in Phase 1, 14 are stated or existing limits, and 20 hide nothing. No hidden operand needs a design beyond the rules of the plan. There is no second search round.

"Hidden" means that the reader gives an exact or empty result, or a record without the store path, although the text holds the path or the write command. SPAN is a message heredoc between double quotes. PLACEHOLDER is the run of replaced characters. The named tests are in tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1. Every text is a synthetic fixture.

| Row | Form | Target | Record | Word | Hidden | Disposition |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | characters: a control character | none | rm/substitution | present | no | not hidden |
| 1 | comment | none | none | absent | no | not hidden |
| 1 | backslash-pair | /w/src/a b | none | absent | no | not hidden |
| 1 | parentheses: subshell | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 1 | parentheses: case pattern | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 2 | word: glob | none | rm/glob | absent | no | not hidden |
| 2 | word: ~user | none | rm/variable | absent | no | not hidden |
| 3 | single-quoted operand | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 3 | double-quoted operand | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 3 | quoted command word | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 3 | command word with empty quotes | /w/src/main/fixture.ts | none | absent | no | not hidden |
| 4 | quoted program text: awk | none | none | absent | yes | stated limit (a target that is not visible in the command text) |
| 4 | quoted program text: sed w | none | none | absent | yes | stated limit (sed without an in-place option) |
| 4 | quoted program text: eval | none | none | absent | yes | stated limit (a text that a shell runs, rule M) |
| 4 | a command that is not a prefix word: timeout | none | none | absent | yes | existing limit (a command that is not modelled) |
| 5 | dollar: operand | none | rm/variable | absent | no | not hidden |
| 5 | dollar: redirection operand | none | redirection/variable | absent | no | not hidden |
| 5 | dollar: command word | none | none | present | yes | stated limit (the value of a variable is not in the text) |
| 6 | <> with SPAN | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span after <>` |
| 6 | >& with SPAN | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span after >&` |
| 6 | &> with SPAN | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span after &>` |
| 6 | &>> with SPAN | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span after &>>` |
| 7 | < with SPAN | none | none | absent | no | not hidden |
| 7 | <<< with SPAN | none | none | absent | no | not hidden |
| 7 | <& with SPAN | none | none | absent | no | not hidden |
| 7 | heredoc body: bash | none | none; uncovered script-file | absent | yes | stated limit, reported as an uncovered form |
| 7 | heredoc body: cat piped into sh | none | none | absent | yes | existing limit (a script read from standard input) |
| 8 | H1: substitution as the operand | none | rm/substitution | absent | yes | corrected; `returns the store path as a word for <Form>`, row `a live substitution as the operand of rm` |
| 8 | H1: substitution before the operand | none | rm/substitution | absent | yes | corrected; `returns the store path as a word for <Form>`, row `a live substitution before the operand of rm` |
| 8 | H1: substitution as a redirection operand | none | redirection/substitution | absent | yes | corrected; `returns the store path as a word for <Form>`, row `a live substitution as a redirection operand` |
| 9 | H2 | /w/src/ma | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a live substitution attached to a redirection operand` |
| 10 | H3 | none | sudo/substitution | absent | yes | corrected; `returns the store path as a word for <Form>`, row `rm after a prefix word with an option that is not modelled` |
| 11 | SPAN as operand | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span as the operand of rm` |
| 11 | SPAN as redirection operand | /w/PLACEHOLDER | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span after >` |
| 11 | SPAN as the whole command word | none | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span that holds rm as the command word` |
| 12 | SPAN as part of a name | none | none | absent | yes | corrected; `gives a record and no target for <Form>`, row `a span as the first part of the command word` |
| 13 | SPAN as part of a store path | /p/.drm-harness/PLACEHOLDER | none | absent | yes | corrected during a run; `gives a record and no target for <Form>`, row `a span as a part of a store path`. Stated limit without a run: the path is not recognized as a store path |
| 14 | sed with SPAN(-i) | none | none | absent | yes | stated limit (a hidden option name, rule M) |
| 14 | sed with a live substitution | none | none | absent | yes | stated limit (the same hidden option name) |
| 14 | sed with a variable | none | none | absent | yes | stated limit (the same hidden option name) |
| 15 | X=SPAN; rm $X | none | rm/variable | absent | no | not hidden |
| 15 | for f in SPAN | none | rm/variable | absent | no | not hidden |
| 15 | cd SPAN && | none | rm/relative-after-cd | absent | no | not hidden |
| 15 | env -C SPAN | none | rm/relative-after-cd | absent | no | not hidden |
| 15 | bash -c SPAN | none | none; uncovered inline-program | absent | yes | stated limit (a text that a shell runs, rule M), reported as an uncovered form |
| 15 | xargs SPAN | none | none; uncovered xargs | absent | yes | stated limit, reported as an uncovered form |
| 15 | git SPAN subcommand | none | none | absent | yes | stated limit (a command that is not modelled; only the report of an uncovered form is lost, and that class is never denied) |
| 15 | npm SPAN subcommand | none | none | absent | yes | stated limit (a command that is not modelled; only the report of an uncovered form is lost, and that class is never denied) |
