# ux-boundary-option-span (Issue #1385)

- Date captured: 2027-01-02
- Author: drmoisan
- Status: Promoted -> .dev/active/1385-ux-boundary-option-span/ (Issue #1385)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

Part of epic #1325. Follow-up to #1381 (findings F7 and F8 of its last review) and #1330 (findings N1 and N4 of its second review).

- Issue: #1385
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1385
- Last Updated: 2027-01-02
- Work Mode: minor-audit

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

- [ ] AC-1: The reader files are split by responsibility before logic is added. Each part keeps its four byte-identical copies, is loaded by the hooks on both runtimes, is listed in the manifests and parity checks that list its siblings, and stays within the line bound of its parity test without raising that bound. The split alone changes no result.
- [ ] AC-2: A `cp`, `mv`, or `sed` command with a span in an option name is unreadable and goes through rules Q and S. It is refused with a governed path while a run is active, and with a path under the approval receipt store with and without a run, on both runtimes. Failing tests come first.
- [ ] AC-3: Over generated texts, the hook decision of the new reader is compared with the decision of the reader before #1381 (commit 4e067b323f3284ad7cd7f720ebba74cb9d900e29). No refusal is lost and no approval-store path is lost, with no excepted class. The record states the generator, the seed, the number of texts, and the result. If F8 is not corrected, its texts are the one difference that AC-7 names.
- [ ] AC-4: Ordinary commands stay admitted: a commit with a here-document message and a Co-Authored-By line, a pull request body, and a read-only command with a span.
- [ ] AC-5: The file-tool rule of the UX agent write-scope hook recognizes an approval path and the run-state file without regard to letter case and trailing dots, in the same way as the command rule of that hook. Tests use synthetic Windows and POSIX path forms.
- [ ] AC-6: The implementation handoff writer refuses a list that holds an empty list or an empty object with its named refusal line and exit code. It no longer ends with an exception, and it writes nothing.
- [ ] AC-7: Finding F8 of #1381 (a counted span removes the exact targets of literal operands beside it, so a removal in a sibling worktree with its own run is not refused) is corrected if the change is small and in the same function. Otherwise it is recorded as a follow-up with the reason.
- [ ] AC-8: `docs/ux-gated-workflow.md` states what was verified live in the Penpot scenario and what is open, and the #1330 spec states that #1327 is merged. No acceptance criterion is changed.
- [ ] AC-9: Failures that the CI run of pull request #1384 shows, Windows jobs included, are corrected, or their cause outside this change is recorded.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
