# Fail-before run of the doctor tests (P1-T2)

Timestamp: 2027-01-01T04-01
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/repo-automation-service-discovery.doctor.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 14 tests, 2 failed (T15 and T16), 12 passed (every existing case), on the unchanged source.

Both tests fail on the list of findings: the warning for `grant-0123456789abcdef0001.json`, the invalid grant of the doctor call, is missing. In T16 the warning for `z-junk.json` is present. `git status` lists no changed file under `src/`.
