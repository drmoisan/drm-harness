# Preflight fixes (Issue #1381)

Timestamp: 2027-01-02T07-05
Plan: .dev/active/1381-ux-boundary-heredoc-operand/plan.2027-01-02T01-49.md

## Fixes

- Scope choice | false statement of confirmation | The heading and its first sentences state that the confirmation by the main session is still required and that [P1-T5] does not start without it.
- Scope choice | missing limit | "Always gives a record" is qualified to a text of plain forms. The limits name a hidden option name of a modelled command, and a split command name where no command word is read.
- P1-T5 | missing precondition | The Behavior bullet repeats the confirmation as a precondition.
- P1-T5 | missing test row | A `decides` row for `RM`, because the table lookup ignores letter case and a case-sensitive comparison would miss it.
- P1-T6 | missing statement for AC-2 | The task states that a text outside the plain forms, and a word after an option that is not modelled, go through rules Q and S as before and can give no record for a split name.
- P1-T7 | line budget | The task names the comment lines that can be replaced so that the command file stays at 499 lines without loss of help text.
- R-005 | wrong inventory text | The row carries the same qualification as the scope choice.
- Pre-Mortem, File size | incomplete figure | The bullet refers to the replacement named in [P1-T7] and states the measured size without it.

## Checks made in this pass

- The rows of [P1-T2] were read once with the pure reader functions of `.claude/hooks` and `.codex/hooks`, from a script file under SCRATCH. Every row stated to fail gives no record or no `Word`; every row stated to pass gives the stated result. Both copies gave the same output.
- A scratch candidate of [P1-T4] to [P1-T7] gave the expected result for every row and no difference in the 7761 generated rows of the probe table. No test suite was run and no repository code or test file was changed.
- Two further texts were read: a split command name after an ANSI-C string and after `sudo -s`. Both give no record before the change and with the candidate.
