Timestamp: 2027-01-02T15-27
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/legacy-identity/registered-command-ids.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Run against the production code before the removal. Tests: 1 failed, 1 passed, 2 total.
- FAIL (expected): `registers exactly the contributed command ids with the previous extension absent`. The prefix assertion failed: an empty array was expected and 40 ids with the prefix `drmCopilotExtension.` were received, for example `drmCopilotExtension.collectCommitContext`.
- PASS: `registers exactly the contributed command ids with the previous extension installed`. The registered ids equal the `contributes.commands` ids, so source and manifest do not differ apart from the aliases.
