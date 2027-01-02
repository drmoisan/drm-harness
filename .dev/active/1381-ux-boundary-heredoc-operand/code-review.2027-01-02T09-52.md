# Code Review: UX boundary heredoc operand (Issue #1381)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1381-ux-boundary-heredoc-operand`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `4e067b323f3284ad7cd7f720ebba74cb9d900e29`)
**Head Branch:** `bug/ux-boundary-heredoc-operand-1381` at `548369db222d43486b0832cf141863098d7c507f`
**Review Type:** Re-audit after remediation cycle 2

---

## Executive Summary

Finding F6 is closed. The correction does not list spellings: the text is read once more in the exact form of the merge base, with a placeholder word for each span, and the operands found are added to the words that rule S tests. The values of attached target directory options are added as well. The seven texts of F6, a quoted path with a blank, and the same option after a live substitution are refused with the receipt-store code, with and without a run. In 7192 generated texts of the reviewer without a span in an option name, no store path and no output of the merge base is lost.

The comparison record of cycle 2 reports one class of lost paths: a span inside an option name of `cp`, `mv`, or `sed` with no counted span in the text. The reviewer reproduced it and records it as F7, not blocking. F8 is a new non-blocking finding about a literal path in another worktree. No blocking finding remains.

**PR readiness recommendation:** Go.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/ux-write-boundary-command-structure.ps1` (four copies) | `Test-UxWriteBoundaryCommandSpanOperand`; help text, line 81 | F7. A span inside an option name is not counted: `cp a b -SPAN(r)tSTORE`, `sed -SPAN(n)i s/a/b/ PATH`. The merge base refuses these texts, because its placeholder letter `x` fits the option pattern. The head gives no record. A store path is not refused, and a governed path is not refused during a run. | Follow-up: count an option token of a modelled command that holds a span, or state in the limit that the former refusal is lost. | The limit is part of decision MS-6 and is in the help block. AC-1 and AC-2 name operands, redirection operands, and command words. AC-3 speaks of a path in the body, and here the body is an option letter. A text that hides one option letter in a heredoc does not occur in the measured commands, and `bash -c` gives the same result by a shorter text. | Policy audit, Appendix B; `reader-comparison.R2.2027-01-02T09-29.md` (245 of 258 texts) |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | `Get-UxWriteBoundaryCommandTarget`, line 425 | F8. A counted span removes the exact targets of the literal operands beside it. The entry hook decides a record against the session-root worktree only. `rm SPAN(docs/a.md) SIBLING/src/main/a.ts` is refused at the merge base when a run is active in the sibling worktree, and is not refused at the head when the session root has no run. | Follow-up: return the targets of the exact read, which cycle 2 already makes, beside the records, and add a decision row with a sibling run. | The issue asks for the treatment of every other unresolvable text, and the entry hook states that such a target is denied for a run in the session-root worktree. Receipt-store paths are not affected. The text needs a counted span and a literal path in another worktree in one call. An ordinary commit before such a command keeps its exact targets. | Policy audit, Appendix B, decision table |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` and `ux-write-boundary-command-structure.ps1` (four copies) | blind read of `sed`; help text of rule Q | F5, unchanged. In a text outside the plain forms, the blind read gives no record for `sed` when a separator or a line feed stands between the command word and the in-place option. | Record it as a follow-up to #1327. | The merge base has the same result, also for a literal script. | Second review |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | line 497 | F2, unchanged in kind. A text that only mentions a receipt-store path is refused when another part of it holds a substitution record. Cycle 2 extends this to attached option values. | No change required. | Fail-closed direction, stated in `.OUTPUTS`. | Reading |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | lines 313, 425, and 497 | F3, extended. Line 425 holds a compound condition, a call with a nested condition, and a second condition with a return. Line 313 holds a nested read, a replacement, and a concatenation. Six pairs of statements were joined to keep the line count. | Move the decision and the exact read into functions before the next change that adds logic, and place them in the structure file or a new file. | Readability. F1, F6, and F8 all belong to this path. | Reading |
| Info | `.claude/hooks/ux-write-boundary-command.ps1` | whole file | F4, unchanged. The file has 499 logical lines, and the parity suite allows at most 499. | Split the file with the next change. | The repository limit itself is 800 lines. | Line count |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Correction of F6

- Part 1 keeps each word and adds the value of a short cluster that ends in t and of an inline long option. The cluster pattern equals the one of the target directory reader.
- Part 2 passes the converted text of a resolved structure. It is read with `-Segment`, so no recursion into the lexical path is possible, and a text outside the plain forms does not reach it.
- A word is added only once, after the former words. Neither part adds or removes a target, a record, or an uncovered form.
- The trailing `$(` of an attached substitution is removed before the word is tested, so the folder part of the path is tested.

### Cause of F7

- The head writes a span as `$` characters, and the option patterns accept letters only. At the merge base the placeholder was the letter `x`, which the patterns accept.
- The result of the merge base did not come from the option letter in the body: the body was not read there either.

### Unchanged parts

The entry hooks, the scan file, the policy file, and the shared scanner are not in the diff. Cycle 2 did not change the structure file.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded before the hook edit: 22 reader cases per copy and 8 decision cases per runtime, each named in advance by the plan |
| New rows of cycle 2 | 14 store rows, 13 exact-operand rows, and 1 admitted row per copy; 5 forms with and without a run per runtime |
| Comparison with the merge base | 15000 generated texts with a control: the uncorrected reader loses 2937 paths, the corrected one 0 outside the reported form |
| Missing cases | F7 has no row that fixes the stated limit. F8 has no row |
| Existing rows | None removed or weakened in cycle 2 |
| Hygiene | No temporary file, sleep, environment read, or process start |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt-store path in a span, without a run | Refused for every counted position probed in plain forms |
| Literal receipt-store path beside a span, without a run | Refused, apart from F7 |
| Governed path in a span, during a run of the session root | Refused for every counted position probed in plain forms |
| Ordinary commit messages and pull-request bodies | No record |
| Secrets and personal data | None in the diff |
| Command execution | None; command text is parsed only |

---

## Research Log

- Read: the production and test diff, the three plans, both prior reviews, the issue, and the gate, comparison, and refusal-rate evidence; the Bash path of the entry hook and the policy file.
- Ran: the evidence-location validator and the in-memory probes of Appendix B of the policy audit.
- Parsed: the coverage and JUnit files of the final run.
- Not run: any test suite; any probe command.

---

## Verdict

**Ready.** F6 is closed. Blocking findings: 0. Non-blocking findings: F2, F3, F4, F5, F7, and F8.
