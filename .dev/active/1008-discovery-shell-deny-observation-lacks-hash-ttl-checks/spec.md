# 2026-10-30-discovery-shell-deny-observation-lacks-hash-ttl-checks (Spec)

- **Issue:** #1008
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T18-59
- **Status:** Draft
- **Version:** 0.2

## Context
The discovery capability probe accepts the sentinel's `SHELL` deny observation by matching `agent_id` only. It does not apply the handler-hash and `observed_at` TTL checks that the sentinel-tool observation receives, so a stale or foreign-handler deny record could satisfy that half of the attribution proof.

Environment:
- OS/version: any
- Python version: n/a (PowerShell probe)
- Command/flags used: `run_discovery_doctor` capability probe
- Data source or fixture: discovery host-observation store

Impact / Severity:
- [ ] Blocker
- [ ] High
- [ ] Medium
- [x] Low


## Repro & Evidence
Steps to Reproduce:
1. Record a `SHELL` deny observation for the sentinel `agent_id` with an `observed_at` older than the probe TTL, or with a handler hash that does not match the installed hook.
2. Record a valid sentinel-tool observation for the same `agent_id`.
3. Run the capability probe.

Expected:
The probe rejects the deny observation when its handler hash does not match or it is older than the TTL, exactly as for the sentinel-tool observation.

Actual:
The deny observation is accepted on `agent_id` alone.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: identified in code review `docs/features/active/2026-10-17-legacy-discovery-and-parity-980/code-review.2026-10-30T10-19.md` (Nit).


## Scope & Non-Goals
- In scope:
  - `Get-DiscoveryObservationEvidence` in `.claude/lib/discovery-validation/DiscoveryCapability.psm1`: validate the `SHELL` deny observation by handler hash and `observed_at` freshness, and report the rejection reason.
  - Byte-identical copies of the module in the two bundled mirrors.
  - A new optional `-Shell` override parameter on `Add-GateSentinelObservation` in `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1`.
  - New Pester tests in `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1`.
  - Update of the function comment text of `Get-DiscoveryObservationEvidence`.
- Out of scope / non-goals:
  - No change to the observation writer (`Get-DiscoverySentinelDecision`, `ConvertTo-DiscoveryHostObservationRecord`) or to `schemas/discovery/v2/host-observation.schema.json`; the writer already records `handler_sha256` and `observed_at` on the `SHELL` deny record.
  - No Python or TypeScript port; no such port evaluates `SHELL` deny observations.
  - No pack manifest change, because no file is added or removed.
  - No refactor that extracts a shared freshness helper (approach B in research) and no change to the sentinel-tool branch behavior.
  - No change to the default TTL (3600 seconds) or to `trusted_attribution` semantics.
- Explicitly excluded systems, integrations, or datasets: host-observation store layout, Codex/Copilot hook handlers, and push-down manifest hashes.

## Root Cause Analysis
In `Get-DiscoveryObservationEvidence`, the sentinel-tool half validates agent identity, consumption latch, handler hash against `$ToolHandlerSha256`, and `observed_at` freshness. The `SHELL` deny half takes the first observation where `code` is `SHELL`, `decision` is `deny`, and `agent_id` equals the accepted sentinel `agent_id`, and checks nothing else. Because it selects the first match, a stale record placed before a valid one would also mask the valid one. Deferred from issue #980 by user decision so that feature could merge.

## Proposed Fix

### Design summary (what changes where):
Approach A from research. In `Get-DiscoveryObservationEvidence`, the `SHELL` deny filter additionally requires a `handler_sha256` equal (case-sensitive) to the non-empty `$ToolHandlerSha256`, and an `observed_at` that parses through `ConvertTo-DiscoveryObservationInstant`, is not later than `Now`, and is no older than `TtlSeconds` (inclusive). Validity is evaluated before selection so an earlier invalid record cannot mask a later valid one. When same-agent `SHELL` deny records exist but none is valid, a deficiency names the reason using the sentinel branch phrases.

### Boundaries and invariants to preserve:
- `trusted_attribution` derivation is unchanged.
- The deficiency "no SHELL deny observation from the attributed sentinel agent was recorded" remains for the case with no same-agent `SHELL` deny record.
- The three module copies remain byte-identical with LF line endings.
- The module stays at or below 700 lines (currently 501).

### Dependencies or blocked work:
None. The fix depends on `$ToolHandlerSha256` already passed by `Get-DiscoveryCapabilityObservation`.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
- `.claude/lib/discovery-validation/DiscoveryCapability.psm1`
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1`
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1`
- `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` (test support)
- `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` (tests)

#### Functions/classes/CLI commands impacted:
`Get-DiscoveryObservationEvidence` (and, through it, `Get-DiscoveryCapabilityObservation` and the capability probe); `Add-GateSentinelObservation` (test support).

#### Data flow and validation changes:
For each observation with `code` `SHELL`, `decision` `deny`, and the accepted `agent_id`: check hash equality against `$ToolHandlerSha256` (empty registered hash rejects), then parse `observed_at` (unparseable rejects), then reject when later than `Now` or older than `TtlSeconds`. The first record passing every check supplies `ShellRef` and sets `ForbiddenDenied`.

#### Error handling and logging updates:
Rejected same-agent records add a `forbidden_tools_denied` deficiency containing "hash differs" for a hash mismatch or empty registered hash, or "is stale" for an unparseable, future-dated, or expired `observed_at`, mirroring the sentinel branch.

#### Rollback/feature-flag considerations (if applicable):
None. Revert the change to the three module copies together.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
Signature of `Get-DiscoveryObservationEvidence` is unchanged (`Observations`, `ToolHandlerSha256`, `Now`, `TtlSeconds`), as is the returned shape (`TrustedAttribution`, `ForbiddenDenied`, `Deficiencies`, `SentinelRef`, `ShellRef`). `Add-GateSentinelObservation` gains optional `-Shell [hashtable]` (default `@{}`) applied to the `SHELL` record after construction, mirroring `-Tool`.

#### Required configuration keys and defaults:
None added. `TtlSeconds` default of 3600 is unchanged.

#### Backward-compatibility expectations:
Fresh `SHELL` deny records written by the existing writer with the registered handler hash continue to be accepted. Existing callers of `Add-GateSentinelObservation` are unaffected by the optional parameter.

#### Performance constraints (latency/throughput/memory):
None beyond the existing linear scan of observations.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access): the writer stamps the same handler hash on the `SHELL` deny record as on the sentinel-tool record, verified in research.
- Constraints (budget, performance, compatibility): PowerShell line coverage at least 85% (branch coverage is not measured for PowerShell); module at or below 700 lines; no temporary files in tests.
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: the capability probe reports `forbidden_tools_denied` false and status unsupported for an invalid `SHELL` deny record.
- Data or migration considerations: none; no schema change.
- Logging/telemetry updates (if any): new deficiency text only.
- Compatibility notes (CLI flags, config schemas, versioning): none.

## Test Strategy
Seeded from issue:

- [ ] Unit coverage areas: Pester cases for stale and wrong-hash deny observations, using records produced by the gate's observation writer.
- [ ] Integration scenario to retest: probe still reports supported with fresh, matching observations.
- [ ] Manual verification notes: keep the three mirrors byte-identical.

- Regression tests to add or update: in `DiscoveryCapability.Tests.ps1`, within the observation evidence Describe: stale `SHELL` deny, wrong-hash `SHELL` deny, future-dated `SHELL` deny, unparseable `observed_at`, and a stale-before-valid ordering case calling `Get-DiscoveryObservationEvidence` directly.
- Unit tests (Pester) for the fixed behavior and boundaries: TTL boundary (age exactly `TtlSeconds` accepted), case-sensitive hash comparison, empty registered hash.
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values): unparseable `observed_at`, future `observed_at`, empty `$ToolHandlerSha256`, multiple `SHELL` records, no same-agent `SHELL` record.
- Error handling and logging verification: assert the deficiency text for each rejection reason and the preserved "no SHELL deny observation" message.
- Coverage impact and targets for changed lines/modules: each new branch exercised by a test; module line coverage at least 85% with no drop against the Phase 0 baseline.
- Toolchain commands to run (format, lint, type-check, test): PowerShell loop per `.claude/rules/powershell.md`; the Pester suites listed in the Acceptance Criteria.
- Manual validation steps (if required): none; fixtures are in memory.


## Acceptance Criteria
- [ ] `Get-DiscoveryObservationEvidence` in `.claude/lib/discovery-validation/DiscoveryCapability.psm1` accepts a `SHELL` deny observation only when it has the same `agent_id` as the accepted sentinel observation, a `handler_sha256` equal (case-sensitive) to the non-empty registered tool handler hash, and an `observed_at` that parses, is not later than `Now`, and is no older than `TtlSeconds` (inclusive).
- [ ] A stale, future-dated, unparseable, or wrong-hash `SHELL` deny record yields `forbidden_tools_denied` false with a deficiency naming the reason (reusing the sentinel branch phrases "hash differs" and "is stale"), and the probe status is unsupported; `trusted_attribution` is unaffected.
- [ ] An invalid `SHELL` deny record earlier in the observation list does not mask a later valid one; `Get-DiscoveryObservationEvidence` returns `ForbiddenDenied` true with the valid record as `ShellRef`.
- [ ] The existing message "no SHELL deny observation from the attributed sentinel agent was recorded" is preserved when no same-agent `SHELL` deny record exists.
- [ ] Fresh, matching observations still produce a supported probe (regression).
- [ ] The mirrors `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` and `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` are byte-identical with the source, and the existing contract tests `DiscoveryValidation.Manifest.Tests.ps1` and `test_discovery_publication_contracts.py` pass.
- [ ] New Pester tests in `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` cover stale, wrong-hash, and future-dated `SHELL` deny records using in-memory records produced through the test-support writer (`DiscoveryGate.TestSupport.ps1`, with an optional `-Shell` override parameter on `Add-GateSentinelObservation`), with fail-before evidence recorded under the feature `evidence/regression-testing/` folder; no temporary files are created.
- [ ] PowerShell line coverage of the changed module meets the 85% threshold with no drop against the Phase 0 baseline, and `DiscoveryCapability.psm1` stays at or below 700 lines.
- [ ] No writer, schema, Python, TypeScript, or manifest change is made, and the other suites that import the module or support file (`DiscoverySentinelConsumption.Contract.Tests.ps1`, the claude/codex/copilot `discovery-capability.Tests.ps1` hook suites, `Test-DiscoveryHostCapability.Entry.Tests.ps1`) continue to pass.
- [ ] Full PowerShell toolchain pass completed (format, lint, test).

## Risks & Mitigations
- Technical or operational risks: mirror drift fails the contract tests; new branches left uncovered lower coverage; module growth beyond 700 lines; shared script-scope fixtures mutated by the new override.
- Mitigations and rollbacks: copy the final module bytes to both mirrors and run the contract tests; one test per new branch; keep the edit compact; copy the record hashtable before overriding in `-Shell`. Roll back by reverting the three module copies together.

## Rollout & Follow-up
- Release/rollout steps: ships with the next harness release; no push-down hash refresh is expected (to be confirmed by the orchestrator).
- Post-fix monitoring or clean-up tasks: none.
- Links: issue #1008; origin finding in the #980 code review (`docs/features/active/2026-10-17-legacy-discovery-and-parity-980/code-review.2026-10-30T10-19.md`); research in `research/research.md`.
