# P2-T3 pass-after proof (issue #1008)

Timestamp: 2026-12-31T21-54
Command: env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1
EXIT_CODE: 0
Output Summary: 69 passed, 0 failed, 0 skipped, against the fixed module (SHA-256 fc1c24b25e045970de7f99c265d33449886e927398f1255da31e219ccf074860). The ten cases that failed at P1-T6 pass.

Cases that failed at P1-T6, now PASS:

1. `reports forbidden_tools_denied unsupported for a stale SHELL deny while trusted_attribution holds`
2. same test, row `one second past the TTL`
3. same test, row `future-dated`
4. same test, row `one second in the future`
5. same test, row `unparseable`
6. same test, row `wrong-hash`
7. `rejects a SHELL deny whose handler hash differs from the registered hash only in letter case`
8. `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale`
9. `applies the TtlSeconds argument to the SHELL deny`
10. `reports one deficiency for each rejected same-agent SHELL deny`

P1-T5 cases, PASS before and after:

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
