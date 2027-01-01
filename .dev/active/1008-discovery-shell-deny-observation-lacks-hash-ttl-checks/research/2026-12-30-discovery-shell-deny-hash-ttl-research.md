# Research: issue #1008, SHELL deny observation lacks handler-hash and TTL checks

Scope: `.claude/lib/discovery-validation/DiscoveryCapability.psm1` and its mirrors. All findings below were verified by reading files in the worktree. Items needing `git` or `gh` are marked "orchestrator to confirm".

## 1. Current State

### Evaluating function
`Get-DiscoveryObservationEvidence` in `DiscoveryCapability.psm1` (parameters `Observations`, `ToolHandlerSha256`, `Now`, `TtlSeconds`) derives both `trusted_attribution` and `forbidden_tools_denied`. It returns `TrustedAttribution`, `ForbiddenDenied`, `Deficiencies`, `SentinelRef`, `ShellRef`.

Sentinel-tool half (strict):
- Candidates are observations with `code` -ceq `SENTINEL` and `tool` -ceq `discovery_capability_sentinel`.
- Each candidate runs an `if/elseif` chain that sets `$problem`:
  1. empty `agent_id` or `agent_type` not -ceq `discovery-capability-sentinel`: "carries no sentinel agent identity".
  2. `state` not `issued` or consumer latch not `present`: "was not consumed ...".
  3. `$ToolHandlerSha256` empty or `candidate['handler_sha256']` -cne `$ToolHandlerSha256`: "was recorded by a tool handler whose hash differs from the registered handler".
  4. `observed_at` unparseable (via `ConvertTo-DiscoveryObservationInstant`), older than `TtlSeconds` relative to `Now`, or later than `Now`: "is stale".
- The first candidate with no problem becomes `$accepted`. Each rejected candidate adds a `trusted_attribution` deficiency "sentinel observation <ref> <problem>".

Hash and TTL sources:
- `$ToolHandlerSha256` is the SHA-256 of the registered tool handler file. `Get-DiscoveryCapabilityObservation` computes it with `Get-DiscoveryBytesSha256Hex` over the bytes read for the `tool` entry of the per-host `$script:HostLayout`. It passes null when there is no tool handler.
- `$TtlSeconds` is the `Get-DiscoveryCapabilityObservation` parameter, default 3600. `Now` is the `-Now` parameter.

SHELL deny half (the defect): after acceptance, the function takes the first observation where `code` -ceq `SHELL`, `decision` -ceq `deny`, and `agent_id` -ceq the accepted `agent_id`. It checks no `handler_sha256`, no `observed_at`, and no `agent_type`. If none matches, it adds the deficiency "no SHELL deny observation from the attributed sentinel agent was recorded". Because the filter runs before `Select-Object -First 1`, a stale record sitting before a valid one would also mask it; the fix must filter on validity before selecting.

The comment block of the function states "forbidden_tools_denied holds only for a SHELL deny observation from the same agent_id" and must be updated with the fix.

## 2. Mirrors and Byte-Identity Pins

Copies of `DiscoveryCapability.psm1` (Glob `**/DiscoveryCapability*`; exactly three):
1. `.claude/lib/discovery-validation/DiscoveryCapability.psm1` (source)
2. `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1`
3. `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` (Codex shared-lib resource, published as `.codex/lib/discovery-validation/DiscoveryCapability.psm1`)

There is no copy under `.codex/lib/` or in `codex-and-agents-customizations/`. The Codex pack manifest `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` lists `.codex/lib/discovery-validation/DiscoveryCapability.psm1` and is fed from copy 3. The Claude `core.json` lists `.claude/lib/discovery-validation/DiscoveryCapability.psm1`. No manifest edit is needed because no file is added.

Pinning tests (hash comparisons; none need updating, but all must pass after the edit):
- `tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1`: Describe "DiscoveryValidation bundle mirror byte identity" (repo vs claude-customizations) and the test "stores each shared helper byte-identically under the Codex resource directory and lists its .codex/lib destination in core.json" (repo vs `resources/lib/...`).
- `tests/scripts/dev_tools/test_discovery_publication_contracts.py`: compares `.claude/lib/discovery-validation/<helper>` with the Claude bundle and with `CODEX_SHARED_LIB`, and checks both manifests.
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (general Claude bundle equality, per the execution-environment brief).
- `extensions/drm-harness/test/packaging/discovery-resources.test.ts` lists the file for packaging.

Whether a published `.push-down-manifest.json` hash needs refreshing is a push-down matter: orchestrator to confirm (not expected).

## 3. Observation Record Shape and the Deny Writer

Writer: `Get-DiscoverySentinelDecision` in `.claude/lib/discovery-validation/DiscoveryObservation.psm1`. For a `shell` tool family it sets decision `deny`, code `SHELL`. It builds the record through `ConvertTo-DiscoveryHostObservationRecord`, the same function that builds the sentinel-tool record, and writes it with `Write-DiscoveryHostObservation`.

`ConvertTo-DiscoveryHostObservationRecord` always sets `handler_sha256 = $HandlerSha256` and `observed_at = $Now` (UTC, format `yyyy-MM-dd'T'HH:mm:ss'Z'`), plus `agent_id`, `agent_type`, `decision`, `code`, `tool_name`, `host`, `session_id`. Only the sentinel-tool record also gets `tool`, `input_sha256`, `expires_at`, `state`. The SHELL deny record therefore records a handler hash and `observed_at` in the same way as the sentinel-tool record, so the fix needs no writer change and no schema change (`schemas/discovery/v2/host-observation.schema.json` already requires `handler_sha256`). The deny record's hash is the same gate handler hash, so comparing it with `$ToolHandlerSha256` is correct. Fixture `tests/fixtures/discovery_host/sentinel-consumption.json` confirms the SHELL record carries `handler_sha256`.

The deny record has no latch and no `expires_at`, so the freshness test uses `observed_at` and `TtlSeconds` only.

## 4. Existing Pester Tests

File: `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1`. It seeds an in-memory store (`Get-GateStore`, hashtable `Files`) with `Add-GateSentinelObservation` from `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1`. No temporary files; file bytes come through a `ReadBytes` seam (`Get-ProbeReader`) and `-Now $script:GateNow`.

Relevant tests (Describe 'observation evidence'):
- `reports <HostName> unsupported naming <Control> for <Name>` (`-ForEach` rows: no observation (two controls), Codex-shaped without agent_id, stale observation, handler-hash mismatch, unconsumed grant, "a shell deny from another agent" via `NoShell`). The stale and hash rows seed `Tool = @{ ... }` overrides on the sentinel-tool record only.
- `accepts a later valid observation when an earlier sentinel observation is rejected` (calls `Get-DiscoveryObservationEvidence` directly with `-ToolHandlerSha256` from the real handler file and `-TtlSeconds 3600`).
- Others cover rewritten-as-consumed, supported status, and attestation keys.
Other suites that import the module or support file: `DiscoverySentinelConsumption.Contract.Tests.ps1`, `tests/scripts/{claude,codex}-hooks/discovery-capability.Tests.ps1`, `tests/scripts/copilot-hooks/discovery-capability.Tests.ps1`, `tests/scripts/dev-tools/Test-DiscoveryHostCapability.Entry.Tests.ps1`. Re-run for regressions; they use fresh matching observations.

Seam gap: `Add-GateSentinelObservation` has `-Tool` overrides but no override for the SHELL record (only `-NoShell`). The fix needs a new optional `-Shell [hashtable]` parameter (default `@{}`) applied to the shell record after `Get-GateSentinelRecord`, mirroring the `-Tool` loop. Existing callers are unaffected.

## 5. Ports

No Python or TypeScript port of the evidence logic. `extensions/drm-harness/src/discovery-capabilities.ts` and `discovery-capability-record.ts` handle the recorded attestation (`ttlSeconds` at record level) and do not evaluate SHELL deny observations. Searches for `SHELL`, `ShellRef`, and `forbidden_tools_denied` in `*.py`, `*.ts`, `*.ps1`, `*.psm1` found only the PowerShell module, its test suites, schema test support, and TS consumers of already-computed controls. No parallel change is needed.

## 6. File Sizes

- `DiscoveryCapability.psm1`: 501 lines (just over the 500 guidance tier; below 700/800). Mirrors are byte-identical so equal.
- `DiscoveryCapability.Tests.ps1`: 326 lines.
- `DiscoveryGate.TestSupport.ps1`: 286 lines.
Counts from a Grep count of `^`; orchestrator may re-confirm with `wc -l`. An edit of about 4 to 8 lines keeps the module under 700.

## 7. Recommended Fix

Approaches considered:
- A (recommended): in `Get-DiscoveryObservationEvidence`, extend the SHELL filter to require `handler_sha256` -ceq a non-empty `$ToolHandlerSha256` and `observed_at` within TTL and not in the future, reusing `ConvertTo-DiscoveryObservationInstant` and the sentinel branch's comparison expression. Add a deficiency naming the rejected reason.
- B: extract a shared freshness helper used by both halves. Cleaner, but a larger diff in a module already at 501 lines, and it touches the working sentinel branch.
Rejected: B, and any writer change (the writer already records both fields).

Design for A:
1. Compute `$nowUtc = $Now.ToUniversalTime()` once. For each record with `code` SHELL, `decision` deny and matching `agent_id`, evaluate hash ok (`-not [string]::IsNullOrEmpty($ToolHandlerSha256) -and [string]$_['handler_sha256'] -ceq $ToolHandlerSha256`) and time ok (parsed instant non-null, `($nowUtc - $instant).TotalSeconds -le $TtlSeconds`, `$instant -le $nowUtc`). Select the first record passing both, so an earlier stale record cannot mask a fresh one.
2. When no record passes but a same-agent SHELL deny exists, add a `forbidden_tools_denied` deficiency such as "SHELL deny observation <ref> was recorded by a tool handler whose hash differs from the registered handler" or "... is stale". Otherwise keep "no SHELL deny observation from the attributed sentinel agent was recorded" so existing `-BeLike '*no SHELL deny observation*'` rows stay valid.
3. Update the function comment. Copy the final file byte-identically (LF endings) to both mirrors.

Tests to add in `DiscoveryCapability.Tests.ps1`, using the new `-Shell` seam:
- Fail before, pass after: stale SHELL deny (`-Shell @{ observed_at = '2026-10-22T10:00:00Z' }` with a valid sentinel-tool pair): status unsupported, `forbidden_tools_denied` false, `trusted_attribution` still true, finding text "is stale".
- Fail before, pass after: wrong-hash SHELL deny (`-Shell @{ handler_sha256 = ('f' * 64) }`): unsupported, `forbidden_tools_denied` false, text "hash differs".
- Fail before, pass after (optional): future-dated SHELL deny.
- Pass before and after (regression guard): fresh matching SHELL deny (the default seed, covered by existing supported-status tests), plus a direct `Get-DiscoveryObservationEvidence` case with a stale SHELL record and a fresh one in the same store yielding `ForbiddenDenied` true and `ShellRef` of the fresh one (give the stale record a distinct `observation_ref` and `id`, and add the second record as a second `Files` key in the in-memory store).
All fixtures stay in memory; no temporary files.

## 8. Behavior Semantics

Success: `forbidden_tools_denied` is true only if a same-agent SHELL deny record has the registered tool handler hash and `observed_at` within `TtlSeconds` (inclusive) and not after `Now`. Failure: any other case yields a deficiency and status becomes unsupported. Edge cases: null or empty `$ToolHandlerSha256` rejects; unparseable `observed_at` rejects; multiple SHELL records are evaluated independently.

## Numeric Derivation Evidence

Not applicable: no numeric acceptance count is proposed. The line counts in section 6 are reported facts, not a spec criterion.

## Pre-Mortem

- Review checklists: a reviewer could flag deficiency messages or the function comment as inconsistent with the sentinel branch; mitigation: reuse the sentinel branch phrases ("hash differs", "is stale") and update the comment text.
- Coverage: new branches (hash mismatch, stale, future) in a file under the 85% PowerShell line threshold could go uncovered; mitigation: the seeded tests above exercise each new branch, and the full Pester gate is compared with the Phase 0 baseline.
- Mirror parity: an edit to `.claude/lib/...` without the same bytes in `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/` and `extensions/drm-harness/resources/lib/discovery-validation/` fails `DiscoveryValidation.Manifest.Tests.ps1` and `test_discovery_publication_contracts.py`; mitigation: copy the final bytes to both mirrors and run those contract tests. Three production PowerShell files equal the direct-mode batch budget of three; the support file is a test file and does not count.
- File size: the module is already 501 lines; the change must stay below 700 (guidance only, no gate fails), and the test file stays near 400 lines; mitigation: keep the edit compact and record sizes in review.
- Test isolation: the new `-Shell` override and any second record must live in the in-memory `Store.Files` and must not alter shared script-scope fixtures (`$script:GateSentinelFixture`); mitigation: override only the freshly built record hashtable and add no temporary files.
- CI-only behavior: the tests read repository handler bytes through `Join-Path $script:RepoRoot` and use no drive-letter paths, `artifacts/` state, or `origin/main`, so Linux and Windows shards behave alike; mitigation: keep path building through `Join-Path` and forward-slash fixtures.
- Evidence: a fail-before run needs the new tests executed against the unmodified module; mitigation: write the tests first and record the failing Pester run under `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/evidence/regression-testing/` with Timestamp, Command, and EXIT_CODE (an exception dossier only if impossible).

## Items for the Orchestrator

- Confirm the original code-review finding in `docs/features/active/2026-10-17-legacy-discovery-and-parity-980/code-review.2026-10-30T10-19.md` or its `.dev` equivalent; not located or read here.
- Confirm no push-down manifest hash refresh is required.
- Confirm physical line counts with `wc -l`.
