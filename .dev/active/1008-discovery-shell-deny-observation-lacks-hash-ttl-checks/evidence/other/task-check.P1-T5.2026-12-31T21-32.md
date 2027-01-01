# Task check P1-T5 (issue #1008), covering the test edits of P1-T2 to P1-T5

Timestamp: 2026-12-31T21-30
Command: env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 69 tests: 59 passed, 10 failed. The 10 failures are exactly the `[expect-fail]` cases of P1-T2, P1-T3, and P1-T4. All eleven P1-T5 cases pass. Format drift 0 and analyzer findings 0 on the five scoped files.

- Changed file: `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` (460 lines).
- Selection rule: the changed test file itself; no other test file imports it, and no production file changed.
- Static command: `sh SCRATCH/issue-1008-static.sh`, exit 0. It was run after the P1-T2 edit and again after the P1-T3 to P1-T5 edits.

P1-T5 cases, all PASS:

1. `accepts a SHELL deny observed exactly TtlSeconds before Now`
2. `accepts a SHELL deny observed exactly at Now`
3. `keeps the no SHELL deny message when no same-agent SHELL deny exists or the registered hash is empty`
4. `rejects a SHELL deny recorded for another agent_id`
5. `ignores a same-agent observation that is not a SHELL deny` (decision `allow`)
6. `ignores a same-agent observation that is not a SHELL deny` (code `WRITE`)
7. `ignores a SHELL deny whose code differs only in letter case`
8. `ignores a SHELL deny whose decision differs only in letter case`
9. `ignores a SHELL deny whose agent_id differs only in letter case`
10. `selects the first of two valid SHELL deny observations`
11. `keeps an earlier valid SHELL deny when a later same-agent SHELL deny is stale`
