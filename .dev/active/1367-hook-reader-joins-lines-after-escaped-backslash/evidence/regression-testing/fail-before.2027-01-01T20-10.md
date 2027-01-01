Timestamp: 2027-01-01T20-10
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1 tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Run before any production edit, against the unfixed reader in both runtimes: 1101 passed, 428 failed, 0 skipped.
- Every row of every [expect-fail] ID failed: LC-02, LC-03, LC-05, LC-06, LC-09, LC-10, LC-12, LC-13, LC-16, LC-18, GC-01, GC-04, GC-05, GC-07.
- Every row of every control ID passed: LC-01, LC-04, LC-07, LC-08, LC-11, LC-14, LC-15, LC-17, GC-02, GC-03, GC-06, GC-08, GC-09, GC-10, and the three baseline mock interception probes (four rows).
- Each of the 428 failure messages is an assertion message that starts with "Expected"; none is a load or mock error.
- Tested files: the copies in the item worktree. The shard logs and results are under its artifacts/pester/parallel/.

## Titles and row counts

Read from the two shard JUnit files. The part of a row title after ": " is the case name and is counted, not listed.

| Describe, context, and title | Passed | Failed |
|---|---|---|
| epic merge gate with its direct and review helpers, claude copy.direct merge.GC-02 finds one direct merge with a continuation inside it | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.direct merge.GC-03 finds no direct merge in an ungoverned command after an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.direct merge.GC-04 finds one direct merge after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-06 recognizes a continued governed command after a comment that holds an apostrophe | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-06 recognizes a continued governed command after a heredoc body that holds an apostrophe | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.merge command scope.GC-08 recognizes the governed command after a heredoc that ends in an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.review binding.GC-05 binds no number that stands on the line after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, claude copy.review binding.GC-09 binds no number of an ungoverned command | 1 | 0 |
| epic merge gate with its direct and review helpers, claude copy.review binding.GC-09 binds the number of a continued merge | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.direct merge.GC-02 finds one direct merge with a continuation inside it | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.direct merge.GC-03 finds no direct merge in an ungoverned command after an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.direct merge.GC-04 finds one direct merge after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-06 recognizes a continued governed command after a comment that holds an apostrophe | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-06 recognizes a continued governed command after a heredoc body that holds an apostrophe | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.merge command scope.GC-08 recognizes the governed command after a heredoc that ends in an escaped backslash | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.review binding.GC-05 binds no number that stands on the line after an escaped backslash | 0 | 1 |
| epic merge gate with its direct and review helpers, codex copy.review binding.GC-09 binds no number of an ungoverned command | 1 | 0 |
| epic merge gate with its direct and review helpers, codex copy.review binding.GC-09 binds the number of a continued merge | 1 | 0 |
| epic worktree-removal gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| epic worktree-removal gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| epic worktree-removal gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| epic worktree-removal gate, claude copy.baseline mock interception probe | 1 | 0 |
| epic worktree-removal gate, codex copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| epic worktree-removal gate, codex copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| epic worktree-removal gate, codex copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| epic worktree-removal gate, codex copy.baseline mock interception probe | 1 | 0 |
| parallel worktree-removal gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| parallel worktree-removal gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| parallel worktree-removal gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| pr-author skill gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| pr-author skill gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| pr-author skill gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| pr-author skill gate, claude copy.baseline mock interception probe | 1 | 0 |
| pre-implementation gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| pre-implementation gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| pre-implementation gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| pre-implementation gate, codex copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| pre-implementation gate, codex copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| pre-implementation gate, codex copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| promotion gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| promotion gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| promotion gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| promotion gate, codex copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| promotion gate, codex copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| promotion gate, codex copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| test-execution gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| test-execution gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| test-execution gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| test-execution gate, claude copy.GC-07 recognizes the second statement of a single-quoted PowerShell payload | 0 | 1 |
| test-execution gate, codex copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| test-execution gate, codex copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| test-execution gate, codex copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| test-execution gate, codex copy.GC-07 recognizes the second statement of a single-quoted PowerShell payload | 0 | 1 |
| worktree Poetry gate, claude copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| worktree Poetry gate, claude copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| worktree Poetry gate, claude copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| worktree Poetry gate, claude copy.GC-07 recognizes the second statement of a single-quoted PowerShell payload | 0 | 1 |
| worktree Poetry gate, claude copy.GC-10 recognizes a continued command in a double-quoted PowerShell payload | 1 | 0 |
| worktree Poetry gate, codex copy.GC-01 recognizes the governed command after an escaped backslash | 0 | 1 |
| worktree Poetry gate, codex copy.GC-02 recognizes the governed command with a continuation inside it | 1 | 0 |
| worktree Poetry gate, codex copy.GC-03 does not recognize an ungoverned command after an escaped backslash | 1 | 0 |
| worktree Poetry gate, codex copy.GC-07 recognizes the second statement of a single-quoted PowerShell payload | 0 | 1 |
| worktree Poetry gate, codex copy.GC-10 recognizes a continued command in a double-quoted PowerShell payload | 1 | 0 |
| hook-command-payload line continuation, claude copy.R1 parity outside single quotes.LC-01 joins an odd unquoted run | 4 | 0 |
| hook-command-payload line continuation, claude copy.R1 parity outside single quotes.LC-02 returns an even unquoted run unchanged | 0 | 4 |
| hook-command-payload line continuation, claude copy.R1 parity outside single quotes.LC-03 reports the line after an even unquoted run as its own record | 0 | 4 |
| hook-command-payload line continuation, claude copy.R1 parity outside single quotes.LC-04 joins an odd run inside double quotes | 4 | 0 |
| hook-command-payload line continuation, claude copy.R1 parity outside single quotes.LC-05 returns an even run inside double quotes unchanged | 0 | 4 |
| hook-command-payload line continuation, claude copy.R2 closed single-quoted spans.LC-06 returns a closed single-quoted span unchanged | 0 | 16 |
| hook-command-payload line continuation, claude copy.R2 closed single-quoted spans.LC-07 joins an odd run where a single quote opens no span | 12 | 0 |
| hook-command-payload line continuation, claude copy.R2 closed single-quoted spans.LC-10 keeps a single-quoted span unchanged when a hash is only inside a word | 0 | 16 |
| hook-command-payload line continuation, claude copy.R2 closed single-quoted spans.LC-13 keeps a closed single-quoted span unchanged before an unclosed quote | 0 | 16 |
| hook-command-payload line continuation, claude copy.R3 fallback to parity.LC-08 joins an odd run under a fallback trigger | 128 | 0 |
| hook-command-payload line continuation, claude copy.R3 fallback to parity.LC-09 returns an even run unchanged under a fallback trigger | 0 | 128 |
| hook-command-payload line continuation, claude copy.R3 fallback to parity.LC-11 joins an odd run after an unclosed quote | 12 | 0 |
| hook-command-payload line continuation, claude copy.R3 fallback to parity.LC-12 returns an even run unchanged after an unclosed quote | 0 | 12 |
| hook-command-payload line continuation, claude copy.R3 fallback to parity.LC-16 reads a quoted-delimiter heredoc that ends in an escaped backslash as terminated | 0 | 1 |
| hook-command-payload line continuation, claude copy.invariants.LC-14 returns the same text when applied to its own output | 356 | 0 |
| hook-command-payload line continuation, claude copy.invariants.LC-15 returns the literal expected text | 9 | 0 |
| hook-command-payload line continuation, claude copy.nested single-quoted shell payloads.LC-17 joins a one-backslash continuation when the payload is expanded | 2 | 0 |
| hook-command-payload line continuation, claude copy.nested single-quoted shell payloads.LC-18 reports the line after a two-backslash run in the payload as its own record | 0 | 2 |
| hook-command-payload line continuation, codex copy.R1 parity outside single quotes.LC-01 joins an odd unquoted run | 4 | 0 |
| hook-command-payload line continuation, codex copy.R1 parity outside single quotes.LC-02 returns an even unquoted run unchanged | 0 | 4 |
| hook-command-payload line continuation, codex copy.R1 parity outside single quotes.LC-03 reports the line after an even unquoted run as its own record | 0 | 4 |
| hook-command-payload line continuation, codex copy.R1 parity outside single quotes.LC-04 joins an odd run inside double quotes | 4 | 0 |
| hook-command-payload line continuation, codex copy.R1 parity outside single quotes.LC-05 returns an even run inside double quotes unchanged | 0 | 4 |
| hook-command-payload line continuation, codex copy.R2 closed single-quoted spans.LC-06 returns a closed single-quoted span unchanged | 0 | 16 |
| hook-command-payload line continuation, codex copy.R2 closed single-quoted spans.LC-07 joins an odd run where a single quote opens no span | 12 | 0 |
| hook-command-payload line continuation, codex copy.R2 closed single-quoted spans.LC-10 keeps a single-quoted span unchanged when a hash is only inside a word | 0 | 16 |
| hook-command-payload line continuation, codex copy.R2 closed single-quoted spans.LC-13 keeps a closed single-quoted span unchanged before an unclosed quote | 0 | 16 |
| hook-command-payload line continuation, codex copy.R3 fallback to parity.LC-08 joins an odd run under a fallback trigger | 128 | 0 |
| hook-command-payload line continuation, codex copy.R3 fallback to parity.LC-09 returns an even run unchanged under a fallback trigger | 0 | 128 |
| hook-command-payload line continuation, codex copy.R3 fallback to parity.LC-11 joins an odd run after an unclosed quote | 12 | 0 |
| hook-command-payload line continuation, codex copy.R3 fallback to parity.LC-12 returns an even run unchanged after an unclosed quote | 0 | 12 |
| hook-command-payload line continuation, codex copy.R3 fallback to parity.LC-16 reads a quoted-delimiter heredoc that ends in an escaped backslash as terminated | 0 | 1 |
| hook-command-payload line continuation, codex copy.invariants.LC-14 returns the same text when applied to its own output | 356 | 0 |
| hook-command-payload line continuation, codex copy.invariants.LC-15 returns the literal expected text | 9 | 0 |
| hook-command-payload line continuation, codex copy.nested single-quoted shell payloads.LC-17 joins a one-backslash continuation when the payload is expanded | 2 | 0 |
| hook-command-payload line continuation, codex copy.nested single-quoted shell payloads.LC-18 reports the line after a two-backslash run in the payload as its own record | 0 | 2 |
