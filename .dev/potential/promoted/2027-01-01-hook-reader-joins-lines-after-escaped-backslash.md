# hook-reader-joins-lines-after-escaped-backslash (Issue #1367)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/ (Issue #1367)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1367
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1367
- Last Updated: 2027-01-01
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

- [ ] Attached minimal logs or screenshot
- Snippet: `$text = [regex]::Replace($CommandText, '\\\r?\n', ' ')`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Several gates use this reader. The fault was established by reading the code during the second review of issue #1337. Which gates admit a command because of it has not been measured.

## Suspected Cause / Notes

- The replacement runs on the whole text before quotes and escapes are tracked, so it does not count preceding backslashes. It also applies inside single quotes, where the shell keeps a backslash and a line break unchanged.
- The same file exists in `.codex/hooks/` and in both bundle copies under `extensions/drm-harness/resources/`.
- The trial leg that issue #1337 added declines any unquoted backslash, so it is not affected.

## Proposed Fix / Validation Ideas

- [ ] Join lines inside the existing character loop, only for an unescaped backslash outside single quotes
- [ ] Unit coverage areas: one, two, and three backslashes before LF and before CRLF; unquoted, double-quoted, and single-quoted text
- [ ] Integration scenario to retest: each gate that uses the reader, with a second command that the gate denies when it stands alone
- [ ] Every command that the suites allow or deny today keeps its decision, except the cases above

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
