# Fail-before results for the self-review additions [P1-T1]

Timestamp: 2027-01-01T18-30
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites and the Parity suite>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 625 tests, 20 failures, 0 skipped, with the helper of the first [P1-T2] correction.

- 8 rows fail in the Claude runtime and the same 8 in the Codex runtime, each because the merge is admitted: `K2-READY-SUFFIX`, `K2-READY-SEPARATOR`, `K2-NON-EPIC-SUFFIX`, `T-EPIC-BRANCH-ANNOTATED`, `T-EPIC-BRANCH-REVISION`, `K1-SECOND-BRANCH-ANNOTATED`, `K5-BRANCH-ANNOTATED-BESIDE`, `K6-BRANCH-ARRAY-BESIDE`.
- The two aggregate tests for git calls fail in each runtime because they use the same rows.
- `ADMIT-NEXT-STEP-NAMES-READY` passes before and after: a planning step that mentions the terminal value later in its text stays admitted.
