# Fail-before results for the ambiguous-state rows [P1-T1]

Timestamp: 2027-01-01T18-13
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites, the Parity suite, and the seven enforce-gate-suites.EpicStateIsolation suites>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 1442 tests, 131 failures, 0 skipped. One queue timeout (exit 75) came before the run. The helper is the one of the reviewed head.

- Rows that fail: 63 in the Claude runtime and 63 in the Codex runtime. 60 are new and three are existing rows with a changed expectation.
- Two aggregate tests fail in each runtime, because they use the same rows: `uses the git calls of the spec table for every row` and `makes no git call beyond the listing for orders 1 to 8`.
- `reads properties only through its own ordinal lookup` in the `Parity` suite fails once.
- All other tests pass, including the seven new admit rows in both runtimes. No denial row was already denied, so none is left out of the count.

| Row | Expected | Claude before | Codex before |
|---|---|---|---|
| `O5-NUMBER` | K1-READ | fails: other reason text | fails: other reason text |
| `K2-READY-CASE` | K2 | fails: admitted | fails: admitted |
| `O5-INVISIBLE` | K1-READ | fails: other reason text | fails: other reason text |
| `K2-KEY-ZERO-WIDTH` | K2 | fails: admitted | fails: admitted |
| `K2-KEY-SOFT-HYPHEN` | K2 | fails: admitted | fails: admitted |
| `K6-SHA-KEY-INVISIBLE` | K6-SHA | fails: admitted | fails: admitted |
| `O5-KEY-INVISIBLE` | T | fails: admitted | fails: admitted |
| `T-EPIC-KEY-INVISIBLE` | T | fails: admitted | fails: admitted |
| `K5-PURPOSE-KEY-INVISIBLE` | K5 | fails: admitted | fails: admitted |
| `K5-STATUS-KEY-INVISIBLE` | K5 | fails: admitted | fails: admitted |
| `K6-PREFLIGHT-KEY-INVISIBLE` | K6-PREP | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-MISSING` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-NULL` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-BLANK` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-NUMBER` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-ARRAY` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-SPACE` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-CASE` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-QUALIFIED` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-SLASH` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-BACKSLASH` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-NON-ASCII` | T | fails: admitted | fails: admitted |
| `T-EPIC-BRANCH-INVISIBLE` | T | fails: admitted | fails: admitted |
| `K1-SECOND-BRANCH-ARRAY` | K1-READ | fails: admitted | fails: admitted |
| `K1-SECOND-BRANCH-NON-ASCII` | K1-READ | fails: admitted | fails: admitted |
| `K1-SECOND-BRANCH-SPACE` | K1-READ | fails: admitted | fails: admitted |
| `K1-TWO-CASE` | K1-TWO | fails: admitted | fails: admitted |
| `K1-TWO-QUALIFIED` | K1-TWO | fails: admitted | fails: admitted |
| `K1-TWO-SLASH` | K1-TWO | fails: admitted | fails: admitted |
| `K1-REPEAT-TOP` | K1-READ | fails: admitted | fails: admitted |
| `K1-REPEAT-FEATURE` | K1-READ | fails: admitted | fails: admitted |
| `K1-REPEAT-ESCAPE` | K1-READ | fails: admitted | fails: admitted |
| `K1-COMMENT` | K1-READ | fails: admitted | fails: admitted |
| `T-EPIC-REPEAT` | T | fails: admitted | fails: admitted |
| `K2-READY-SPACE` | K2 | fails: admitted | fails: admitted |
| `K2-READY-INVISIBLE` | K2 | fails: admitted | fails: admitted |
| `K2-NON-EPIC-CASE` | K2 | fails: admitted | fails: admitted |
| `K2-CONTROL` | K2 | fails: admitted | fails: admitted |
| `K2-NON-ASCII` | K2 | fails: admitted | fails: admitted |
| `K5-NULL-BESIDE` | K5 | fails: admitted | fails: admitted |
| `K5-SCALAR-BESIDE` | K5 | fails: admitted | fails: admitted |
| `K5-BRANCH-NUMBER-BESIDE` | K5 | fails: admitted | fails: admitted |
| `K5-BRANCH-SPACE-BESIDE` | K5 | fails: admitted | fails: admitted |
| `K5-SAME-BRANCH-STATUS` | K5 | fails: admitted | fails: admitted |
| `K5-SAME-BRANCH-PURPOSE` | K5 | fails: admitted | fails: admitted |
| `K5-SAME-BRANCH-CASE` | K5 | fails: admitted | fails: admitted |
| `K5-SAME-BRANCH-INVISIBLE` | K5 | fails: admitted | fails: admitted |
| `K5-SAME-BRANCH-QUALIFIED` | K5 | fails: admitted | fails: admitted |
| `K5-BRANCH-UNDECODED` | K5 | fails: admitted | fails: admitted |
| `K6-NULL-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-SCALAR-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-NUMBER-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-UNDECODED-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-TRAILING-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-CASE-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-BACKSLASH-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-OTHER-ROOT-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-FOLDER-DOT-BESIDE` | K6-PREP | fails: admitted | fails: admitted |
| `K6-BRANCH-SHARED` | K6-PREP | fails: admitted | fails: admitted |
| `K6-BRANCH-CONFLICT` | K6-PREP | fails: admitted | fails: admitted |
| `K6-BRANCH-NUMBER` | K6-PREP | fails: admitted | fails: admitted |
| `K7-EXTRA-LINE` | K7 | fails: admitted | fails: admitted |
| `K7-SPACE` | K7 | fails: admitted | fails: admitted |
