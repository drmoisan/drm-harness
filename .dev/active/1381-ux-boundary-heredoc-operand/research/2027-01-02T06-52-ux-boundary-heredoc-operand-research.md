# Research: message heredoc as a write operand (Issue #1381)

- Requirements: `## Acceptance Criteria` of `../issue.md`. Basis: reading of the files named below. No command or test was run.
- SPAN is `"$(cat <<'WORD' ... WORD )"`; SPAN(x) is a span whose body is x. STRUCT, CMD, SCAN, and ENTRY are `ux-write-boundary-command-structure.ps1`, `ux-write-boundary-command.ps1`, `ux-write-boundary-command-scan.ps1`, and `enforce-ux-write-boundary.ps1`.
- "Measured" marks a result of the orchestrator's scratch prototype. Every other result is from reading and needs a test.

## Root Cause
`Read-UxWriteBoundaryCommandStructure` overwrites each character between the quotes of SPAN with `x`. The text stays resolved, so CMD reads an ordinary word and `Resolve-UxWriteBoundaryCommandOperand` joins it to the cwd. Rule S does not help: an exact result has no record and no `Word` list, and ENTRY tests `Word` only when a record exists.

## Recommended Design
1. STRUCT writes the span with `$` instead of `x`, at the same length.
2. STRUCT gets a pure helper, for example `Test-UxWriteBoundaryCommandSpanOperand`. Inputs: command word, arguments, redirection operands, prefix word with an unmodelled option (or null), and modelled command names. Output: true when the whole text must be read blind. **This helper is the one place that holds the scope choice (which positions count).**
3. CMD moves its `$lexical -and $rawWord.Contains('$')` line below `$argument = ...` and adds `-or` the helper. The result is `Get-UxWriteBoundaryCommandBlindTarget` on the original text. CMD stays at 498 lines; the parity limit is 499.

Positions that count:

| Position | Counts |
|---|---|
| A redirection operand (`$redirect`; not `$fed`, which holds input words) | always |
| An argument after a prefix word with an unmodelled option | always, because the command word is unknown |
| An argument of a modelled command other than `sed` | always, option values included |
| An argument of `sed` with an in-place option | yes, except the sed script: the value of `-e`, `-f`, `-l` or their long forms (separate, attached, or inline), or the first operand when no script option exists |
| A command word | the existing `$` check |
| Any other argument | no |

- Detect the span with `\${15}`, not with `Contains('$')`. Otherwise `rm $NAME` would change from kind `variable` to the blind result, and `marks a variable as unresolvable` would fail.
- Compare the command name without letter case. `UxWriteBoundaryCommandValueOption` is a PowerShell hashtable literal, so `ContainsKey('RM')` is true today.
- Use operators and .NET methods only in the helper; see `imports nothing and performs no I/O` below.
- The blind read must cover the whole text, not add one record of kind `substitution`: rule S sees a store path of the body only through `Word`.
- The blind read uses `-Segment`, so `$lexical` is false there and no recursion occurs.

**Alternative considered: decide in the structure reader.** It already tracks the command word and the redirection operand. It knows no modelled command, option value, or sed script position, so those tables and rules would be copied from CMD. Rejected.

**Span in every position: rejected.** A commit message with a `Co-Authored-By: Name <mail>` trailer would be read blind, its `>` taken as a redirection, and the commit refused during a run (issue, `## Suspected Cause / Notes`). AC-4 forbids this.

**AC-1 wording.** `sed -i SPAN src/a.ts` keeps the exact target `src/a.ts` (measured). The span is the script, so no path is hidden. The plan should state that AC-1 excludes the sed script.

## Placeholder Character `$`

| Step | Effect of a run of `$` between double quotes |
|---|---|
| Structure reader | It matches on the source, not on the rewritten text, so its own dollar rules never see the run |
| Lexical pass | In a quoted span only `${`, `$(`, a backtick, a backslash, and `"` act. The run ends at `"`, so neither pair forms |
| Scanner | `HasLiveSubstitution` needs `$(` or a backtick; neither occurs. The masked text is blanks |
| Unit tokens | Copied unchanged; the quotes go |
| Prefix reading | The `$NAME` rule applies only under `-FailClosed`. `X=SPAN` is still an assignment. In an option such as `-SPAN`, `$` is in no table, so the option is unmodelled |
| Resolve operand; uncovered forms | Kind `variable`, normally not reached because the helper routes first. Flag and suffix comparisons are unchanged; only the displayed `Text` shows `$` instead of `x` |

- Control characters: reading places the cause in `ConvertTo-UxWriteBoundaryCommandUnitToken` of SCAN, not in the lexical pass or the scanner. It turns U+0002 into a space, and U+0001 is its marker for an input operator.
- User text: the shortest span has 15 characters between the quotes (one-letter WORD, empty body), so every span matches `\${15}`. User text with 15 or more `$` in a counted position is also read blind. It already gave a `variable` record there; the other targets of that text now become records too. This is the strict direction. In other positions nothing changes.

## Forms for the Search of AC-5

"Hidden" means that the reader gives an exact or empty result although the text holds the path or the write command.

| Form or position | Expected result | Hidden |
|---|---|---|
| characters; comment; backslash-pair (`rm a\ b`); parentheses (subshell, case pattern) | Control character: outside the forms; comment: runs nothing; pair: exact, one operand; parentheses: the inner command is read | no |
| word: glob, `~user` | Record `glob` or `variable` | no |
| single-quoted, double-quoted as operand or command word (`'rm'`, `r''m`) | Quotes are removed; exact | no |
| quoted program text (`awk '...'`, `sed 's/a/b/w FILE'`, `eval`, `timeout 5 rm`) | None, or the uncovered form | existing limit; the text is not replaced |
| dollar: operand, redirection, command word | Record `variable`, or blind | no |
| operators `<>` `>&` `&>` `&>>` with SPAN | `<>` is read as `>`; routed | no, after the fix |
| `<`, `<<<`, `<&` with SPAN; heredoc body | Input, no target; `bash <<EOF` gives `script-file`; `cat <<EOF` piped into `sh` is a known limit | no |
| **H1: live `$( )` as the operand, or before it: `rm $(echo STORE/f)`, `rm $(echo x) STORE/f`, `echo x > $(echo STORE/f)`** | Record with an empty operand and no `Word`. Refused with a run; **the store path is not refused without a run** | **yes, not covered** |
| **H2: live `$( )` attached to a redirection operand: `echo x > src/ma$(echo in/a.ts)`** | **Exact target `src/ma`, no record**; the redirection loop does not test `$openEnded` | **yes, not covered** |
| **H3: literal store path after an unmodelled prefix option: `sudo -s rm STORE/f`** | Record with the operand `-s` and no `Word`; the store path is not refused without a run | **yes, not covered** |
| message-heredoc as operand, redirection operand, or whole command word | Routed (measured) | no, after the fix |
| message-heredoc as part of a name: SPAN(r)`m src/a.ts` | Blind, but `rm` never appears as one word: no record | yes; same limit as `"$(echo r)"m` |
| message-heredoc as part of a store path: `rm ~/.drm-harness/`SPAN(ux-approval/f) | Record, so refused with a run; no single word is in the store, so not refused without one | partly; same limit |
| `sed` SPAN(-i) `s/a/b/ src/a.ts` | No record (measured). `sed $(echo -i) ...` and `sed $X ...` also give none | yes; the option is hidden, not the path |
| SPAN in `X=SPAN; rm $X`, `for f in SPAN`, `cd SPAN &&`, `env -C SPAN`, `bash -c SPAN`, `xargs SPAN` | Record or uncovered form (measured). As a `git` or `npm` subcommand the uncovered report is lost; that class is never denied | no |

**Corrections for AC-5** (confirm each with a failing test first):
- H1 and H3: when a resolved text yields a record of kind `substitution`, return the same records plus `Word` from `Get-UxWriteBoundaryCommandBlindTarget`. Do not replace the records: the probe rows of `unquoted-redirection-operand` and `descriptor-join` pin the exact inner targets. This adds one return line, so CMD becomes 499 lines, the maximum. Side effect: a read of a store path in the same text is refused without a run, as in every blind text today.
- H2: in the redirection loop, treat an operand as `substitution` when `$openEnded` holds, the operand is the last token of the unit, and `RawText` does not end in a blank. `echo x > a.ts $(date)` then stays exact. This edits existing lines only.
- Partial names, partial store paths, and the hidden `sed` option: state them as limits in the help block. AC-2 says "a word that holds it", so the plan must record that SPAN(r)`m` goes through rule Q but gives no record. `/bin/`SPAN(rm) does give one (measured).

## Existing Tests
Under `tests/scripts/claude-hooks/` unless named. No test that lists the functions of STRUCT or CMD was found.

| Test | Disposition |
|---|---|
| structure: `writes the span of a message heredoc as one quoted word of the same length` | Update: `'x'` becomes `'$'` |
| structure: `imports nothing and performs no I/O` (the only command called is `ConvertTo-UxWriteBoundaryCommandBlindText`) | Unchanged if the helper calls no cmdlet or function and uses no `ForEach-Object` or `Where-Object` |
| structure: `returns <Field> for <Form>` (five fields), `states <Item> in the help block` | Unchanged: keep the fields and the label `- message-heredoc:`; add a help row for the new rule |
| structure: `holds the reserved words and the prefix words of the command file` | Unchanged; pass the modelled names as a parameter, not as a third copied list |
| PlainForms: `reads a plain text fail closed when the command word of a resolved structure holds a variable` | Unchanged; the moved check still fires |
| PlainForms: `returns the words of the blind texts for <Form>` (a plain text has no `Word`) | Unchanged if `Word` is added only with a `substitution` record |
| PlainForms: plain row `form-message-heredoc`; ProbeTable: wrapper `message-heredoc` and `a message heredoc that names rm` | Unchanged; the span is an argument of `git`. Row counts are pinned, so add no wrapper |
| Targets (both runtimes): `a message heredoc that names rm` gives no output | Unchanged; covers AC-4 without a trailer |
| command: `marks <Kind> as unresolvable`, `marks a redirection as unresolvable when its operand is <Form>` | Unchanged; H1 to H3 keep these records |
| Parity: `keeps <Twin> below 500 lines`, `AC-41 has one hash for <Twin> in every location`; `codex-hooks/cross-tree-helper-identity.Tests.ps1`; `claude-runtime/ux-approve-skill-contract.Tests.ps1` | Unchanged; copy each file to all four locations and keep the limit statements |

## Placement of New Cases

| File (lines) | New cases |
|---|---|
| `ux-write-boundary-command-structure.Tests.ps1` (279) | Helper decisions, one row per position; the help row |
| `ux-write-boundary-command.PlainForms.Tests.ps1` (281) | SPAN rows of AC-1, AC-2, and AC-4 (trailer, pull-request body, read-only), H1 to H3, the unchanged `sed` and here-string forms. Both copies run here |
| `enforce-ux-write-boundary.Tests.ps1`, Claude (386) and Codex (402) | AC-3: a protected path with a run; a store path with and without a run; a commit with a trailer. The fixture helpers already exist, so no new file is needed |

Do not use `ux-write-boundary-command.Tests.ps1` (490) or the two Targets files (487 and 519).

## Refusal-Rate Measurement (AC-6)
- Write a new SCRATCH script with the #1327 definitions: distinct Bash command strings of the local session transcripts, compared by SHA-256; refused means one or more unresolvable records; nothing is executed.
- Take one in-memory snapshot. Classify it with the old reader (the scanner, heredoc helper, SCAN, STRUCT, and CMD from the base commit, written to SCRATCH) and with the new reader, each in its own process because the function names are equal.
- Report two populations. (a) Entries up to 2027-01-02T04-45 UTC, the time of the #1327 snapshot. If the count is 21720 and the old reader gives 2557, the new figure is directly comparable. If not, state both differences and compare old with new only. (b) All entries.
- Record `COMMANDS`, `REFUSED_OLD`, `REFUSED_NEW`, `NEWLY_REFUSED`, `NO_LONGER_REFUSED` (expected 0), and newly refused counts by cause (SPAN, H2) and by ordinary class. Commit no command text. H1 and H3 add no record, so they do not move this rate.

## Pre-Mortem
- Review checklists: a reviewer may read AC-1 as covering the sed script, or AC-2 as covering a partial name; the plan states both dispositions and the help block lists the limits.
- Coverage: each branch of the helper needs a row; the PowerShell line threshold is 85 percent and there is no branch gate.
- Mirror parity: STRUCT and CMD each have four copies; copy them in the task that edits them and run the parity and identity tests.
- File size: CMD reaches 499 of at most 499 lines with H1 and H3; any further line must replace one.
- Test isolation: the new cases call pure functions or the existing in-memory seams; they use no files and no global state.
- CI-only behavior: both hook folders also run on Linux; use forward-slash fixture paths and line feeds written in the strings.
- Evidence: fail-before runs are needed for SPAN and for H1 to H3, because H1 to H3 rest on reading only; artifacts go under `evidence/<kind>/` without transcript content.

research-path: .dev/active/1381-ux-boundary-heredoc-operand/research/2027-01-02T06-52-ux-boundary-heredoc-operand-research.md

## Orchestrator Addendum (2027-01-02)

H1, H2, and H3 were measured on the current reader and hold: H1 and H3 give records without a `Word` list, and H2 gives the exact target `/w/src/ma` with no record. `echo x > a.ts $(date)` gives the exact target and has to keep it. SPAN(r)`m src/a.ts` and `r`SPAN(m)` src/a.ts` give no record before the change and none with the prototype, although the prototype reads them blind.

Settled for the plan, where the text above or the document review leaves a choice:

- In a text of plain forms, a command word that holds the span always gives a record. When the blind texts give none, one record of kind `substitution` is added. Limit found at preflight: where no command word is read (a text outside the plain forms, or a word after a prefix word with an option that is not modelled), a split name or a body that names no modelled command gives no record, as today.
- An option value that names no write target (`touch -d`, `touch -r`, `mkdir -m`, `cp -S`) does not count, because AC-1 names operands. The target-directory option of `cp` and `mv` counts in every spelling, and so does a `cp` source.
- The `sed` script, a `sed` without an in-place option, and a store path split between literal text and the span are stated as limits or exclusions in the help block. The split store path still gives a record during a run.
