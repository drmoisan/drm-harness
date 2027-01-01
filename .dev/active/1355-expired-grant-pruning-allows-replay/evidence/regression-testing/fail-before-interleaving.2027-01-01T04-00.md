# Fail-before run of the interleaving tests (P1-T1)

Timestamp: 2027-01-01T03-59
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/discovery-root-grant.interleaving.test.ts --verbose
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 14 tests, 13 failed, 1 passed (T6), on the unchanged source. T1 shows that two calls are admitted with one grant.

`git status` lists no changed file under `src/`. Prettier, ESLint, and the type check pass on the new file, so no failure is a compile or setup error.

| ID | Result | Failing assertion |
|---|---|---|
| T1 | failed | `expect({ processA, processB })`: expected `processA` `AUTHORIZATION_EXPIRED`, received `admitted`; `processB` is `admitted` as expected |
| T2, T3, T5, T7 | failed | the refusal was expected: "The call was admitted instead of being refused." |
| T4 | failed | `expect(hook.ran).toBe(true)`: received `false`, because there is no second read of the grant |
| T6 | passed | none |
| T8, T9, T10, T11, T12 | failed | the refusal or error was expected: "The call was admitted instead of being refused." |
| T13 | failed | the last two operations are the read and the create of the latch, not the create of the latch and the read of the grant |
| T14 | failed | states with more than one admitted call: expected none, received schedules such as `1111003300` |

In a schedule of T14, each digit is the process that performs the next store operation: 0 and 1 are the consumers, 2 and 3 the prunes. `1111003300` means: consumer 1 lists, reads the grant, reads the latch, and creates the latch; consumer 0 lists and reads the grant; prune 3 removes the grant and the latch; consumer 0 reads the latch and creates it. Both consumers are admitted.

T1 output:

```text
-   "processA": "AUTHORIZATION_EXPIRED",
+   "processA": "admitted",
    "processB": "admitted",
```
