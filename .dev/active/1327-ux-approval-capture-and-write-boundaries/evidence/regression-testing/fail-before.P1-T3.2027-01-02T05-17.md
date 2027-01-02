# Fail-before evidence, P1-T3 (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-17
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the selection ran against the unchanged reader; 261 cases passed and 54 failed, read from the shard logs of this run (a failing selection writes no merged report). 54 distinct case names failed; a name that failed on both copies is marked (2). Every failing case is expected to fail before P2-T2 and is listed below. The case texts are synthetic fixtures.

## Acceptance checks

- The ten rows moved from `AC-35 <Outcome> <Command> on a <PathKind> path` to `AC-36 denies <Kind>` fail: nine are denied by the unchanged reader with `UX_BOUNDARY_PRODUCTION_BEFORE_G4`, which the harness of the `AC-36` case permits (G4 approved; exit 0 and empty stderr in the Codex deny form), and `touch in a quoted substitution` on an other path gives no output.
- The new rows of F16, F17, and F18 fail with no output.
- Every `gives no output during a run for cat of a production path after <Fragment>` row, both rows behind a variable as the command word, the row of PF-004, every `gives no output with no run` row, and every existing `AC-38` row pass before the change.
- New rows that pass before the change: `denies rm of the fixture store after <Fragment>` for the fragments that the unchanged reader reads exactly or fail closed with its operand, the `AC-38` rows for the U+0001 word and for the two continued-line texts, and `denies rm on a production path after heredoc-backslash-delimiter during a run`. Each is listed as failing above when it fails.
- The format check and the analyzer with the repository settings report 0 drift and 0 findings on the changed test file.

## F16

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after a quoted body that holds the word case (1)
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm of the store folder after a quoted body that holds the word case under the fixture store with no run (1)

## F17

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies touch in a substitution inside a parameter expansion (1)

## F18

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after an ANSI-C string with an escaped apostrophe (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after ansi-c-string during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after ansi-c-string with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after ansi-c-string with a run (1)

## design

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after a line continuation (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies touch in a quoted substitution value (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies mkdir before cd in a quoted substitution (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm in a quoted argument (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies tee in a quoted backtick body (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a redirection in a nested quoted substitution (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies touch in an expanded heredoc body (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after a subscript assignment (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm behind sudo with backslashes before both names (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies touch in a quoted substitution (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after a hash that follows an escaped blank (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm behind a variable as the command word (1)
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm after a subscript assignment with a blank in the subscript (1)
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm, a quoted substitution, and a store path under the fixture store with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm of the store folder behind a variable as the command word under the fixture store with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm of the store folder behind a variable as the command word under the fixture store with a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after locale-string during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after backtick-substitution during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after arithmetic-expansion during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after arithmetic-brackets during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after default-expansion during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after quoted-substitution during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after line-continuation during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after hash-in-word during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after hash-after-escaped-blank during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after control-character during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after carriage-return during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after live-no-break-space during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after case-statement during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after extended-glob during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after process-substitution during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after brace-group during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after unterminated-double-quote during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after live-escaped-quote during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after quoted-escaped-quote during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after backslash-before-letter during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after escaped-blank-at-word-end during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after subscript-after-name during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm on a production path after regex-test during a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after hash-after-escaped-blank with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after hash-after-escaped-blank with a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after heredoc-backslash-delimiter with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after heredoc-backslash-delimiter with a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after unterminated-double-quote with no run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of the fixture store after unterminated-double-quote with a run (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of a quoted absolute store path in an unresolvable text when the fixture profile path holds a blank (1)
- enforce-ux-write-boundary.ps1 (Codex): texts outside the plain forms of the Bash reader.denies rm of a ~/ store path in an unresolvable text when the fixture profile path holds a blank (1)
