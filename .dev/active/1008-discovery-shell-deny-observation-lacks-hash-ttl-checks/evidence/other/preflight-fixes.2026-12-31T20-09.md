# Preflight Fixes

Timestamp: 2026-12-31T20-09
Plan: .dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/plan.2026-12-30T18-59.md

## Fix 1

- Location: [P2-T1], list of existing tests asserting the function's output
- Defect class: incomplete test citation; disposition, file set, and acceptance unchanged
- Change: the list now also names `reports the pair without the latch as not consumed`, the `reports unsupported naming <Control> for <Name>` rows of the three hook suites, `reports unsupported without a protected activation and never takes a caller capability claim`, and the `capability attestation persistence` tests. The disposition reason now states the no-record case.
- Basis: a search of `tests/` for `Add-GateSentinelObservation`, `Get-DiscoveryObservationEvidence`, and the asserted messages. Each added test seeds a default `SHELL` record, seeds none, or attributes no agent, so its result is the same before and after the change.
