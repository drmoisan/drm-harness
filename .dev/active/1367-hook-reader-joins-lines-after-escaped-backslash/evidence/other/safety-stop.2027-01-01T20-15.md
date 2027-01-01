Timestamp: 2027-01-01T20-15
Command: python3 SCRATCH/issue-1367-delim.py; sh SCRATCH/issue-1367-probe-fuzz.sh; sh SCRATCH/issue-1367-probe-ansi.sh (gate decision functions called on the unfixed reader and on the reference form of the plan; no governed command was run)
EXIT_CODE: 0
Output Summary: The reference form loosens one correct denial, in the worktree Poetry gate, in both runtimes. Execution stopped before P1-T4. No production file was changed.

`BS` is one backslash and `LF` a line feed.

## The correct denial that would be lost

| Text | dash and bash | Gate today | Gate with the reference form |
|---|---|---|---|
| `poetry install <<'EOF' BS BS LF x LF EOF BS` (no blank before the run) | run the install | deny | allow |
| `poetry install <<EOF BS BS LF x LF EOF BS` (no blank before the run) | run the install | deny | allow |

- The shell reading was measured with `echo RAN` in place of the Poetry command: both shells print RAN and then run the line after the terminator.
- The denial is correct: the command installs into a VIRTUAL_ENV outside the project.
- Cause: a shell removes one backslash of the delimiter word, so the delimiter is `EOF BS`. The scanner keeps both, finds no terminator, and marks the record Unbalanced. `Get-WorktreePoetryMutatingInvocation` skips an Unbalanced record, so the gate allows. Today the run is joined, the delimiter keeps one backslash, and the terminator matches.
- AC-5 requires an even run to stay unchanged when the text holds `<<`, so each reader that meets AC-5 has this result while the scanner and the Poetry gate stay as they are. The spec also states that no correct denial becomes an allowance. The two statements conflict for this text.
- The test-execution, promotion, preimplementation, and merge-scope functions, and the removal and pull-request-creation matches, still recognize their command in both forms and both runtimes.
- The same gate already allows the command today when the delimiter word holds another backslash or when the heredoc is unterminated.

## Broader comparison

- 432 texts in which ANSI-C quoting comes before a continued governed command, in both runtimes: 0 differences.
- 75000 seeded texts on the Claude copies, 7 decision functions: 460 newly recognized, 15 no longer recognized. An earlier run of 15000 texts had 110 newly recognized and 0 no longer recognized.
- Of the 15, one is the fault above with the delimiter inside a comment (`; poetry install # <<'EOF' BS BS LF }`). In the other 14 the governed command does not run:
  - the governed words are PowerShell payload text split by a backslash, which PowerShell passes on as an argument (rule R5);
  - the governed words are inside one single-quoted word that no shell executes;
  - three backslashes before the break leave a backslash in front of the subcommand;
  - the words are in the body of a heredoc whose delimiter word ends in an even run;
  - the last word is a different subcommand (`create` followed directly by `#`).
- These kinds of incorrect denial are in addition to the one that the spec names as the accepted effect.

## Options for the owner of the spec (not implemented, not measured)

1. Correct the delimiter reading in `hook-command-scanner.ps1`. This widens the file set of AC-19.
2. Keep the present join for a run directly after a heredoc delimiter word. This narrows AC-5.
3. Accept the loss for this text and record it in the spec. The Poetry gate is documented as a guard against a known error, not as a security control.
