# Code Review: UX approval capture and write boundaries (#1327)

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `001d7bb0371e4b92d55ec16807b663372ce3a700`)
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327` at `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09`
**Review Type:** Fifth review, after remediation cycle 4 (previous sets: `code-review.2027-01-01T18-12.md`, `code-review.2027-01-01T19-09.md`, `code-review.2027-01-01T21-39.md`, `code-review.2027-01-02T00-30.md`)

---

## Executive Summary

Remediation cycle 4 changed the design of the Bash reader. The earlier cycles modelled Bash constructs one by one and read each exactly, and each review found a further construct that was read less strictly than Bash reads it. The cycle reverses the default: a new pure file, `ux-write-boundary-command-structure.ps1`, accounts for every character of a command text against a stated list of plain forms. A text of plain forms is read exactly by the existing lexical pass, shared scanner, and parser. Every other text, and a plain text on which the readers disagree, returns no target; its records come from three quote-blind texts (rule Q) that the parser reads with every unit opaque, so that a modelled write word at a command position and an output operator give an unresolvable record whatever the quote state. The entry hooks resolve the operands and words of such a text against the receipt store root (rule S).

The design closes F16, F17, and F18 as classes and not as single forms, because a substitution in a quoted span, an expansion beyond `${NAME}`, and an ANSI-C string are no longer read exactly at all. F19 and F20 are closed the same way. Probing by input class (598 texts) found no ordinary command text in which a modelled write command returns no target and no record, and no such text that the pre-cycle reader read and the head does not.

**What changed since the fourth review:** outside the feature folder, 30 files: the structure file in four locations (new, 339 logical lines), the parser file in four locations (493 to 498 lines; the body read removed, the blind read and the prefix rules of rule Q added), the entry hook in four locations (rule S), one line in each `core.json`, the four brief copies, and eleven test files (two suites new).

**Top 3 risks:**
1. Over-refusal during an active run. A read-only command in a text outside the plain forms is denied when the text holds a quoted write word at a blind command position or an output operator such as `2>/dev/null` (F22). The executor measured 79 ordinary commands of 21720 as newly refused.
2. The one substitution that the plain forms admit, the message heredoc, is read as a literal word, also where it is the operand of a modelled write command (F23). The form is not ordinary command text.
3. The quote-blind read is a finite set of three texts. The plan states that it found no further escaping text and that this is no proof that none exists; this review found none in 136 texts outside the plain forms.

**PR readiness recommendation:** **Ready** for the merge into the integration branch, with F22 and F23 recorded for a follow-up change and five criteria pending integration CI.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Resolved | `.claude/hooks/ux-write-boundary-command-structure.ps1`, `.claude/hooks/ux-write-boundary-command.ps1` (and their byte copies) | `Read-UxWriteBoundaryCommandStructure`; `Get-UxWriteBoundaryCommandBlindTarget` | F16. A quoted `$( )` is outside the plain forms, so the `case` rule of the lexical pass no longer decides where a quoted body ends. Each text of the finding returns an unresolvable record for its later command; the store text keeps the store path as an operand. | None. | The results that had to stay: `echo "$(echo in case)"; true` gives no record; a real case statement in a quoted body gives a record. | `policy-audit.2027-01-02T06-32.md`, Appendix B, table `F16 to F20` |
| Resolved | the same files | `$script:UxWriteBoundaryStructureLiveDollar`, `...QuotedDollar` | F17. `${` beyond `${NAME}` is outside the plain forms in every position. Each text returns an unresolvable record for the inner write command. | None. | `echo "${x:-$(cat src/main/a.ts)}"` gives no record. | Appendix B |
| Resolved | the same files | structure reader, line 279 | F18. `$'` and `$"` are outside the plain forms. Each text returns an unresolvable record for the later command. | None. | `$'rm' src/a.ts` also gives a record, through text 2 of rule Q. | Appendix B |
| Resolved | the same files | structure reader, lines 285 to 300 | F19 and F20. A backslash pair is plain only before a word character that is no digit, and a heredoc delimiter is plain only bare or in single quotes. Both texts return a record for `rm`. | None. | Fail-closed direction. | Appendix B |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1`, `.claude/hooks/ux-write-boundary-command-structure.ps1` (and their byte copies) | `Get-UxWriteBoundaryCommandBlindTarget`; rule Q | F22, new in cycle 4. The blind read cannot tell a quoted word from a live one, so a read-only command in a text outside the plain forms gives an unresolvable record, and a denial with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active, when the text holds a quoted write word at a blind command position (`grep -c "touch" "$(pwd)/x"`; none before the cycle) or an output operator (`cat "${F:-x}" 2>/dev/null`, `x="$(git rev-parse HEAD 2>/dev/null)"`; an exact target `/dev/null` and no denial before the cycle). The statement "a read-only command is not denied" in the help block, in DD-8 of `spec.md`, and in `qa-gates/ac-status.2027-01-02T05-54.md` holds only under the plan's definition of a read-only text (no modelled write word and no output operator in the blind texts). `READ_ONLY_REFUSED: 0` of the refusal-rate record uses that definition; the same record reports 39 of 4546 read commands, 38 of 1243 test commands, and 2 of 2094 git commands as newly refused. | In a follow-up change: state the limit in the help block and in DD-8 in the terms of the definition; weigh a rule for a redirection whose whole operand is the literal `/dev/null` in the blind texts, and a further plain form for `$` forms in double-quoted spans, each with Bash parse evidence, as the executor's self-review also suggests. Not required for the merge. | The direction is fail closed and applies only while a run is active. The coordinator's design direction accepts a higher refusal rate for a text with a write word or an output operator. The requirement R-C of `other/cycle-4-requirements.2027-01-02T01-34.md` (model the construct where an ordinary command is refused) was met only by recording the refusals by label, which the plan limits to two candidate forms. | Appendix B, table `F22`; `other/refusal-rate.2027-01-02T05-39.md` |
| Minor | `.claude/hooks/ux-write-boundary-command-structure.ps1` (and its three byte copies) | `Read-UxWriteBoundaryCommandStructure`, lines 235 to 239 (the message heredoc span written as the letter x) | F23, new in cycle 4. The message heredoc `"$(cat <<'WORD' ... )"` is the only substitution in the plain forms. Its span is written as a literal quoted word, and `$wordDollar` is not set for it. Where the span is the operand of a modelled write command, a redirection operand, or part of such an operand, the parser returns an exact target with a placeholder path (`rm "$(cat <<'EOF' LF src/a.ts LF EOF LF )"` gives the target `/w/xxxx...`), which is an ungoverned path, so the call is not denied during a run and a store path in the body is not seen. As the command word the span gives no record. The pre-cycle reader returned an unresolvable record for each operand text. AC-36 names a substitution operand of a modelled write command. | In a follow-up change: keep the span inert only as an argument of a command that is not modelled. Where the word that holds the span is an operand of a modelled write command, the operand of an output redirection, or the command word, read the text through rule Q, or give the operand the kind `substitution`. Add the wrappers `rm {P-as-message-heredoc}` and `echo fixture > {P-as-message-heredoc}` to the plain wrapper list with a `closed` expectation, and state the limit in the help block. | Not ordinary command text: a path or a command name written through a quoted heredoc does not occur in the idioms the form was admitted for (a commit message, a pull-request body, a `sed` script, which are read correctly). A deliberate evasion has simpler routes inside the stated limits (`eval`, a wrapper program). The finding is recorded because the pre-cycle reader denied the text and because the help block states that a substitution operand of a modelled write command is denied during a run. | Appendix B, table `F23` |
| Minor | `.claude/hooks/ux-write-boundary-command-scan.ps1` (four copies) | help block, lines 29 to 42 | The help block still says that the caller reads a returned body as a command text of its own and reads a body without its closer fail closed. The caller now treats every returned body as a disagreement and reads the whole text through rule Q. Reported by the executor's self-review. | Correct the two sentences when the scan file is next edited; the body functions are now reached only as a disagreement check and could be reduced then. | The plan excluded the scan file from the cycle. No behavior depends on the sentence. | `qa-gates/self-review.2027-01-02T06-14.md`; reading |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandPrefixWord`; `Get-UxWriteBoundaryCommandUncoveredForm` | F11 (carried forward). `timeout`, `stdbuf`, `eval`, `trap`, and similar wrappers are neither read through nor reported, and a shell that reads its program from a pipe (`echo "rm src/a.ts"` piped into `sh`) gives no record. | As in the third review. | Within `## Enforcement Limits`; the plan restates the limit. | `code-review.2027-01-01T21-39.md`; Appendix B, `Unchanged limits` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandValueOption` | F3 (carried forward). Write commands outside the modelled set are neither denied nor reported. | As in the first review. | DD-8 fixes the modelled set. | `code-review.2027-01-01T18-12.md` |
| Minor | `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | `Find-UxApprovalReceipt` | F4 (carried forward). Three parameters are not validated, and three private helpers are duplicated between the two modules. | As in the first review. | The lookup is read-only. | `code-review.2027-01-01T18-12.md`; file unchanged |
| Info | `.claude/hooks/ux-write-boundary-command.ps1`, `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | whole files | F15 (updated). The parser file has 498 of the 500 lines that the parity suite allows, and the Codex targets suite has 519 lines, above the guidance tier. | A later change to either file needs a split first. | No policy limit is exceeded. | Line counts in the policy audit |
| Info | `.claude/hooks/ux-write-boundary-policy.ps1` | `Get-UxWriteBoundaryPathClass`, lines 284 to 288 | A plain `rm -rf` of a parent folder of the receipt store root (`rm -rf ~/.drm-harness`) is classified by the store root and its children only, so it is not a receipt-store target. Unchanged since the first review; AC-38 names a target under the store root. | Weigh a directory-candidate rule for an ancestor of the store root in a follow-up change. | Outside the text of AC-38. | Appendix B, `Unchanged limits` |
| Info | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `Add-UxWriteBoundaryCommandOperandText` | F21 (carried forward). Operand labels of an unresolvable record are diagnostic text only. In a text outside the plain forms the labels now come from the blind texts (`touch "src/$(date).ts"` gives the operands `src/`, `date`, and `.ts`). | No change required. | No decision depends on the label, apart from rule S, which reads each label and each word against the store root. | Appendix B |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1` | dependency guard | F5 (carried forward). A dependency that fails to load denies every matched tool call. The structure file is one more such dependency. | No change. | Fail-closed is the convention of the harness. | Reading |
| Info | `.claude/settings.json` | PreToolUse matcher | F6 (carried forward). The dispatcher matcher admits `Skill`. | No change. | Required by DD-13. | Diff |
| Info | `evidence/other/live-session-verification.2027-01-01T18-05.md` | both checks | F7 (carried forward). The typed-command capture and the model-call denial are unverified in a live session. | The owner runs the two checks after the merge. | The spec excludes the checks from the completion conditions. | The record |
| Info | `evidence/other/orchestrator-deviations.2027-01-01T20-59.md`; `evidence/qa-gates/pester-final.2027-01-02T06-09.md` | DEV-1 to DEV-3; `## Refused wrapper` | F8 (carried forward, updated). Three executor deviations of earlier runs. Cycle 4 records one refused start of the full run through a script, followed by the direct launcher call that the refusal names. | The owner decides on the process consequences. | None changes the branch content or its evidence. | `policy-audit.2027-01-02T06-32.md`, `## Process Deviations Recorded for Owner Review` |

No file-size Warning: the largest covered file in the diff has 588 logical lines.

### Judgment of each observation against the spec

| Form | Blocking | Reason |
|---|---|---|
| F16, F17, F18 | Closed | Every text of the three findings returns a record; no result that had to stay changed to a missing record |
| F22: a read-only command refused in a text outside the plain forms | No | The denial is in the fail-closed direction, applies only while a run is active, and is the recorded consequence of the design that the coordinator directed. The pre-cycle head already refused 29 of 4546 read commands, and the earlier reviews accepted an unresolvable record for `echo "$(date)" > docs/log.md`. The statement of the limit is less exact than the behavior |
| F23: a message heredoc as the operand of a modelled write command | No | Not ordinary command text. The fourth review used the same test: F19 (a rare word form that the pre-cycle reader read) was not blocking, and F18 was blocking because an ANSI-C string with an apostrophe is documented quoting in ordinary use. The plain-forms list admits the form for commit messages and similar arguments, which are read correctly |
| `touch` in a quoted substitution on an ungoverned path is denied during a run | No | The moved row of both targets suites. A fail-closed record for a write in a text that is not read exactly; AC-36 and the verification section of the fourth-review inputs accept an unresolvable record there. Listed for owner confirmation in the feature audit |
| Wrapper programs, `eval`, a shell fed by a pipe, commands outside the modelled set | No | Within `## Enforcement Limits` and DD-8 (F11, F3) |

---

## Implementation Audit

### The structure reader

- `ux-write-boundary-command-structure.ps1` is a functions-only file with two functions. It imports nothing, dot-sources nothing, performs no I/O, and reads no environment variable. Its help block lists the eleven plain forms, the one shape `outside-plain-forms`, rules Q and S, the uncovered classes, and the DD-12 and DD-9 limit statements.
- The reader walks the text once. It keeps the state of one simple command (a command word was read; the next word is a redirection operand), a stack for parentheses, and at most one open heredoc. A word that holds a `$` form other than `$(` where a command word can stand is outside the plain forms, because Bash runs what the variable holds.
- Each form that the earlier findings concerned is refused at its first character: a backtick, `$'`, `$"`, `${` beyond `${NAME}`, `$((`, a substitution or a backtick in a double-quoted span, an escaped double quote, a line continuation, a `#` that is no comment start, `;;`, a vertical bar with an ampersand, `>` with a vertical bar, a brace, a subscript, `=~`, a control character, and a live character from U+0080 upward.
- A heredoc is plain only outside parentheses, one on a line, with a bare or single-quoted delimiter of word characters, and with a delimiter line that exists. With a bare delimiter the body may hold no backtick, no `$` before `(`, `{`, or `[`, and no trailing backslash. The probes confirm the Bash rules for the end of a body (a delimiter line with leading blanks or a trailing blank does not end it; `<<-` strips tabs only).
- The message heredoc is matched by one anchored expression and is admitted only when the span holds nothing before or after the substitution and no body line equals the delimiter word. The span is then written as the letter x in the text that the parser reads. This is the cause of F23.

### The blind read

- `ConvertTo-UxWriteBoundaryCommandBlindText` writes three texts without quote characters, heredoc operators, backticks, and brackets. Text 1 removes quote characters, so a word that Bash joins from quoted parts is one word. Text 2 writes each quote character as `;`, so a command after a quoted assignment value stands at a command position. Text 3 writes brackets as blanks.
- The parser reads each text with `-FailClosed`: every unit is opaque, every record has the kind `substitution`, the prefix rules (a) to (c) consume variable words and subscripted names and read each later write word after a trigger, and records of a later text that equal one of an earlier text are dropped.
- The probes of this review that were aimed at the blind read (a command word joined from quoted and expanded parts, an assignment value with a substitution and following text, a prefix word with a quoted option value, a command after a reserved word, in a case arm, in a function body, after an unterminated span) each gave a record. A command name that is split by an expansion or an ANSI-C string inside the word (`r$'m' src/a.ts`, `r${E}m src/a.ts`, `r"$E"m src/a.ts`) gives no record, at the head and at the pre-cycle commit alike; the name is not visible in the command text, which is the first uncovered class of the help block.

### The entry hooks

- `Get-UxWriteBoundaryEntryTarget` gains `-StoreRoot`. For each unresolvable record it resolves the operand against the envelope cwd and the profile path; a path in the store root is placed after the exact targets and before the other unresolvable targets, and the unedited policy file denies it with `UX_BOUNDARY_RECEIPT_STORE_WRITE` with and without a run. When the result holds a record, each word of the blind texts is resolved the same way.
- The cycle diff of the two entry hooks differs only in the call form that each runtime already used (`-ToolName` and `-ToolInput` on Claude, `-Payload` on Codex).

### Unchanged parts

The scan file, the policy file, both shared scanner files, the receipt library, the capture hooks, the typed-invocation hook, the gate helper, the registrations, and the publishers are unchanged in cycle 4 (`git diff 4aebeeedf..HEAD --stat`).

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Plain rows | `Get-UxBoundaryProbePlainWrapper` gives one wrapper per plain form; each is combined with nine write commands, nine read-only commands, and three paths (governed, ungoverned, store). A write expects the exact targets and a read-only command no record. 2592 rows, 0 differing in the final run |
| Excluded rows | `Get-UxBoundaryProbeExcludedForm` gives one fragment per excluded form, in the positions before, around, and beside a command. A write expects no target and a record of its command with the path as an operand; a read-only command expects no record. 2721 rows, 0 differing |
| Would a miss fail | Yes. A write row under an excluded fragment fails when no record of its command holds the path |
| Gap of the plain wrapper list | The message heredoc wrapper holds the form as an argument of `git commit` before a later command. No wrapper places it as the operand or the command word of a modelled write command (F23) |
| Gap of the excluded rows | No fragment holds a modelled write word or an output operator, as the plan states, and the read-only commands hold none in quotes. The rows therefore cannot show F22 |
| Bash comparison | `other/plain-form-bash-parse.2027-01-02T05-33.md`: 58 texts on Bash 5.2.37 by `bash -n` and a printed function definition, nothing executed, 0 differences. It covers one text per plain wrapper |
| Moved rows | As the plan lists. Each is a move from an exact target to an unresolvable record for the same command, apart from the row named in the judgment table |
| Fail-before evidence | Three records of Phase 1 of the cycle |
| Hygiene | No temporary file, no sleep, no environment read, and no process start in the added lines |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt store writes by agent tools | Denied at all times for a literal or `~/` operand in plain texts and in texts outside the plain forms (ten probe texts keep the store path as a target, an operand, or a word). Not seen where the path stands in the body of a message heredoc (F23) |
| Fail direction | A text that is not read exactly returns no target; a disagreement between the readers on a plain text is read through rule Q |
| Regression against the pre-cycle reader | None in 598 texts, apart from the texts of F23 |
| Over-refusal | F22; measured by the executor |
| Secrets, credentials, network | None in the diff. The refusal-rate records hold counts and labels only |
| Stated limits | Present in the help block of the structure file and in DD-8; two statements are less exact than the behavior (F22, F23) |

---

## Research Log

- Read in full: the structure file and the parser file; the Bash path and the decision tail of the entry hook; the path-class and target-code functions of the policy file; the cycle 4 requirements and design direction; the plan sections on rule S, the moved rows, the probe duty, the inventory, and the notes; the final-QC, coverage, criteria, and refusal-rate records; the self-review.
- Confirmed: `git diff 1fa1f5665..HEAD` lists only feature-folder paths; the copy hashes; the moved rows of the Claude targets suite; logical line counts.
- Ran: the evidence-location validator, and 598 parser probes in memory at the head and against the parser files of `4aebeeedf`.
- Parsed: the Pester coverage and JUnit files of the final run and the two lcov files.
- Not run: any test suite; any probe command; the entry hooks on the probe texts.

---

## Verdict

**Ready.** Blocking findings: 0. Findings F16, F17, and F18: resolved; F19 and F20: resolved by the design. Non-blocking findings: F22 and F23 (new), the stale help sentences of the scan file, F3 to F8, F11, F15, and F21 (carried forward). No remediation inputs were written.
