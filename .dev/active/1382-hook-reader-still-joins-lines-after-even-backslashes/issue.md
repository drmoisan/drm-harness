# hook-reader-still-joins-lines-after-even-backslashes (Issue #1382)

- Date captured: 2027-01-02
- Author: repository owner
- Status: Promoted -> .dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/ (Issue #1382)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1382
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1382
- Last Updated: 2027-01-02
- Work Mode: full-bug

## Summary

The shared command reader of the enforcement hooks joins two lines whenever the first line ends in a backslash. A POSIX shell joins them only when the number of backslashes is odd. After an even run the shell runs the next line as its own command, and the gates read that command as arguments of the first one.

The work on #1367 tried four corrected readings. Each one lost at least one correct denial, so the reader of `main` was kept. That work delivered only the stricter gate rules: one merge for each command text, each direct merge, each pull, and each push to `main` evaluated, and one pull request command for each text that holds a create or a body edit. The rules for the direct leg and for the pull request author gate count only the commands that the reader reads separately. A second command after an even run is therefore still admitted there when the joined text is admissible, for example a label edit or a create with a valid body file, BS BS LF, and then another create.

This issue continues the reader defect of #1367. PR #1374 delivers only the stricter gate rules.

BS is one backslash, LF a line feed, CRLF a carriage return and a line feed. A run is the group of backslashes directly before a line break.

## Environment

- OS/version: all supported systems
- Python version: not applicable
- Command/flags used: `ConvertTo-CommandLineNormalizedText` in `hook-command-payload.ps1`: the regular expression `\\\r?\n` matches one backslash and the line break after it, and both are replaced by one space, without a count of the run and without regard to quotes.
- Data source or fixture: the evidence folder of #1367

## Steps to Reproduce

Each text is `echo a BS BS LF` followed by the command.

| Gate | Second line | Runtimes |
|---|---|---|
| Merge gate | `gh pr merge 12 --merge` | Claude, Codex |
| Direct merge leg | `git -C /int merge --no-ff <sha>`, where `/int` is a fast-mode integration worktree | Claude, Codex |
| Pull request author gate | `gh pr create` without a body file | Claude |
| Preimplementation gate | `git -C /tmp/x commit -m x` | Claude, Codex |
| Worktree removal gates | `git worktree` removal of `/tmp/x` | Claude, and the epic gate on Codex |
| Poetry worktree gate | `poetry install` with an outside `VIRTUAL_ENV` | Claude, Codex |
| Test execution gate | `pytest tests` | Claude, Codex |
| Promotion gate | `gh -R o/r issue create` | Claude, Codex |

Two more wrong joins:

- A comment that ends in one backslash. In `echo a # c BS LF git -C /int merge --no-ff <sha>` the shell ends the comment at the break and runs the merge. The reader makes the merge a part of the comment.
- A backslash before CRLF. In `echo a BS CRLF <command>` the shell ends the command at LF and runs the second line. The reader joins the lines.

`pwsh -Command 'Set-Location C:BS LF poetry install'` is a third form. PowerShell does not join lines after a backslash, but the reader does.

## Expected Behavior

Each gate evaluates every command that a shell runs, and no denial of today is lost.

## Actual Behavior

After an even run of backslashes the second command is read as arguments of the first one, so the gate does not evaluate it. Lines after a comment that ends in a backslash, and lines after a backslash before CRLF, are joined in the same way.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: see the table above

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

### Why a correct count alone is not safe

Some denials of today exist only because of a wrong join. They cover a second command in the same text that the gates do not see.

1. Text with `<<` or a backslash before CRLF: the corrected reading changed which lines belong to a heredoc or a command.
2. Comment: `git -C /int push origin topic # c BS LF`, then `git -C /int merge --no-ff <sha> # c BS BS LF`, then `git -C /plain push --mirror origin`. The comment hides the merge. The join of the even run adds `--mirror` to the first push and so denies the text. With a correct even run, the text is admitted.
3. Payload: `sh -c 'echo a BS'"CRLF git -C /int merge --no-ff <sha>"`, then `git -C /int push origin topic BS BS LF git -C /plain push --mirror origin`. The condition forms only when the two quoted parts are joined, so a test on the raw text does not find it. A payload in `pwsh -EncodedCommand` behaves the same way.
4. `if` block: `git -C /int push origin topic BS BS LF --mirror LF if true; then git -C /int merge --no-ff <sha>; fi`. The gate admits the `if` line alone today, because it does not see a command after `then`. The text is denied only because the join adds `--mirror` to the first push.

### Measurements to reuse

- The comparison harness needs positive controls in the same state. An early comparison did not reach the direct merge leg, because its function overrides had no effect there.
- The evidence folder of #1367 holds the three safety stop records, the payload condition record, the reader variant measurement, and the comparison of the delivered gate rules.

## Proposed Fix / Validation Ideas

Correct the commands that the gates do not see first, and the count last.

1. Make every command visible that a shell runs: end a comment at the line break, end a command at CRLF, and read commands after `if`, `then`, `do`, `else`, `!`, and `{`. Each of these steps only adds commands that the gates evaluate. Keep the join of today at the same time, and evaluate a text in both readings. A gate denies when one of the readings is denied. No denial can be lost in this way.
2. Measure which ordinary commands the additional reading newly denies, and correct those cases in the gates.
3. Remove the join of today only when a comparison shows that no remaining denial depends on it. This step is optional. The admissions in the table above are already closed by step 1.

Both readings together are the main difference from the earlier attempts, which replaced one reading by another.

Helpers that return a value and not a decision, such as a pull request number, a target path, or a runner name, need their own rule for two readings: when the two results differ, the gate denies.

- [ ] Unit coverage areas: each example above, in both runtimes where the gate exists
- [ ] Integration scenario to retest: the comparison harness, with controls that are shown to take effect, finds no lost denial

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
