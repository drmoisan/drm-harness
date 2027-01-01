# Phase 0 baseline: pester (#1007)

Timestamp: 2027-01-01T01-08
Command: env PATH="$PATH:<W>/.venv/bin" XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary: 34538 tests, 34520 passed, 0 failed, 18 skipped; repo-wide line coverage 97.07% (instruction coverage 95.80%, informational).

Pass type: full
Tier: CURRENT
Duration seconds: 532

| Scope | Line coverage (`LINE` counter) |
|---|---|
| Repo-wide | 97.07% (52074/53644) |
| `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` | 100.00% (49/49) |
| `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1` | 95.68% (177/185) |

The uncovered lines of `DiscoveryAuthorization.psm1` include the body of the default `WriteText` seam. Counts are read from `artifacts/pester/pester-junit.xml` and coverage from `artifacts/pester/powershell-coverage.xml`, both written by this run. `<W>/.venv/bin` is appended to `PATH` for this process because the host provides `python3` but no `python` command; the final run uses the same `PATH`.
