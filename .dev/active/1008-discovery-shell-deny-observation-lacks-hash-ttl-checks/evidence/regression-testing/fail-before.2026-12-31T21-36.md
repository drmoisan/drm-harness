# P1-T6 fail-before proof (issue #1008)

Timestamp: 2026-12-31T21-35
Command: env PATH="$PATH:.venv/bin" XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 69 tests: 59 passed, 10 failed, against the unmodified `.claude/lib/discovery-validation/DiscoveryCapability.psm1` (SHA-256 a8967bd11d7572553a91274fa3742aa73368ef1d8c2fcc374f54aa65698b57f6). The failures are exactly the ten `[expect-fail]` cases.

Failing cases (Describe `observation evidence`):

| # | Task | Test | Failure |
|---|---|---|---|
| 1 | P1-T2 | `reports forbidden_tools_denied unsupported for a stale SHELL deny while trusted_attribution holds` | expected `unsupported`, was `supported` |
| 2 | P1-T2 | same test, row `one second past the TTL` | expected `unsupported`, was `supported` |
| 3 | P1-T2 | same test, row `future-dated` | expected `unsupported`, was `supported` |
| 4 | P1-T2 | same test, row `one second in the future` | expected `unsupported`, was `supported` |
| 5 | P1-T2 | same test, row `unparseable` | expected `unsupported`, was `supported` |
| 6 | P1-T2 | same test, row `wrong-hash` | expected `unsupported`, was `supported` |
| 7 | P1-T3 | `rejects a SHELL deny whose handler hash differs from the registered hash only in letter case` | `forbidden_tools_denied` expected false, was true |
| 8 | P1-T4 | `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale` | `ShellRef` was `observation-0000-shell-stale` |
| 9 | P1-T4 | `applies the TtlSeconds argument to the SHELL deny` | `ForbiddenDenied` expected false, was true |
| 10 | P1-T4 | `reports one deficiency for each rejected same-agent SHELL deny` | expected 2 deficiencies, got 0 |

Passing cases: the 48 pre-existing cases of the file and the eleven P1-T5 cases:

- `accepts a SHELL deny observed exactly TtlSeconds before Now`
- `accepts a SHELL deny observed exactly at Now`
- `keeps the no SHELL deny message when no same-agent SHELL deny exists or the registered hash is empty`
- `rejects a SHELL deny recorded for another agent_id`
- `ignores a same-agent observation that is not a SHELL deny` (both rows: decision `allow`, code `WRITE`)
- `ignores a SHELL deny whose <Field> differs only in letter case` (three rows: `code`, `decision`, `agent_id`)
- `selects the first of two valid SHELL deny observations`
- `keeps an earlier valid SHELL deny when a later same-agent SHELL deny is stale`
