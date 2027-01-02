# Reader comparison, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-29
Command: sh SCRATCH/issue-1381-c2-run.sh 1381 9000 6000 (a generator, one process per reader, and a comparison; no generated command was executed)
EXIT_CODE: 0
Output Summary: 15000 synthetic texts, 9000 with a span and 6000 without one. Outside the form reported apart, 0 texts lose a store path of the merge-base reader with the corrected reader; the uncorrected reader loses 2937 of them. The form reported apart loses 245 of 258 texts with both readers of this branch. Targets, records, and uncovered forms of the uncorrected and the corrected reader are equal in all 15000 texts.

Seed: 1381. An earlier run with seed 1382 over 15000 further texts, made in preflight with a scratch candidate of the same reading rules, gave 0 lost paths outside the form reported apart, 2917 with the uncorrected reader, and 267 of 294 in that form.

## Readers

- Merge base: the reader files at the merge base of origin/epic/ux-gated-workflow-integration and HEAD, which holds no change of issue #1381.
- Uncorrected: the reader files before the edit of [P1-T3].
- Corrected: the reader files after that edit, compared byte by byte with the files of the worktree.
- Recognition: Get-UxWriteBoundaryEntryTarget returns a path that is the store root or lies under it. The entry and policy files are the same for the three readers, because this branch does not change them.

## Dimensions

- Commands: rm, mv, cp, tee, touch, mkdir, and sed with four in-place spellings and without one, and six script spellings; echo and cat with redirections; each name also with a folder, in quotes, and as a quoted path with a blank.
- Redirection operators: >, >>, 1>, 2>, 2>>, >&, &>, &>>, <>, 3<>, each with and without a blank before the path.
- Option spellings of cp and mv: -tX, -t X, -ftX, -rt X, -t=X, --target-directory=X, --target-directory X, --target=X, --t=X, the whole option in quotes, and a partly quoted option name.
- Path forms: plain, dot segments, backslashes, and a folder name, removed again by a dot segment, that holds a blank, a tab, a line feed, a semicolon, an ampersand, a pipe, <, >, each parenthesis, an apostrophe, a double quote, a hash, =, %, a tilde, a backslash, a non-ASCII letter, or several of them. Names with $, a bracket, a brace, *, or ? were generated also; they are no target at the merge base.
- Spelling: absolute, ~/, and relative; unquoted, single-quoted, double-quoted, with backslash-blank pairs, and as two adjacent quoted parts.
- Hidden words: one or two spans or live substitutions in any order with the path, as an operand, a part of an operand, a redirection operand, an option value, or a here-string, and directly after a store folder.
- Around the command: 21 forms of prefix words with and without a directory option, reserved words, and assignments, 9 kinds of earlier text (with a commit, a comment, a heredoc, a pipe, and a cd), 9 kinds of later text, a subshell, and a substitution body.
- A quarter of the texts are free sequences of these pieces in any order.
- Profile paths: plain, with a blank, and with an apostrophe.

## Store recognition, texts outside the form reported apart

| Texts | Count | Merge base | Uncorrected | Corrected | Lost, uncorrected | Lost, corrected |
| --- | --- | --- | --- | --- | --- | --- |
| With a span | 8742 | 6315 | 3948 | 6857 | 2831 | 0 |
| With a live substitution | 4040 | 2154 | 2523 | 2707 | 106 | 0 |
| With neither | 1960 | 1419 | 1455 | 1468 | 0 | 0 |

An unresolvable record is present in each text that the uncorrected reader loses here. Losses of the uncorrected reader by class, which are the control of the comparison:

| Class | Quoted or special path | Plain path |
| --- | --- | --- |
| Operand | 951 | 83 |
| Redirection operand | 864 | 82 |
| Value attached to an option | 322 | 75 |
| Separate option value | 163 | 17 |
| Free sequence | 216 | not split |
| Option letter in a span, beside a counted span | 139 | 25 |

## Lost paths outside the property

One class was found: a span inside an option name of cp, mv, or sed with no counted span in the text. The generator marks such a text when it builds it. 245 of 258 texts lose the path, 175 with a quoted or special path and 70 with a plain one, with the uncorrected and the corrected reader alike. Shapes, with x for the span:

- cp and mv with two further operands, and a cluster that ends in t with an attached or a separate store folder, where one letter of the cluster is x: the merge base read the folder, this branch reads the last operand for cp and the operands for mv.
- sed with a cluster that holds i beside x: the merge base read the in-place option, this branch does not, so the call gives no target.
- sed -i with a cluster of x and e with an attached script: the merge base read the operand as a file, this branch reads it as the script.

In 137 of the 15000 texts the merge base has a target or a record and this branch gives neither; all of them are of this class. Such a command is therefore also admitted for a governed path during a run. No other text of the comparison lost its output, and no exact target of the merge base is absent from a result without a record outside this class.

## Uncorrected against corrected, all 15000 texts

- Targets, records, and uncovered forms: 0 differences.
- Word: in each text it starts with the former words in their order, and no word is repeated. It gained a word in 8480 texts.
- Store recognition: 0 texts lose it. 169 texts gain it although the merge base had none. Each of them has a record and holds the store path in an option or an operand; this is the side effect that the help text states.

Texts without a span: 247 of 6000 have other targets or records than at the merge base. They come from the corrections of H1, H2, and H3 and are equal with the uncorrected and the corrected reader.

## Scratch files

The generator, the reader script, the comparison script, the reader files of the three versions, the texts, and the outputs in SCRATCH were deleted after this record was written.
