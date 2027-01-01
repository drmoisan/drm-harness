# Pass-after results of remediation cycle 1

Timestamp: 2027-01-01T16-02
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites, the Parity and Seam suites, both direct-leg suites, and the direct parity suite>
EXIT_CODE: 0
Output Summary:
- [P1-T3], helper correction: 965 tests, 0 failures, 0 skipped.
- The 21 fixture rows and the 2 aggregate tests that failed before the correction pass in both runtimes: 23 of 23 for Claude and 23 of 23 for Codex.
- The existing direct-leg suites and their decision table pass without an edit, so the decisions of the execution-time leg do not change.
- The four helper copies are identical.

| Row | Claude | Codex |
|---|---|---|
| `T-C-ZERO-WIDTH` | pass | pass |
| `T-C-DECOMPOSED` | pass | pass |
| `T-C-BACKSLASH-LISTED` | pass | pass |
| `K3-C-BACKSLASH` | pass | pass |
| `K3-C-TYPOGRAPHIC` | pass | pass |
| `K3-C-REPLACEMENT` | pass | pass |
| `K3-C-DOUBLE-SLASH` | pass | pass |
| `K3-NO-C` | pass | pass |
| `K3-C-RELATIVE` | pass | pass |
| `K3-TYPOGRAPHIC-SINGLE` | pass | pass |
| `K3-TYPOGRAPHIC-DOUBLE` | pass | pass |
| `K3-STOP-PARSING` | pass | pass |
| `K3-SPLAT` | pass | pass |
| `K3-LEADING-EQUALS` | pass | pass |
| `K3-COMMA` | pass | pass |
| `K3-QUOTE-IN-QUOTE` | pass | pass |
| `K3-MESSAGE-BACKSLASH` | pass | pass |
| `K3-MESSAGE-EMPTY` | pass | pass |
| `K3-MESSAGE-TAB` | pass | pass |
| `K3-STOP-PARSING-QUOTED` | pass | pass |
| `K3-STOP-PARSING-DOUBLE` | pass | pass |

## [P1-T4], reader correction

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 49 files of the [P1-T4] selection>. Exit code 0, 3515 tests, 0 failures, 0 skipped.

| Row | Claude | Codex |
|---|---|---|
| `GATE-EMPTY-PLANNER` | pass | pass |
| `GATE-DIRECTORY-PLANNER` | pass | pass |
| `GATE-EMPTY-EPIC` | pass | pass |
| `GATE-DIRECTORY-EPIC` | pass | pass |
| `GATE-DRIVE-ROOT` | pass | pass |

Per runtime, 28 of 28 tests that failed before the corrections now pass: 21 fixture rows, 2 aggregate tests, and 5 gate rows.
