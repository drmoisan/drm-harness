# ux-boundary-heredoc-operand (Issue #1381)

- Date captured: 2027-01-02
- Author: drmoisan
- Status: Promoted -> .dev/active/1381-ux-boundary-heredoc-operand/ (Issue #1381)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

Part of epic #1325. Follow-up to #1327 (finding F23 of its fifth review). Depends on #1327.

- Issue: #1381
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1381
- Last Updated: 2027-01-02
- Work Mode: minor-audit

## Summary
`Read-UxWriteBoundaryCommandStructure` in `.claude/hooks/ux-write-boundary-command-structure.ps1` (and three byte-identical copies) reads the span `"$(cat <<'WORD' ... WORD )"` as a literal quoted word and replaces its text with the letter x. Where that span is the operand of a modelled write command or of an output redirection, the parser returns an exact target with a placeholder path. The governed path in the body is not seen, so the call is not refused while a UX run is active. A path under the approval receipt store in the body is not seen either, with or without a run. The reader before the last round of #1327 refused these texts. This is finding F23 of the fifth review of #1327.

## Environment
- OS/version: Linux
- Python version: not applicable (PowerShell 7)
- Command/flags used: `Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /w`
- Data source or fixture: synthetic command texts

## Steps to Reproduce
With the working directory `/w`, `Get-UxWriteBoundaryCommandTarget` returns one target `/w/xxxx...` and no unresolvable record for both of these texts:

    rm "$(cat <<'EOF'
    src/a.ts
    EOF
    )"

    echo x > "$(cat <<'EOF'
    src/a.ts
    EOF
    )"

## Expected Behavior
An unresolvable record, which rules Q and S then treat as for every other unresolvable text.

## Actual Behavior
One exact target with a placeholder path and no unresolvable record. The call is not refused.

## Logs / Screenshots
- [x] Attached minimal logs or screenshot
- Snippet: `.dev/active/1327-ux-approval-capture-and-write-boundaries/code-review.2027-01-02T06-32.md` (finding F23) on `epic/ux-gated-workflow-integration`

## Impact / Severity
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

The message heredoc is the only substitution in the plain forms. Its span is written as a literal quoted word, and no later step can tell that word from an ordinary one.

Constraint, ordinary commit messages: `git commit -m "$(cat <<'EOF' ... EOF )"` is the ordinary form of a commit. Its message usually ends with a trailer such as `Co-Authored-By: Name <name@example.com>`. Measured on the current reader: with the admitted delimiter form the command gives no record; with a delimiter that the reader does not admit (`<<"EOF"`), the same message gives an unresolvable record, because the quote-blind reading takes the `>` of the trailer as an output redirection. Removing the span from the plain forms everywhere would therefore refuse ordinary commits while a UX run is active.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: the span as an operand, as a redirection operand, and at a command-word position, on both runtimes; a commit message with a trailer and a read-only command that stay admitted.

## Acceptance Criteria
- [x] AC-1: The span as the operand, or part of an operand, of a modelled write command is unresolvable and goes through rules Q and S. A test shows the failure first.
- [x] AC-2: The same holds for the operand of an output redirection and for the span, or a word that holds it, at a command-word position.
- [x] AC-3: With a run active, a protected path in the body is refused on both runtimes. A path under the approval receipt store in the body is refused on both runtimes, with and without a run.
- [x] AC-4: The span as an argument of a command that is not modelled stays admitted: a commit message with a trailer, a pull-request body, and a read-only command each give no record.
- [x] AC-5: The other forms that the reader treats as plain or opaque were searched once for the same kind of hidden operand. The record names each form checked and its result, and any hidden operand found is corrected here.
- [x] AC-6: The refusal-rate measurement is repeated with the method of #1327 and the new figure is reported beside the last one (2557 of 21720).
- [x] AC-7: The help block states the new rule, and the four copies of each changed file are byte-identical.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
