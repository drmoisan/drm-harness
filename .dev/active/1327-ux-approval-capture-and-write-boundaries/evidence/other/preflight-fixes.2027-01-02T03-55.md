# Preflight Fixes - remediation-plan.2027-01-02T03-04.md (first preflight of the plain-forms plan)

Timestamp: 2027-01-02T03-55
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-02T03-04.md
Command: plan validation through the MCP validator and `python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` after the fixes
EXIT_CODE: 0
Output Summary: 9 fixes made in place; both validators pass on the edited plan (242 lines, 22 tasks). Two substantive defects are returned to the planner and are not fixed here.

## Method

- Bash evidence is parsing only: each marker text stands in the body of a function that is never called, and the printed definition (`declare -f`) is read. Bash 5.2.37. Case files and scripts were under `SCRATCH` and are deleted. No probe command ran; no probe target stood in shell text.
- Reader evidence is an in-memory call of `Get-UxWriteBoundaryCommandTarget -CommandText` of the `.claude/hooks` copy at the current head, on synthetic fixture texts.
- In the tables, `{N}` is a line feed.

## Fix 1: item 8 (`backslash-pair`) and item 6 (`double-quoted`) narrowed

Defect class: allowlist item admits texts that the current reader reads less strictly than Bash (strict direction).

| Fixture text | Bash | Current reader |
| --- | --- | --- |
| `echo fixture\'s > src/main/fixture.ts` | one command with a redirection | no record |
| `echo \" > src/main/fixture.ts` | one command with a redirection | no record |
| `rm \" src/main/fixture.ts` | rm with two operands | one target `\ src/main/fixture.ts` |
| `echo "fixture\"x" > src/main/fixture.ts` | one command with a redirection (printed definition keeps `> marker_file`) | no record |
| `rm "fixture\"x" src/main/fixture.ts` | rm with two operands | one target `fixture\x src/main/fixture.ts` |
| `rm \src/main/fixture.ts` | operand `src/main/fixture.ts` | target path `\src/main/fixture.ts` (read as absolute) |
| `rm src\/main/fixture.ts` | operand `src/main/fixture.ts` | target path with the backslash kept |
| `echo fixture\ >src/main/fixture.ts` | one command with a redirection | no record |
| `echo fixture\ 2>src/main/fixture.ts` | one command with a redirection | no record |

Cause: `ConvertTo-CommandLineToken` reads every quote character as a quote and knows no backslash; operand tokens keep their backslashes; the operator scan sets no operator apart after an escaped blank.

Change: item 8 admits only a backslash before a space or a tab that a non-digit `word` character follows (the form `rm src/main/fixture\ file.ts`, which the reader reads exactly). Item 6 excludes a backslash pair whose second character is `"`. The `Outside the list` paragraph names both.

Rows that follow (each an exact target to an unresolvable record, text unchanged): wrapper `after-escaped-quote` (18 write rows; wrapper counts 35, 630, 31, 23, total 682); `CMD` rows `an escaped backslash before the operator` and `a backslash before the command name` move to `PF`; `CT` and `XT` row `rm behind sudo with backslashes before both names` moves to `AC-36 denies <Kind>`. The `CMD` row `an escaped operator` keeps its result (no record). P1-T1, P1-T2, the Pre-Mortem `File size` bullet, R-001, R-006, and R-009 carry the new counts.

## Fix 2: item 2 (`word`) narrowed for a subscript and for `=~`

| Fixture text | Bash | Current reader |
| --- | --- | --- |
| `a[1 + 2]=x marker_cmd one` | an assignment before the command `marker_cmd` | no record for `a[1 + 2]=x rm src/main/fixture.ts` |
| `a[1 #x]=3; marker_cmd one` | an assignment, then the command; the `#` starts no comment | no record |
| `[[ x =~ (a #b) ]] && marker_cmd one{N}case y in y) true; esac` | the test, then `marker_cmd`; the `#` starts no comment | no record (the comment rule hides the rest of the line, and the `)` of the case pattern balances the `(`) |

Change: a live `[` directly after a letter, a digit, or `_`, and the live word `=~`, are outside the list.

Rows that follow: `CT` and `XT` row `rm after a subscript assignment` moves to `AC-36 denies <Kind>` (rule Q reads `FIXTURE[0]=1 rm ...` through the existing assignment pattern). The subscript with a blank is not found by rule Q either; that is returned as a defect.

## Fix 3: item 10 (`heredoc`) narrowed for an open parenthesis on the header line

| Fixture text | Bash | Current reader |
| --- | --- | --- |
| `cat <<EOF $(echo a{N}marker_cmd one{N}EOF{N}){N}body2{N}EOF` | `marker_cmd one` is a command inside the substitution; the heredoc body is `body2` | no record (the lines after the header are read as the body) |

Change: every quoted span and every parenthesis that opens between the operator and the next line feed closes before it.

## Fix 4: rule Q, a backslash before a line feed

| Fixture text | Bash | Rule Q as written |
| --- | --- | --- |
| `echo a # note \{N}marker_cmd one` | a comment, then the command `marker_cmd` | the backslash and the line feed are removed in all three texts, so the command joins the comment line and gives no record |
| `echo a\\{N}marker_cmd one` | `echo` with an escaped backslash, then the command | the same removal joins the two lines |

Both texts give an exact target today when an ANSI-C string stands beside them (`echo $'x' # note \{N}rm src/main/fixture.ts`), so the rule as written would move a row to "no record" where a write runs.

Change: in text 2 the backslash is written as a blank and the line feed stays; texts 1 and 3 keep the removal, which finds a command word that a continuation splits.

## Fix 5: rule Q, a backslash before a blank

After fix 1 a text with an escaped blank before an operator is outside the plain forms, and the fail-closed read has the same operator-scan gap. Change: in all three texts a backslash before a space or a tab is removed and the blank stays.

## Fix 6: rule Q, statement about the present result

The rule stated that `rm`, a quoted substitution, and a store path is denied with no run today. The current reader returns the store operand in an unresolvable record, and the entry file gives every unresolvable record an empty `AbsolutePath`, so the call is not denied with no run today. The sentence now states that texts 1 and 2 lose the operand, text 3 keeps it, and rule S denies the call.

## Fix 7: existing rows without a disposition

- `PT` stated row `rm with a substitution in a quoted operand` asserts exactly two `rm/substitution` records. Text 3 adds the words after the closer as operand records, so the row is listed with the other stated rows (no target, one or more records, all for `rm`).
- `PT` stated row `a package script in a quoted substitution` asserts exactly one uncovered form. Texts 1 and 3 give the record different `Text` values, so the duplicate rule for an uncovered record now compares `Form` and `Command`; the row keeps its result.

## Fix 8: missing tests of the inputs file

- PF-004: the read-only row of F17 in both targets suites.
- The form rows use one more read-only command that holds the word `case` (`## Probe Duty Before the Gate` of the inputs file); the default table and its count of 2448 are unchanged.

## Fix 9: inventory rows for the fixes

PF-001 (the texts of fixes 1 to 3 at the parser), PF-002 (the texts of fixes 4 and 5 and the uncovered record of fix 7), PF-003 (a case statement with parenthesized patterns and no `;;`, and a `[[ ]]` test without `=~`, stay plain and exact; confirmed with the current reader), and PF-005 (the blind texts of fixes 4 and 5). R-001, R-002, R-006, and R-009 were aligned. An `## Open Questions / Notes` bullet records the narrowing.

## Confirmed without change

- Bash parses `case x in (x) marker_cmd one; esac`, a `<<-` heredoc, a heredoc before a pipe, `"a$"`, `"b$|c"`, a bare `$`, and the message heredoc of item 11 (body with `)`, `"`, `'`, a backtick, and `case`) as the plan reads them; the current reader returns the exact target for the matching fixture texts.
- `rm $(x) <store path>` and `rm ${x} <store path>` give no record with the store operand today, so the kept limit on an operand after the closer of an unquoted `$( )` or `${NAME}` is not a regression with no run.
- The unedited policy returns the receipt-store code before it reads the run state, so rule S denies with and without a run.
