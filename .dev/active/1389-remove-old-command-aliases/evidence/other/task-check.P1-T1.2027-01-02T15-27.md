Timestamp: 2027-01-02T15-27
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/legacy-identity/registered-command-ids.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` (new).
- Selection: the new test file itself. No production file changed.
- Tests: 1 failed as the `[expect-fail]` task requires, 1 passed.
- `npm run lint`: exit 0, 0 findings. `npm run typecheck`: exit 0, 0 errors. Prettier check over the `format` globs: exit 0, all files formatted.
