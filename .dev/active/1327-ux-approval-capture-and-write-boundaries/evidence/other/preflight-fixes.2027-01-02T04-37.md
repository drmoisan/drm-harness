# Preflight Fixes - remediation-plan.2027-01-02T03-04.md (second, confirming preflight of the plain-forms plan)

Timestamp: 2027-01-02T04-37
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-02T03-04.md
Command: plan validation through the MCP validator and `python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` after the fixes
EXIT_CODE: 0
Output Summary: 6 fixes made in place, all in the strict direction, in `### Rule Q`, `### Rule S`, `### Existing rows whose expected result changes`, the inventory (row PF-006 added, row PF-003 relabelled), and `## Open Questions / Notes`. No task was added, removed, split, or reordered, no task's file set changed, and no existing test row moves.

## Method

- Bash evidence is parsing only: each marker text stands in the body of a function that is never called, with an empty `PATH` and an empty `SCRATCH` folder as the working directory, and `bash -n` and the printed definition (`declare -f`) are read. Bash 5.2.37. Case files and scripts were under `SCRATCH` and are deleted. No probe command ran; no probe target stood in shell text.
- Reader evidence is an in-memory call of `Get-UxWriteBoundaryCommandTarget -CommandText` of the `.claude/hooks` copy at the current head, on synthetic fixture texts.
- The result under rule Q "as written" is derived by reading the rule text of the plan before this record; no code for rule Q exists yet.
- In the tables, `{N}` is a line feed and `STORE` is `~/.drm-harness/ux-approval`.

## Bash parse evidence

| Marker text | Bash |
| --- | --- |
| `X='a&b'c\ 1 marker_cmd one` | one command `marker_cmd one` after one assignment word (`bash -n` passes; the definition prints the line unchanged; the control `fixture.x=(a) marker_cmd one` is a syntax error and `X='a&b'c\ 1 marker_cmd one; Y=(a)` is not) |
| `fixture[";]="]=1 marker_cmd one` | one assignment word and one command; with the value `(a)` in place of `1` the text still passes `bash -n`, which it does only for an assignment word |
| `fixture[1{N}+2]=x marker_cmd one` | one assignment word whose subscript holds the line feed, and one command (same control) |
| `fixture[1;2]=x marker_cmd one` | one assignment word and one command (same control) |
| `# c\{N}marker_cmd -rf \{N}marker_path` | the comment line continues nothing; `marker_cmd -rf marker_path` is one command |
| `marker_a # c\{N}marker_b\{N}_tail one` | two commands: `marker_a` and `marker_b_tail one` |
| `echo x >&"$(marker_cmd one)"` | one command with a redirection whose operand is the substitution |
| `case x in (a) true; (b) marker_cmd one; esac` | syntax error near `marker_cmd`: a second arm needs `;;` |
| `case x in (a) true ;; (b) marker_cmd one; esac` | two arms |

## Fix 1: rule (c) of rule Q, trigger to the end of the blind text

Defect class: a regression against the current result that the strict-side rule closes (an unresolvable text in which a write word that Bash runs gives no record in any blind text).

| Fixture text | Current reader | Rule Q as written |
| --- | --- | --- |
| `X='a&b'c\ 1 rm src/main/fixture.ts` | exact target | no record: the quoted `&` ends the unit in texts 1 and 3, the quote ends it in text 2, and rule (c) applied inside the unit of the assignment word only |
| `X='a;'npx\ 1 rm src/main/fixture.ts` | exact target | no record, same reason |
| `echo fixture >&"$(rm -rf STORE)"` | exact target for `rm` and one unresolvable redirection record | the join of the `&` record makes `rm` the operand of the operator in text 3, and the operand word was not among the "later words" |

Change: a trigger (an assignment word, a prefix word, a redirection operator, or a word that starts with `#`) now holds from its place to the end of the blind text, in its unit and in every later unit, and the operand word of a redirection is one of the words read. A write word with no trigger before it, at no command position, still gives no record, so the row `grep for the word rm with a following input redirection, beside an ANSI-C string` of R-016 keeps its result. A unit with an uncovered `find` exec or `xargs` record adds no record by this rule (AC-40 and the two `find` rows of `CMD`).

## Fix 2: rule (b), a word that holds `]=`

Defect class: as fix 1, label `character` (subscript).

| Fixture text | Current reader | Rule Q as written |
| --- | --- | --- |
| `fixture[";]="]=1 rm src/main/fixture.ts` | exact target | no record: the quoted `;` cuts the subscript from its name in texts 1 and 3, and the removal of text 2 ends at the quoted `]=` |
| `fixture[1{N}+2]=x rm src/main/fixture.ts` | no record | no record (the removal of text 2 is on one line) |
| `fixture[1;2]=x rm src/main/fixture.ts` | no record | no record |

Change: a word that holds `]=` or `]+=` is consumed as an assignment word. The second and third text give no record today, so for them the change is stricter than today.

## Fix 3: text 3 keeps a `#` line apart, and a `#` word is a trigger

Defect class: as fix 1, label `continuation`.

| Fixture text | Current reader | Rule Q as written |
| --- | --- | --- |
| `# c\{N}r\{N}m src/main/fixture.ts` | exact target | no record: texts 1 and 3 join the comment line to `r` and `m`, which gives the word `crm`; text 2 keeps `r` and `m` apart |
| `# c\{N}rm -rf \{N}STORE` | exact target (store) | a record for `rm` from text 2 without the store operand, so no denial with no run |
| `echo $'x' # note \{N}rm -rf \{N}STORE` | exact target (store) | as the row above |

Change: in text 3 a backslash before a line feed is joined only when no `#` stands before it on its line at the start of the line or after a character that is no letter and no digit; otherwise it is a blank and the line feed stays. A word that starts with `#` is a trigger of rule (c), which covers a write word that stands behind a joined comment line in text 1. The sentence that backslashes are read in pairs from the left is added, because the rule text did not state it.

## Fix 4: word read of rule S

Defect class: as fix 1, for the store operand with no run.

| Fixture text | Current reader | Rule Q and rule S as written, with fixes 1 to 3 |
| --- | --- | --- |
| `# c\{N}rm -rf "a #" ~/.drm-harness/ux-\{N}approval` | two exact targets, one of them the store folder | a record for `rm`, and no record that holds the store operand: text 1 has the word `crm`, and texts 2 and 3 keep the two halves of the path apart |
| `rm "$(x)" "a #b" \{N}STORE` | unresolvable records, the store path among them | with fix 3, text 3 no longer joins the last line |

Change: the result of an unresolvable text carries the new field `Word` (the words of the three blind texts); when the result holds one or more unresolvable records, the entry gives one more store target for each word of the class `receipt-store` that no record has as its operand. No existing field changes, and a text without a record is not affected. The accepted over-denial is stated in `### Rule S`.

## Fix 5: row PF-003 relabelled

Defect class: inventory row names a text that Bash does not parse. `rm in the second arm of a case statement with parenthesized patterns` with no `;;` is a syntax error (table above); the row now names the only arm.

## Fix 6: notes, per-label table, and row PF-006

Defect class: prose and inventory that follow fixes 1 to 4. The per-label table of `### Rule Q` names the new rules under `character`, `hash`, `quote`, `dollar`, `backslash`, and `continuation`; `### Existing rows whose expected result changes` gains the paragraph `Second preflight`; the note on the accepted over-denial of rule (c) states the wider rule; the note on kept limits states that `$x -n rm <path>` now gives a record; and the row PF-006 (owners P1-T1, P1-T2, P1-T3, P2-T1, P2-T2) names the new cases.

## Kept limits, confirmed unchanged from the current reader

| Fixture text | Current reader |
| --- | --- |
| `timeout 60 rm src/main/fixture.ts` | no record |
| `$x -n rm src/main/fixture.ts` | no record (a record after the change) |
| `$x'rm' src/main/fixture.ts` | no record (a record after the change, from text 2) |
| a message heredoc span as the command word before `rm` | no record |
| `find src -name fixture.ts -exec rm {} \;`, also behind `env FIXTURE=1` | one uncovered record `find-exec`, no other record |

## Existing rows

No existing row moves. Checked by reading: the `gives no output` rows of `CT` and `XT` (the two suites hold the same fixture texts apart from one `sed` row that only `CT` has), the no-record rows of `CMD`, the stated rows of `PT` with an exact record list, and the read-only commands and inert wrappers of `PC`. The counts of the plan stand: 72 wrappers, 2448 rows, 23 plain wrappers, 35 + 4 + 2 changed wrappers with 682 derived rows, and 28 stated rows or cases (4 in `PT`, 4 in `CMD`, 10 in `CT`, 10 in `XT`).

## Limits of this check

The strict-direction check was made by reading the rule text against the Bash parse output and the current reader, label by label. It is no proof that no further text exists. The wider rule (c) refuses more texts outside the plain forms during a run than the plan of the first revision did (a write word as an argument anywhere after a trigger, and a comment that names a write word); the measurement of P2-T6 reports the effect.
