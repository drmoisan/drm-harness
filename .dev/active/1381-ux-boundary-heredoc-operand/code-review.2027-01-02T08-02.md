# Code Review: UX boundary heredoc operand (Issue #1381)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1381-ux-boundary-heredoc-operand`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `128a6b99208422720a4fca8f44d0ac510fab9cb9`)
**Head Branch:** `bug/ux-boundary-heredoc-operand-1381` at `2322aa8a2be47bdd9685b60eb7aab2995896127d`
**Review Type:** Initial review

---

## Executive Summary

The structure reader now writes the span of a message heredoc as a run of `$`, and `Test-UxWriteBoundaryCommandSpanOperand` decides whether a span stands where it hides a written path. A counted span sends the whole command text to the quote-blind read, so its records and words come from the original text. The branch also makes a redirection operand with an attached substitution unresolvable and gives the words of the blind texts beside each substitution record. The design is small, reuses the existing rules, and keeps commit messages and pull-request bodies admitted.

One finding is blocking. The quote-blind read splits a command at the line feeds of a span. For `sed`, whose write depends on the in-place option, the option is then in another blind command when it stands after a span. The read gives no record, CMD discards its result, and the exact read gives a record of kind variable without words. During a run the call is refused. Without a run a receipt-store path in the body is not recognized and the call is not refused, which AC-3 requires.

**PR readiness recommendation:** No-Go until F1 is corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | `Get-UxWriteBoundaryCommandTarget`, line 423 | F1. A counted span of `sed` loses the words of the blind read when the in-place option stands after a span: `sed SPAN(s/a/b/) -i SPAN(STORE)`, `sed -e SPAN(s/a/b/) -i SPAN(STORE)`, `sed s/a/b/ SPAN(STORE) -i`. The blind read gives no record, so its result is dropped and the remaining record has the kind variable and no words. No store target is reported, and without a run the call is not refused. | When the helper returns true and a command word was read, return the blind result in every case and let it add a record when it has none. Extend the condition of `-SpanWord`, in place, to a text without an unmodelled prefix option and without a `$` in the command word. Add the three texts as rows to the reader suite and to both decision suites. | AC-1 (goes through rules Q and S) and AC-3 (refused with and without a run). Rule M states the same for every counted position. | Policy audit, Appendix B; a scratch candidate gave 0 misses in 2500 generated texts |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | line 497 | F2. Words are now given beside each substitution record, so a text that only mentions a receipt-store path is refused with and without a run when another part of it holds a substitution record. Example: `git commit -m SPAN(note on STORE) && echo x > log$(date)`. | No change required. The `.OUTPUTS` text states the effect, and the plan accepts it. Consider it if such refusals are reported. | Fail-closed direction; a text outside the plain forms already had this effect. | Policy audit, Appendix B |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | lines 423 and 497 | F3. Line 423 holds a compound condition, a call with a nested condition, and a second condition with a return, in more than 500 characters. The defect of F1 is in its last condition. The form follows from the 499-line bound. | Move the decision of the blind route into a function of STRUCT or split CMD before the next change. | Readability and review effort. | Reading |
| Info | `.claude/hooks/ux-write-boundary-command.ps1` | whole file | F4. The file has 499 logical lines, and the parity suite allows at most 499. | The correction of F1 fits in place. Split the file before a later change that adds lines. | The repository limit itself is 800 lines. | Line count |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Structure reader

- The replacement keeps the length of the text, so later positions do not move. The shortest span holds 15 characters between its quotes, and the span test looks for 15 consecutive `$`. A user text with 15 literal `$` in quotes is read as a span, in the fail-closed direction.
- `Test-UxWriteBoundaryCommandSpanOperand` is pure, receives the option table, and mirrors the option, operand, target-directory, and `sed` rules of the parser. The comparison of the two readings by generated texts showed no governed target without a record.

### Parser

- The check of the command word moved below the assignment of the arguments; the order of the other steps is unchanged.
- The attached-substitution rule needs an open-ended unit, an operand as the last token, and no trailing blank. It held for `>`, `>>`, `>&`, `&>`, `<>`, a leading redirection, a following `2>&1`, and a group. A detached substitution keeps the exact target.
- 4000 generated texts without a span differ from the merge base only for an attached substitution.
- Apart from a prefix word with an unmodelled option, which is a stated limit, `sed` is the only counted command whose record depends on a token that can stand after a span. Each other modelled command and each output operator gives a record in the blind text that holds its word.

### Unchanged parts

The entry hooks, the scan file, the policy file, and the shared scanner are not in the diff.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for the reader cases (64 failures) and the decision cases (12 per runtime) before the first hook edit |
| Position table | 35 rows, one per counted and per excluded position. Each `sed` row has the in-place option first |
| Store rows | `rm`, `>`, and live substitutions. No `sed` row with a STORE body, which would have shown F1 only in the permuted order |
| Negative rows | Commit trailer, a message that names governed and store paths, pull-request body, `grep`, and the stated limits with their exact uncovered forms |
| Hygiene | No temporary file, sleep, environment read, or process start |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt-store path in a span, without a run | Refused for every counted position probed, apart from F1 |
| Governed path in a span, during a run | Refused for every counted position probed, F1 texts included |
| Ordinary commit messages and pull-request bodies | No record |
| Secrets and personal data | None in the diff; the measurement files hold counts and shapes only |
| Command execution | None; command text is parsed only |

---

## Research Log

- Read in full: both production files, the production and test diff, the plan, the issue, and the gate, search, and refusal-rate evidence; the Bash path of the entry hook.
- Ran: the evidence-location validator and the in-memory probes of Appendix B of the policy audit.
- Parsed: the coverage and JUnit files of the final run.
- Not run: any test suite; any probe command.

---

## Verdict

**Not ready.** Blocking findings: 1 (F1). Non-blocking findings: F2, F3, and F4.
