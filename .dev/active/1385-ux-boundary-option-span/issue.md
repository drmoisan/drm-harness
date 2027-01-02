# ux-boundary-option-span (Issue #1385)

- Date captured: 2027-01-02
- Author: drmoisan
- Status: Promoted -> .dev/active/1385-ux-boundary-option-span/ (Issue #1385)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

Part of epic #1325. Follow-up to #1381 (findings F7 and F8 of its last review) and #1330 (findings N1 and N4 of its second review).

- Issue: #1385
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1385
- Last Updated: 2027-01-02
- Work Mode: full-bug

## Summary

The correction of #1381 reads a command more exactly when it holds the word `"$(cat <<'WORD' ... WORD )"` (the span). One side effect is a lost refusal. When the span stands inside an option name of `cp`, `mv`, or `sed`, the reader before #1381 refused the command, because its placeholder letter `x` fitted the option pattern. The reader now gives no record. A path under the approval receipt store is then not refused, with or without an active UX run. This is finding F7 of the last review of #1381. Four smaller corrections from the same epic are made with it, so that the integration pull request #1384 needs one more full run only.

## Environment

- OS/version: Linux
- Python version: not applicable (PowerShell 7)
- Command/flags used: `Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /w`
- Data source or fixture: synthetic command texts

## Steps to Reproduce

SPAN(x) is the word above with the body x, and STORE is a path under the approval receipt store.

    cp a b -SPAN(r)tSTORE
    sed -SPAN(n)i s/a/b/ PATH

## Expected Behavior

Both are refused as before #1381.

## Actual Behavior

Observed on the integration branch: no record and no refusal.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `.dev/active/1381-ux-boundary-heredoc-operand/code-review.2027-01-02T09-52.md` (findings F7 and F8) on `epic/ux-gated-workflow-integration`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

The reader of #1381 writes a span as `$` characters, and the option patterns accept letters only. The reader before #1381 wrote it as the letter x, which the patterns accept.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: a span in an option name of `cp`, `mv`, and `sed`, on both runtimes, with and without a run; ordinary commands that stay admitted; the comparison with the reader before #1381.

## Acceptance Criteria

The acceptance criteria AC-1 to AC-9 are in `spec.md` of this folder, which is their only source (work mode full-bug). They were moved there without a change of wording.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
