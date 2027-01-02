Timestamp: 2027-01-01T21-19
Command: pwsh -NoProfile -NonInteractive -File SCRATCH/x-case.ps1 (both readers, both runtimes; full merge gate decision functions with a synthetic session checkpoint that records pull request 99 as green); sh SCRATCH/issue-1367-shellcheck.sh (shell reading with a harmless function). No governed command was run.
EXIT_CODE: 0
Output Summary: The fixed reader turns correct merge denials into allowances in both runtimes. AC-21 fails. The reader fix is committed on the branch and must not merge in this state.

`BS` is one backslash, `LF` a line feed, `CRLF` a carriage return and a line feed.

## Class 1: two merge commands in one text

| Text | Unfixed | Fixed | First command alone |
|---|---|---|---|
| N1: `gh api -X PUT repos/o/r/pulls/12/merge -f commit_title=a` BS BS LF `gh pr merge --merge` | deny | allow | deny |
| N3: N1 with CRLF | deny | allow | deny |
| N4: N1 with `gh pr merge 99 --merge` as the second line | deny | allow | deny |
| N1 with a plain line break and no backslash | allow | allow | deny |

- dash and bash run both commands, so the merge of pull request 12 runs. The denial is correct.
- Cause: the merge gate resolves one pull request number for the whole text (`Get-EpicMergeGateSelectorPrNumber`) and checks only that number. Today's join hides this, because it makes one command with number 12.
- The gate already admits the same two commands with a plain line break. This is an existing fault of the gate. The reader fix extends it to the two-backslash spelling.
- A reader that reports the two lines as two commands, which AC-2 requires, cannot avoid the result. The correction belongs in the merge gate, which AC-19 and the scope of this item exclude.

## Class 2: an odd run before CRLF together with an even run

| Text | Function | Unfixed | Fixed |
|---|---|---|---|
| `gh pr merge 12 --body x` BS CRLF `--disable-auto ` BS BS LF `--squash` | Full merge decision, both runtimes | deny | allow |
| `git -C /tmp/w` BS BS CRLF `commit ` BS CRLF `git -C /tmp/w commit -m x` BS BS LF `commit` | `Test-ImplementationCommand`, both runtimes | true | false |

- dash and bash end the command at BS CRLF, so the governed command runs. The reader joins there (R4).
- A reader rule can avoid this class: keep today's join for the whole text when a backslash stands directly before CRLF, as is done for text that holds `<<`. This is not implemented or measured.

## State of the comparison

The comparison of P1-T5 is incomplete. The Claude sets for comments and quotes and all Codex sets were not compared for the fixed reader.
