# Fail-before evidence (#1007)

Timestamp: 2027-01-01T01-21
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/discovery-root-grant.scan.test.ts test/repo-automation-service-discovery.doctor.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: on the pre-fix production code, 8 tests ran, 6 passed and 2 failed.

| Test | Failure message |
|---|---|
| `consumeRootGrant tolerant scan › admits its own grant beside an undecodable neighbour and latches it` | `DiscoveryAuthorizationError: AUTHORIZATION_RECORD_INVALID: Root grant record is malformed: not JSON` |
| `discovery request composition › doctor capability projection › reports the verified capability and one skip warning beside a malformed unrelated grant` | expected the verified finding and one skip warning; received only `DISCOVERY_ENFORCEMENT_UNAVAILABLE Native discovery capability is unavailable (context-missing): no root grant of the native host gate supplied a session context for this call.` |
