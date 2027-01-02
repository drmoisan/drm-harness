# Code Review: UX approval capture and write boundaries (#1327)

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`)
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327` at `4aebeeedf756353c4119506ebc44b82103353459`
**Review Type:** Fourth review, after remediation cycle 3 (previous sets: `code-review.2027-01-01T18-12.md`, `code-review.2027-01-01T19-09.md`, `code-review.2027-01-01T21-39.md`)

---

## Executive Summary

Remediation cycle 3 moved the operator scan into a new pure file, `ux-write-boundary-command-scan.ps1`, and added a lexical pass that runs on the command text before the shared scanner. The pass blanks comments, returns the body of each double-quoted `$( )` or backtick substitution and of each substitution in an expanded heredoc body, and the parser reads each body as a command text of its own. Every form that the third review listed under F13 now returns its target, F14 and F12 are corrected, and the results that had to stay unchanged did. The distribution of the new file is complete and its copies are byte-identical.

Probing by input class found that the class is not closed. Three forms of ordinary command text still return no target, no unresolvable record, and no uncovered form. One of them (F16) is a regression: the pass keeps a quoted body open after the word `case`, writes the rest of the command as spaces, and the fail-closed read of that text does not see the later commands.

**What changed since the third review:** outside the feature folder, 26 files: the scan file in four locations (new, 369 logical lines), the parser file in four locations (479 to 493 lines), the entry hook in four locations (3 lines each), one line in each `core.json`, the four brief copies, and nine test files (two suites and one case helper new).

**Top 3 risks:**
1. A later write command after a quoted substitution that holds the word `case` as an argument is not seen, including a write to the receipt store. The third-review head denied these commands (F16).
2. A substitution inside a parameter expansion in a quoted span, the usual spelling of a default value, is not read (F17).
3. A call that holds an ANSI-C string with an escaped apostrophe is not read from that string on (F18).

**PR readiness recommendation:** **Needs Revision** — F16, F17, and F18 are corrections in the lexical pass and in the fail-closed read of its caller.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Resolved | `.claude/hooks/ux-write-boundary-command.ps1`, `.claude/hooks/ux-write-boundary-command-scan.ps1` (and their byte copies) | `ConvertTo-UxWriteBoundaryCommandText`; `Get-UxWriteBoundaryCommandTarget`, lines 345 to 350 and 480 to 490 | F13, the forms the third review listed. Each of the eleven texts returns the operands of the inner command; nested bodies, bodies in an expanded heredoc, and bodies beside a redirection are read; read-only bodies and a quoted-delimiter message heredoc give no record. | None for these forms. The class is not closed; see F16 to F18. | Appendix B of `policy-audit.2027-01-02T00-30.md`, first two probe groups. | Probes; `ux-write-boundary-command.ProbeTable.Tests.ps1` |
| Resolved | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `ConvertTo-UxWriteBoundaryCommandText`, lines 278 to 287 | F14. `echo x >&$(cmd)`, the form with a blank, and the backtick form return one unresolvable redirection record and no target; the body is read as a command. | None. | Probes; rows R-005 and R-026. | Appendix B |
| Resolved | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `ConvertTo-UxWriteBoundaryCommandUnitToken`, lines 96 to 102 and 116 | F12. A backslash before a space or a tab keeps the operand whole (`rm src/a\ b.ts` gives `src/a b.ts`). | None. | Probes; rows R-006 and R-025. | Appendix B |
| Blocker | `.claude/hooks/ux-write-boundary-command-scan.ps1` (and its three byte copies); `.claude/hooks/ux-write-boundary-command.ps1` | `ConvertTo-UxWriteBoundaryCommandText`, lines 289 to 300 (the `case` stack) and 303 to 307; `Get-UxWriteBoundaryCommandTarget`, lines 481 to 490 (fail-closed read) | F16, a regression of cycle 3. Inside a quoted `$( )` body, the word `case` after a blank and before a blank, `;`, or `)` pushes the current depth, and the next `)` at that depth is taken as a pattern closer. When `case` is an argument (`echo case`, `grep -c case notes.txt`, `git log --grep case`), the body never closes: every character to the end of the command text is written as spaces, so the scanner no longer sees the later commands or a redirection of the enclosing command. The body is then read fail closed, but its text starts inside the body and still holds the closing `)"`, so the scanner reads the quote as an opening quote and the later commands are hidden inside it. Result: `x="$(echo case)"; touch src/a.ts`, `x="$(grep -c case notes.txt)"; rm src/a.ts`, `echo "$(echo test case)" > src/main/a.ts`, and `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval` return no record. Each returned its target or an unresolvable record at `e57ab81a3`. | Make the read of a body without its closer independent of the scanner's quote state: for example, when no `esac` follows, close the body at the first `)` that balances without the `case` rule and read the rest of the text as ordinary command text; or, in the fail-closed read, also read the text after each `)` and each quote of the body as command text and return an unresolvable record for every modelled command word and output operator found. Treat a `)` as a pattern closer only in pattern position (after `in` or `;;`). Add the position to the probe-table wrappers (a body that holds `case` as an argument, before a later command and beside a redirection of the enclosing command) and correct the scan-suite row `the word case without esac`, whose expected body text ends in `)"`. | AC-35 and AC-38 require a denial for a literal operand of a modelled command; these are plain top-level commands. The plan accepted an open `case` body as a false-positive cost on the stated ground that the read is then fail closed; the probes show that it is not. | Appendix B, table F16 |
| Blocker | `.claude/hooks/ux-write-boundary-command-scan.ps1` (and its three byte copies) | `ConvertTo-UxWriteBoundaryCommandText`, lines 215 to 219 (the `expansion` frame) | F17. Inside `${ }` every character up to the first `}` is skipped, so a `$( )` or a backtick body there is not returned, in a double-quoted span and for a quoted substitution inside an unquoted expansion: `x="${y:-$(rm src/a.ts)}"`, `echo "${y:-$(echo z > src/main/a.ts)}"`, `OUT="${OUT:-$(mkdir -p src/main/out && echo src/main/out)}"`, `echo ${y:-"$(rm src/a.ts)"}`, `echo "${arr[$(rm src/a.ts)]}"`, and the receipt-store form return no record. The unquoted spelling `x=${y:-$(rm src/a.ts)}` and the spelling with inner quotes inside outer quotes return the target. The form was not read before the cycle either. | In the `expansion` frame, open a body at `$(` and at a backtick as the `quote` frame does (a body inside an expansion that stands in a quoted span, or whose own text is quoted, is returned and blanked), and read quotes inside the expansion so that a `}` in a quoted word does not end it. Add the wrappers `FIXTURE="${FIXTURE:-$({C})}"` and `echo ${FIXTURE:-"$({C})"}` to the probe table. | The coordinator's addendum to the third-review inputs requires F13 closed for a substitution body in every position, nested included. A default value from a substitution is an ordinary spelling, and neither DD-8, `## Enforcement Limits`, the skill, nor the help blocks excludes it. | Appendix B, table F17 |
| Blocker | `.claude/hooks/ux-write-boundary-command-scan.ps1` (and its three byte copies) | `ConvertTo-UxWriteBoundaryCommandText`, lines 245 to 249 (single-quoted span) | F18. An ANSI-C string `$'...'` is read as a plain single-quoted span, which ends at the first apostrophe, and the shared scanner reads it the same way. With an escaped apostrophe inside (`$'it\'s'`), the quote state is inverted from that point: `echo $'it\'s'; rm src/a.ts`, `printf $'a\'b\n' > src/a.ts`, and `git commit -m $'Don\'t break'` followed by `rm src/a.ts` on the next line return no record. The form was not read before the cycle either. | In the lexical pass, read `$'` as a span that ends at the next apostrophe that no backslash precedes, and write each backslash pair inside it as two neutral characters in `Text`, so that the scanner sees a balanced span. Add the wrapper `echo $'fixture\'s'; {C}` to the group `Scanner state before a later command`. | The third-review inputs state that a form of the class "scanner state after quoted text, ..., an escaped quote, ... followed by a later modelled command" that returns no record is within the verification of F13 and is corrected in the same cycle. The string form is documented Bash quoting and is not an obfuscation. It is less frequent than F16 and F17. | Appendix B, table F18 |
| Minor | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `ConvertTo-UxWriteBoundaryCommandText`, line 250 (comment start) | F19, new in cycle 3. A `#` after an escaped blank is taken as a comment start, because the test reads the character before it and not whether that character was escaped: `echo a\ #b; rm src/a.ts` returns no record (target `src/a.ts` before the cycle), and `rm src/file\ #1.ts` returns the operand `src/file ` with a trailing space. | Do not start a comment when the blank before `#` is the second character of a backslash pair. May be corrected with F16 to F18. | A word with an escaped blank directly before `#` is rare, so this does not hold the merge by itself; it is a read that the pre-cycle code gave. | Appendix B, table `Other differences` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1`, `.claude/hooks/ux-write-boundary-command-scan.ps1` | `Get-UxWriteBoundaryCommandHiddenText`; rule H | F20, new in cycle 3. The shared scanner does not find the end of a heredoc whose delimiter is written with a backslash (`<<\EOF`), so the record is not balanced and rule H reads the body fail closed: a body line that starts with a modelled command word, or that holds `>`, gives an unresolvable record and a denial while a run is active. The lexical pass itself treats the delimiter correctly. Before the cycle the result was no record. | Pass the hidden text to the fail-closed read only when the lexical pass did not place it in a quoted-delimiter heredoc frame. Not required for closure. | The direction is fail closed and the spelling is uncommon (`<<'EOF'` is the usual one, and it gives no record). | Appendix B, table `Other differences` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandPrefixWord`; `Get-UxWriteBoundaryCommandUncoveredForm` | F11 (carried forward). `timeout`, `stdbuf`, `eval`, `trap`, and similar wrappers are neither read through nor reported. | As in the third review. | Within `## Enforcement Limits`. | `code-review.2027-01-01T21-39.md` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandValueOption` | F3 (carried forward). Write commands outside the modelled set are neither denied nor reported. | As in the first review. | DD-8 fixes the modelled set. | `code-review.2027-01-01T18-12.md` |
| Minor | `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | `Find-UxApprovalReceipt` | F4 (carried forward). Three parameters are not validated, and three private helpers are duplicated between the two modules. | As in the first review. | The lookup is read-only. | `code-review.2027-01-01T18-12.md`; file unchanged |
| Info | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `ConvertTo-UxWriteBoundaryCommandText`, lines 170 to 309 | F15 (updated). The split that F15 recommended was made. The lexical pass is a second reader of Bash quoting beside the shared scanner, and the two disagree in places (the `case` rule, `${ }`, a quoted span inside a body). Each disagreement is a place where text can be hidden from both. The parser file has 493 of the 500 lines that the parity suite allows, and its suite has 493. | State in the help block, for each frame kind, what the shared scanner sees for the same text. A later change to the parser file or its suite needs a split first. | Four review cycles have each found input classes in this code path. No policy limit is exceeded. | Reading; line counts in the policy audit |
| Info | `.claude/hooks/ux-write-boundary-command-scan.ps1` | `Add-UxWriteBoundaryCommandOperandText` | F21. Two residual limits that the executor reported were judged: the operand label of an unresolvable record keeps the blank form when two tokens of one command have the same blank form (`rm "$(aa)" "$(bb)"`), and when the operand is part of a token. The record count, the command, the kind, and the denial are unchanged; only the label in the deny text is less exact. | No change required. | The label is a diagnostic text; no decision depends on it. | Appendix B, `Label limits` |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1` | dependency guard | F5 (carried forward). A dependency that fails to load denies every matched tool call. The scan file is a fourth such dependency. | No change. | Fail-closed is the convention of the harness. | Reading |
| Info | `.claude/settings.json` | PreToolUse matcher | F6 (carried forward). The dispatcher matcher admits `Skill`. | No change. | Required by DD-13. | Diff |
| Info | `evidence/other/live-session-verification.2027-01-01T18-05.md` | both checks | F7 (carried forward). The typed-command capture and the model-call denial are unverified in a live session. | The owner runs the two checks after the merge. | The spec excludes the checks from the completion conditions. | The record |
| Info | `evidence/other/orchestrator-deviations.2027-01-01T20-59.md` | DEV-1 to DEV-3 | F8 (carried forward). Three executor deviations from the rule on refused actions in earlier runs. Cycle 3 records none. | The owner decides on the process consequences. | None changes the branch content or its evidence. | `policy-audit.2027-01-02T00-30.md`, `## Process Deviations Recorded for Owner Review` |

No file-size Warning: the largest covered file in the diff has 588 logical lines.

### Judgment of each miss against the spec

| Form | Blocking | Reason |
|---|---|---|
| F16: a later command after a quoted body that holds `case` as an argument | Yes | The later command is a plain modelled command with a literal operand (AC-35), or a receipt-store target (AC-38). No limit statement covers it, the form is ordinary (`grep case`, `echo case`), and the pre-cycle code read it |
| F17: a substitution inside `${ }` in a quoted span | Yes | Same class as F13: the command text holds the literal operand, the unquoted spelling is read, and the addendum names every position. The default-value spelling is ordinary |
| F18: an ANSI-C string with an escaped apostrophe | Yes, with lower frequency | Named by the probe duty of the third-review inputs (an escaped quote before a later command). Documented quoting, not an obfuscation |
| F19: an escaped blank directly before `#` | No | Rare word form; recorded because the pre-cycle code read it |
| F20: `<<\EOF` body read fail closed | No | Over-blocking in the fail-closed direction on an uncommon delimiter spelling |
| `echo "$(date)" > docs/log.md` gives an unresolvable record | No | Unchanged since the first review; the record is the existing `Opaque` rule |
| Wrapper programs, `eval`, commands outside the modelled set | No | Within `## Enforcement Limits` and DD-8 (F11, F3) |

---

## Implementation Audit

### The split

- `ux-write-boundary-command-scan.ps1` is a functions-only file with six functions. It imports nothing, dot-sources nothing, and reads no environment variable; it calls `ConvertTo-CommandLineToken`, `Read-CommandLineHeredocHeader`, and `Read-CommandLineHeredocBody` of the shared scanner files, which every caller loads first.
- Each entry hook loads it with a guarded dot-source in the single-statement form of the neighbouring lines, after `hook-command-scanner.ps1` and before `ux-write-boundary-command.ps1`. `hook-dependency-guard-completeness.Tests.ps1` reports 0 failures in the confirmation pass.
- Each entry hook passes `-CommandText $command` in place of `-Segment @(Read-CommandLineSegment ...)`. No other line of the entry hooks changed.
- The four copies of the scan file, of the parser file, and of the policy file have one SHA-256 each. Each entry hook equals its bundle copy. Each `core.json` gains one line directly after the parser file. The four brief copies are identical and name the scan file in the boundary item and "the three UX write boundary twin files" in the parity-suite line.
- The parity suite pins the scan file in its twin rows (hash and the 500-line bound), in both manifest loops, and as a brief line row; the identity suite and the skill-contract suite name it.

### The lexical pass

- Frames: command text, a `$( )` body, a double-quoted span, a parameter expansion, and a heredoc body. A backslash pair is skipped in every frame that is iterated; a single-quoted span and a quoted-delimiter heredoc body are skipped whole.
- Comments are blanked only outside a body; inside a body the comment is skipped for the depth count and the body text is returned unchanged, so the second read blanks it.
- Only the outermost body is returned; the caller reads it with `-CommandText`, which finds nested bodies. The recursion ends because each body text is shorter than its enclosing text.
- A heredoc inside a body is registered in a list that belongs to the function and not to the frame. A `<<` inside quoted arithmetic (`"$((1<<2))"`) therefore registers a header that is consumed at the next line feed of the enclosing command text, and the lexical pass then treats the following lines as a heredoc frame. The probes `echo "$((1<<2))"` followed by `rm src/a.ts` on the next line, and `echo $((1<<2))` followed by a quoted body on the next line, return a target, because the blanked text no longer holds `<<` in the first case and rule H reads the hidden text in the second. No miss was found here; the shared list is a fragile point.
- Defects: F16 (the `case` stack), F17 (the `expansion` frame), F18 (the single-quoted span after `$`), F19 (the comment start).

### The parser

- With `-CommandText`, the function runs the pass, reads its text with the shared scanner, processes the records as before, then reads each body with the directory-change state that the enclosing text has at its end. A body without its closer, and text that an unterminated heredoc hides, are read with `-FailClosed`, which turns each target into an unresolvable record.
- With `-Segment` alone the behavior is that of the third-review head; the two cases of the parser suite that pass records are unchanged.
- The `Opaque` handling of the enclosing record is unchanged, and the operand label of an unresolvable record is restored to its written form where one token holds one blank form.

### Unchanged parts

The receipt library, the capture hooks, the policy file, the typed-invocation hook, the gate helper, the registrations, and the publishers are unchanged since the first review; the merge commit and the cherry-picked comment change were audited in the third review.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Probe table derivation | `Get-UxBoundaryProbeRow` builds 72 wrappers by 17 commands by 2 paths (2448 rows). The expected result of a row is computed from the wrapper mode and the wrapper's own records by the five rules of the plan; no row holds a hand-written result. The wrapper list equals the list of the plan (17, 8, 12, 4, 10, 2, 3, 10, and 6 wrappers per group) |
| Would the full-table case fail on a miss | Yes. `Test-UxBoundaryProbeRow` compares the ordered target operands and the ordered command and kind pairs with the expected lists, and requires no uncovered form; the case asserts that the list of differing ids is empty, and separately the row count and id uniqueness. A `closed` row requires no target and at least one unresolvable record of the command |
| Fitted to the code | Not found. The modes `closed` and `open` are the plan's stated dispositions for the arithmetic and unquoted-backtick positions. The regression id list holds the 36 rows that differed against a draft, and the evidence states that the code was corrected and no expected result was edited (`other/probe-table.2027-01-01T23-19.md`) |
| Gap of the table | The wrapper list holds no body with `case` as an argument before a later command, no `${ }` that holds a substitution, and no ANSI-C string. The read-only command list holds no command with the word `case`. These are the classes of F16 to F18 |
| A row that pins a defect | Scan suite, `marks the body of <Form> as not terminated`, row `the word case without esac`: the expected body text is `echo case; touch src/fixture.ts)"`, that is, the text with the closing quote that inverts the scanner's quote state |
| Negative cases | Stated rows and targets rows for a read-only body, a revision lookup, a message heredoc, single-quoted text, a comment, and an ungoverned path |
| Fail-before evidence | Four records for P2-T1 to P2-T4; 578 rows of the table differed before the correction |
| Existing rows | None removed or weakened |
| Hygiene | No temporary file, no sleep, no environment read in the added lines |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt store writes by agent tools | Denied at all times for visible targets; not denied for `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval` (F16, regression) and for the form of F17 |
| Fail direction of the new paths | A body without its closer and heredoc-hidden text are read fail closed, but the fail-closed read of an open `case` body does not reach the commands after the closing quote (F16) |
| Over-blocking of the new pass | None found in about 50 read-only, commit-message, and ungoverned-path texts. Two new denials in the fail-closed direction: a backtick pair in an expanded heredoc body (correct, the shell runs it) and a `<<\EOF` body (F20) |
| Secrets, credentials, network | None in the diff |
| Stated limits | The help blocks state the lexical rules. They do not state the forms of F16 to F18 |

---

## Research Log

- Read in full: both twin source files of the cycle, the probe-table case helper and suite, the remediation inputs with the addendum, the cycle 3 plan, the gate, coverage, and confirmation records, the probe-table and recheck records, and the deviation record.
- Confirmed: `git diff 761d3d1fb..HEAD` lists only feature-folder paths; the copy hashes; the manifest and brief diffs; logical line counts.
- Ran: the evidence-location validator and 269 parser probes in memory at head, of which 20 were repeated against the parser files of `e57ab81a3`.
- Parsed: the Pester coverage and JUnit files of the confirmation pass and the two lcov files.
- Not run: any test suite; the entry hooks on the forms of F16 to F18.

---

## Verdict

**Needs Revision.** Blocking findings: 3 (F16, F17, F18). Findings F14 and F12 and the listed forms of F13: resolved. Non-blocking findings: F19, F20, and F21 (new), F3 to F8, F11, and F15 (carried forward). Remediation inputs: `remediation-inputs.2027-01-02T00-30.md`.
