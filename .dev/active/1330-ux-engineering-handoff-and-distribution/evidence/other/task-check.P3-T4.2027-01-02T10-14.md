# Task check [P3-T4] (issue #1330)

Timestamp: 2027-01-02T10-14
Command: `npx prettier`, `npm run lint`, and `npm run typecheck` of the extension; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension push-down`
EXIT_CODE: 0 for each command
Output Summary: 94 suites, 1388 passed (1 skipped), 0 failed; `codex-only-ux-install.test.ts` passes its 8 tests; 0 static findings.

- The installed set holds all 65 paths of the `Codex-only expected list`, no `.claude/` path, and the closure of the registered hooks.
- The test lists 11 `.claude/` paths of `ux-design` and `ux-orchestrate` with a reason each; they are the paths of the V-7 record. The test compares the exact sets, so a new path and an obsolete entry both fail.
- Reads come from the extension folder and writes go to memory; the test makes no network call and writes no file.
