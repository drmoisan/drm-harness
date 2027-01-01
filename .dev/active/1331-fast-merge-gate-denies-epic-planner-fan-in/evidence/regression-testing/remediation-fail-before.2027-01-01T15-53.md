# Fail-before results of remediation cycle 1

Timestamp: 2027-01-01T15-53
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites and both gate suites>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Production code: unchanged in this cycle when the run was made.
- 453 tests, 56 failures: 28 in the Claude suites and the same 28 in the Codex suites. Per runtime these are 21 fixture rows, 2 aggregate tests over those rows, and 5 gate rows.
- Each of the 21 T and K3 fixture rows failed because the merge was admitted. None was already denied.
- The four empty and directory gate rows failed because the gate admitted the merge. `GATE-DRIVE-ROOT` failed because the reader raised an error for a drive that the host does not have.
- `ADMIT-C-ACCENTED`, `ADMIT-MESSAGE`, `ADMIT-MESSAGE-QUOTED`, `ADMIT-FILE`, and every other existing row passed in both runtimes. No test was skipped.
- The launcher returned exit 75 once (queue timeout) before this run.

| Row | Claude | Codex | Result before the correction |
|---|---|---|---|
| `GATE-EMPTY-PLANNER` | fail | fail | admitted |
| `GATE-DIRECTORY-PLANNER` | fail | fail | admitted |
| `GATE-EMPTY-EPIC` | fail | fail | admitted |
| `GATE-DIRECTORY-EPIC` | fail | fail | admitted |
| `GATE-DRIVE-ROOT` | fail | fail | reader error for a missing drive |
| `T-C-ZERO-WIDTH` | fail | fail | admitted |
| `T-C-DECOMPOSED` | fail | fail | admitted |
| `T-C-BACKSLASH-LISTED` | fail | fail | admitted |
| `K3-C-BACKSLASH` | fail | fail | admitted |
| `K3-C-TYPOGRAPHIC` | fail | fail | admitted |
| `K3-C-REPLACEMENT` | fail | fail | admitted |
| `K3-C-DOUBLE-SLASH` | fail | fail | admitted |
| `K3-NO-C` | fail | fail | admitted |
| `K3-C-RELATIVE` | fail | fail | admitted |
| `K3-TYPOGRAPHIC-SINGLE` | fail | fail | admitted |
| `K3-TYPOGRAPHIC-DOUBLE` | fail | fail | admitted |
| `K3-STOP-PARSING` | fail | fail | admitted |
| `K3-SPLAT` | fail | fail | admitted |
| `K3-LEADING-EQUALS` | fail | fail | admitted |
| `K3-COMMA` | fail | fail | admitted |
| `K3-QUOTE-IN-QUOTE` | fail | fail | admitted |
| `K3-MESSAGE-BACKSLASH` | fail | fail | admitted |
| `K3-MESSAGE-EMPTY` | fail | fail | admitted |
| `K3-MESSAGE-TAB` | fail | fail | admitted |
| `K3-STOP-PARSING-QUOTED` | fail | fail | admitted |
| `K3-STOP-PARSING-DOUBLE` | fail | fail | admitted |
| `aggregate: uses the git calls of the spec table for every row` | fail | fail | reports the rows above |
| `aggregate: makes no git call beyond the listing for orders 1 to 8` | fail | fail | reports the rows above |

## Second fail-before run of the gate rows

The first form of the gate rows had two defects in its test doubles: the `Test-Path` double read an omitted `-PathType` as "not found", and a mock of `Get-Content -Raw` needs the drive of the path. After the doubles were corrected, both gate suites ran again with the gate files of the commit before [P1-T4]: exit code 1, 19 tests, 10 failures. `GATE-EMPTY-PLANNER`, `GATE-DIRECTORY-PLANNER`, `GATE-EMPTY-EPIC`, `GATE-DIRECTORY-EPIC`, and `GATE-DRIVE-ROOT` failed in both runtimes for the reasons in the table, and the 9 other tests passed.
