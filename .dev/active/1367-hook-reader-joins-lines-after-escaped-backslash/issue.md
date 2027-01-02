# hook-reader-joins-lines-after-escaped-backslash (Issue #1367)

- Issue: #1367
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1367
- Date captured: 2027-01-01
- Author: repository owner
- Last Updated: 2027-01-01
- Work Mode: full-bug

## Summary

The shared command reader of the enforcement hooks joins two command lines when the first line ends with an escaped backslash. The shell runs them as two separate commands, so a gate can evaluate text that differs from what runs.

## Environment

- OS/version: any host on which the hooks read POSIX command text; found on Linux
- Python version: not applicable (PowerShell hooks)
- Command/flags used: not applicable
- Data source or fixture: command text with two backslashes at the end of a line

## Steps to Reproduce

1. Take command text whose first line ends with two backslashes (an escaped backslash) and whose second line is another command.
2. Pass it to `ConvertTo-CommandLineNormalizedText` in `.claude/hooks/hook-command-payload.ps1`.
3. Compare the result with how a POSIX shell reads the same text.

## Expected Behavior

An escaped backslash is a literal character, so the line break after it ends the command. The reader keeps the line break and reports two commands.

## Actual Behavior

The expression `\\\r?\n` matches the second backslash and the line break and replaces both with a space. The reader reports one command, and the second command appears to be operands of the first.

## Logs / Screenshots

- Snippet: `$text = [regex]::Replace($CommandText, '\\\r?\n', ' ')`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Several gates use this reader. The measurement of which gates admit a command because of the fault is in `research/`.

## Source

GitHub issue #1367, filed before orchestration and adopted by this run. Acceptance criteria are in `spec.md`.

## Status of This Change

> **Note of 2027-01-02 (main-session decision).** The reader defect continues in the new issue #1382, and this issue closes with the stricter gate rules only. This replaces the earlier decision to leave #1367 open.

- **The reader defect is not fixed by this change.** The shared reader is unchanged. A governed command on the line after an escaped backslash is still read as part of the command before it. The work continues in #1382.
- **What this change delivers:** stricter gate rules only. The merge gates accept one readable merge for each command text. The direct merge leg evaluates each merge, each pull, and each push to `main`. The pull request author gate accepts one create or body edit for each text that the reader separates; two commands that an escaped backslash before the line break joins are still read as one. `spec.md` states the rules G1 to G4.
- **Why:** each corrected form of the reader that was measured lost at least one correct denial.
- **Evidence:** the history table in `spec.md` names the stop records in `evidence/other/`. The text for the follow-up work is `evidence/other/follow-up-issue-text.2027-01-02T07-15.md`, filed as #1382.
