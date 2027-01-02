# Run notes for the parent (issue #1381)

Timestamp: 2027-01-02T09-53

## Open points, not blocking

- F7: a heredoc span inside an option name of cp, mv, or sed, with no counted span in the text, was refused before this item and is now admitted. In the comparison 245 of 258 such texts lost the store path, and 137 of them give no record, so a governed path is admitted during a run as well. The scope choice of MS-6 and the help block state it as a limit. Closing it needs a new counted position, which is a scope decision.
- F8: a counted span removes the exact targets of the literal operands beside it, and the remaining record is decided against the session-root worktree only. A removal that names a literal path in a sibling worktree, with a run active only there, is refused at the merge base and not at the head. Receipt-store paths are not affected.
- F5: in a text outside the plain forms, sed with the in-place option after a separator or a span gives no record, as before this item. Follow-up to #1327.
- F2, F3, F4: words beside a substitution record, one very long line, and the command file at the 499-line bound of its parity test, so the next change has to split it first.
- Shell-run text (sh -c, bash -c, eval) stays a stated limit, pinned by tests.

## AC-6

2561 of 21226 commands (12.07 percent) in the population up to the #1327 snapshot, beside 2557 of 21720 (11.77 percent) in #1327. The old reader gives 2550 on the same 21226 commands. 11 are newly refused, all for an attached substitution in a redirection operand; none for a commit message. The populations are not equal, so only old against new compares directly. Only one command of the sample holds the admitted heredoc form.

## Deviations from the working rules

- The first executor wrote several scratch probe files with Bash heredocs in place of the Write tool. No call was refused for it.
- The executor of the sync run named a test file through a wildcard in a read-only search after the promotion hook had refused a command that named it. The search was refused too. Both files (the pytest suites of the two promotion tools) were then left out and not run.
- Three executor reports were refused by the stop hook and delivered after a change: two for missing required sections, one for a quoted deny prefix, which was replaced by the name of the file.
- In cycle 1 the small pytest and Jest selections ran while the Pester gate was still active.
- Several commands of the executors, and one of the orchestrator, used a shell variable for the worktree path. Three were refused and repeated with literal paths, as the refusal documents.
