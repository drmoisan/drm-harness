# Pass-after results for the ambiguous-state rows [P1-T2]

Timestamp: 2027-01-01T18-16
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the seven planner fan-in suites, both direct-leg suites, and the direct parity suite>
EXIT_CODE: 0
Output Summary: 1201 tests, 0 failures, 0 skipped.

- All 63 rows that failed before the correction pass in the Claude runtime and in the Codex runtime: `O5-NUMBER`, `K2-READY-CASE`, `O5-INVISIBLE`, `K2-KEY-ZERO-WIDTH`, `K2-KEY-SOFT-HYPHEN`, `K6-SHA-KEY-INVISIBLE`, `O5-KEY-INVISIBLE`, `T-EPIC-KEY-INVISIBLE`, `K5-PURPOSE-KEY-INVISIBLE`, `K5-STATUS-KEY-INVISIBLE`, `K6-PREFLIGHT-KEY-INVISIBLE`, `T-EPIC-BRANCH-MISSING`, `T-EPIC-BRANCH-NULL`, `T-EPIC-BRANCH-BLANK`, `T-EPIC-BRANCH-NUMBER`, `T-EPIC-BRANCH-ARRAY`, `T-EPIC-BRANCH-SPACE`, `T-EPIC-BRANCH-CASE`, `T-EPIC-BRANCH-QUALIFIED`, `T-EPIC-BRANCH-SLASH`, `T-EPIC-BRANCH-BACKSLASH`, `T-EPIC-BRANCH-NON-ASCII`, `T-EPIC-BRANCH-INVISIBLE`, `K1-SECOND-BRANCH-ARRAY`, `K1-SECOND-BRANCH-NON-ASCII`, `K1-SECOND-BRANCH-SPACE`, `K1-TWO-CASE`, `K1-TWO-QUALIFIED`, `K1-TWO-SLASH`, `K1-REPEAT-TOP`, `K1-REPEAT-FEATURE`, `K1-REPEAT-ESCAPE`, `K1-COMMENT`, `T-EPIC-REPEAT`, `K2-READY-SPACE`, `K2-READY-INVISIBLE`, `K2-NON-EPIC-CASE`, `K2-CONTROL`, `K2-NON-ASCII`, `K5-NULL-BESIDE`, `K5-SCALAR-BESIDE`, `K5-BRANCH-NUMBER-BESIDE`, `K5-BRANCH-SPACE-BESIDE`, `K5-SAME-BRANCH-STATUS`, `K5-SAME-BRANCH-PURPOSE`, `K5-SAME-BRANCH-CASE`, `K5-SAME-BRANCH-INVISIBLE`, `K5-SAME-BRANCH-QUALIFIED`, `K5-BRANCH-UNDECODED`, `K6-NULL-BESIDE`, `K6-SCALAR-BESIDE`, `K6-FOLDER-NUMBER-BESIDE`, `K6-FOLDER-UNDECODED-BESIDE`, `K6-FOLDER-TRAILING-BESIDE`, `K6-FOLDER-CASE-BESIDE`, `K6-FOLDER-BACKSLASH-BESIDE`, `K6-FOLDER-OTHER-ROOT-BESIDE`, `K6-FOLDER-DOT-BESIDE`, `K6-BRANCH-SHARED`, `K6-BRANCH-CONFLICT`, `K6-BRANCH-NUMBER`, `K7-EXTRA-LINE`, `K7-SPACE`.
- The seven new admit rows pass in both runtimes, before and after.
- `reads properties only through its own ordinal lookup`, `uses the git calls of the spec table for every row`, and `makes no git call beyond the listing for orders 1 to 8` pass.
- `keeps the four copies of the helper and the leg byte-identical` passes.
- The direct-leg suites and their decision table pass without an edit.
