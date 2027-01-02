# Code Review: UX boundary heredoc operand (Issue #1381)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1381-ux-boundary-heredoc-operand`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `4e067b323f3284ad7cd7f720ebba74cb9d900e29`)
**Head Branch:** `bug/ux-boundary-heredoc-operand-1381` at `eb983edd431af5a4d20f1f81f3a923aecc37ac0c`
**Review Type:** Re-audit after remediation cycle 1

---

## Executive Summary

Finding F1 is closed. The correction is a general rule: when the helper counts a span and the command word was read, the blind result with its words is returned, and one record is added when it has none. The three reported texts, the quoted-separator and quoted-path forms, and the same forms behind prefix words, groups, pipes, and earlier commands give a record and the store word. No ordinary commit message or other admitted text of the probes gained a record.

One new finding, F6, is blocking. The blind read ends a command at the line feeds of a span. A literal target directory in attached form after the span (`-tDIR`, `--target-directory=DIR`) is then a separate word that still holds the option name, and rule S does not recognize its path. The call gives a record, so it is refused during a run. Without a run it is not refused. The merge base reads the directory exactly and refuses the same call with and without a run. The branch therefore removes an existing refusal of a write to the receipt store. The defect came with the original change; cycle 1 neither caused nor changed it, and the first review did not find it.

**PR readiness recommendation:** No-Go until F6 is corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | `Get-UxWriteBoundaryCommandBlindTarget`, line 312 | F6. A receipt-store path in an attached target directory option after a counted span is not recognized: `cp SPAN(docs/a.md) -tSTORE`, `cp SPAN(docs/a.md) --target-directory=STORE`, and the same for `mv`, `-rtSTORE`, and `--target=STORE`. `Word` holds the option and the path as one word. Without a run the call is not refused. The merge base refuses it. | In the word loop, add the value of an attached target directory option as a further word and keep the whole word. Add rows to the reader suite and to both decision suites. | Regression of a receipt-store refusal. Rule S resolves each word of the blind texts, and Rule M counts the target directory in every spelling. | Policy audit, Appendix B; a scratch candidate gave 0 lost store paths in 6000 texts and changed no record |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` and `ux-write-boundary-command-structure.ps1` (four copies) | blind read of `sed`, line 462; help text of rule Q | F5. In a text outside the plain forms, the blind read gives no record for `sed` when a separator or a line feed stands between the command word and the in-place option: `$TOOL --version; sed 's\|a\|b\|' -i PATH`, and the same with a span. Such a call is not refused, with or without a run. Rule Q states that each modelled write word gives a record. | Record it as a follow-up to #1327: either count `sed` in a blind text when a later word is an in-place option, or state the limit in the help block. | The result is the same at the merge base and holds for a literal script, so it is not caused by the span reading that this issue corrects. | Policy audit, Appendix B; reviewer probes |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | line 497 | F2, unchanged. A text that only mentions a receipt-store path is refused when another part of it holds a substitution record. | No change required. | Fail-closed direction, stated in `.OUTPUTS`. | First review |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | line 423 | F3, unchanged. The line holds a compound condition, a call with a nested condition, and a second condition with a return. | Move the decision into a function before the next change that adds logic. | Readability. F1 and F6 both belong to this path. | Reading |
| Info | `.claude/hooks/ux-write-boundary-command.ps1` | whole file | F4, unchanged. The file has 499 logical lines, and the parity suite allows at most 499. | The correction of F6 fits in place. | The repository limit itself is 800 lines. | Line count |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Correction of F1

- `-SpanWord` is set when no unmodelled prefix option was read and the command word holds a span or no `$`. A command word with an ordinary variable keeps its result without an added record.
- After a prefix word with an unmodelled option, a blind result without records is not returned, so a later command of the text is still decided. The probe with `sudo -s` before `sed` confirms this.
- The label `message-heredoc` of the added record is exact for a command word and for an operand.
- The help text states the added record. The change added no line.

### Cause of F6

- A counted span replaces the exact read by the blind read for the whole text. The exact targets of literal operands are lost, and only the records and words remain.
- For an operand that is a word of its own, and for a redirection operand, the path is a word, because the split includes `<` and `>`. The target directory options of `cp` and `mv` are the only modelled options that carry a written path in the same word.
- When the option stands before the span, the blind command of `cp` still holds it and the record names the path. The order decides the result.
- The same split causes `cp $(echo docs/a.md) --target-directory=STORE` to miss the path. The merge base misses it as well; the recommended correction covers it.

### Unchanged parts

The entry hooks, the scan file, the policy file, and the shared scanner are not in the diff. The merge of #1328 changed no file of this issue.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for cycle 1 before the hook edit: 10 reader cases per copy and 6 decision cases per runtime |
| New rows | 16 store rows, 2 record rows, 2 exact rows, 1 admitted row, and 1 case for the added record per copy; 6 decision rows per runtime |
| Missing case | A counted span before a literal attached target directory. The rows `the source of cp before -t` and `the target directory of mv after a span` use the separate form |
| Existing rows | None removed or weakened in cycle 1 |
| Hygiene | No temporary file, sleep, environment read, or process start |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt-store path in a span, without a run | Refused for every counted position probed in plain forms |
| Literal receipt-store path beside a span, without a run | Refused, apart from F6 |
| Governed path in a span, during a run | Refused for every counted position probed in plain forms |
| Ordinary commit messages and pull-request bodies | No record |
| Secrets and personal data | None in the diff |
| Command execution | None; command text is parsed only |

---

## Research Log

- Read: the production and test diff, both plans, the first review, the issue, and the gate, search, and refusal-rate evidence; the Bash path of the entry hook.
- Ran: the evidence-location validator and the in-memory probes of Appendix B of the policy audit.
- Parsed: the coverage and JUnit files of the final run.
- Not run: any test suite; any probe command.

---

## Verdict

**Not ready.** F1 is closed. Blocking findings: 1 (F6). Non-blocking findings: F2, F3, F4, and F5.
