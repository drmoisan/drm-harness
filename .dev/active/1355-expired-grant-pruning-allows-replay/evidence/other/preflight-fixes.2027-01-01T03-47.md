# Preflight fixes (Issue #1355)

Timestamp: 2027-01-01T03-47
Plan: .dev/active/1355-expired-grant-pruning-allows-replay/plan.2026-12-31T22-38.md

- P2-T4 | path list omission | Exempted `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/`, which a cherry-picked records commit changes.
- P0-T3 | search pattern too narrow for the stated result | Added `drm-copilot/discovery` to the first patterns and `rmdir`, `rmtree`, and `Directory]::Delete` to the removal patterns, so that a removal of a parent directory is also found. The expected result is unchanged.
- Test Plan, existing tests | incomplete citation list | Added the disposition of `repo-automation-service-discovery.test.ts` and `mcp-server.discovery.test.ts`, both unchanged.
- Single-Use Argument | implicit assumptions not stated | Added the scope paragraph: a crash is the end of a process, power failure is outside the guarantee, and a running server of an older build does not confirm. No invariant, design item, or acceptance condition changed.
