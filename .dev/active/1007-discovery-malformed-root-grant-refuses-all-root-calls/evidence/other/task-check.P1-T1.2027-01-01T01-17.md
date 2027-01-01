# Task check P1-T1 (#1007)

Timestamp: 2027-01-01T01-17
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/discovery-root-grant.scan.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 1 test, 1 failed as expected (`[expect-fail]`). "admits its own grant beside an undecodable neighbour and latches it" fails with `AUTHORIZATION_RECORD_INVALID: Root grant record is malformed: not JSON`.

- Changed files: `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` (created).
- Selection: the created test file. Rule: a changed test file is its own selection; nothing imports it.
- Static steps on the changed file: `npx prettier --write` exit 0 (unchanged), `npx eslint` exit 0, `npx tsc -p ./ --noEmit` exit 0, `npx tsc -p tsconfig.jest.json --noEmit` exit 0.
