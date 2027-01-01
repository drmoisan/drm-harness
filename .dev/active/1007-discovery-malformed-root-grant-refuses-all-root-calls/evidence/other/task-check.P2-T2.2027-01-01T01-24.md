# Task check P2-T2 (#1007)

Timestamp: 2027-01-01T01-24
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <the 20 selected files below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 330 tests in 20 suites, 329 passed, 1 failed. Every test P2-T2 names passes. The one failure is the permitted P1-T2 `[expect-fail]` test, which P2-T3 makes pass.

- Changed files: `extensions/drm-harness/test/discovery-store-test-helpers.ts`, `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` (625 lines), `extensions/drm-harness/test/discovery-root-grant.test.ts` (298 lines).
- Rule and selection: the same 20 files as the P2-T1 task check, because every suite that reaches `discovery-store-test-helpers` directly or through a test-support module is already in that list.
- Static steps on the changed files: `npx prettier --write` exit 0 (unchanged), `npx eslint` exit 0, `npx tsc -p ./ --noEmit` exit 0, `npx tsc -p tsconfig.jest.json --noEmit` exit 0.
