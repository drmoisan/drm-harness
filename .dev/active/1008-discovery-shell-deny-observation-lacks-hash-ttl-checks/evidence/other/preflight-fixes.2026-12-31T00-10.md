# Preflight Fixes

Timestamp: 2026-12-31T00-10
Plan: .dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/plan.2026-12-30T18-59.md

## Fix 1

- Location: preamble, `Pester selection rule (DISCOVERY-SELECTION)`
- Defect class: stale literal (planning-time count)
- Change: "34 Pester files at planning time" replaced with "31 Pester files at planning time".
- Basis: a search of `tests/` for files whose text names `DiscoveryGate.TestSupport` or `DiscoveryCapability.psm1` returns 35 files: 31 `*.Tests.ps1` files, three `*.TestSupport.ps1` helpers, and `test_discovery_publication_contracts.py`. The selection itself is still derived at task time, so the rule is unchanged.

## Fix 2

- Location: [P1-T4]
- Defect class: inaccurate explanatory wording, assertion unchanged
- Change: "(ordinal sort before `$script:GateSentinelShellRef`)" replaced with "(listed before `$script:GateSentinelShellRef` by the store's sorted `ListEntries` seam)".
- Basis: the `ListEntries` seam of `Get-GateStore` in `DiscoveryGate.TestSupport.ps1` uses `Sort-Object -Unique`, which is not an ordinal sort. `observation-0000-shell-stale` still sorts before the fixture shell reference `observation-096157b85914eda38ead`, so the ordering the test asserts holds and the assertion is unchanged.
