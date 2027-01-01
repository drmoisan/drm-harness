# 2026-10-30-discovery-malformed-root-grant-refuses-all-root-calls (Spec)

- **Issue:** #1007
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T00-05
- **Status:** Draft
- **Version:** 0.3 (clarification: the atomic helper's default seams, and the absent-directory tests that run them)
- **Work Mode:** full-bug
- **Research:** `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/research/research.2026-12-31T00-05.md`

## Context
The discovery root-grant consumer strictly decodes every `.json` file under the workspace `root-grants/` directory on every root call, and nothing prunes consumed or expired grants. One malformed or partially written grant file therefore refuses every root call for the workspace, including `run_discovery_doctor`.

The issue text cites `extensions/drm-copilot/src/discovery-root-grant.ts`. That path is stale: the repository is now drm-harness, and the consumer is `consumeRootGrant` in `extensions/drm-harness/src/discovery-root-grant.ts`.

Environment:
- OS/version: any (Windows 11 and Linux observed in review)
- Python version: n/a (TypeScript MCP server path)
- Command/flags used: any controlled discovery root call, e.g. `prepare_discovery_agent` or `run_discovery_doctor`
- Data source or fixture: a discovery workspace with a `root-grants/` directory

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Repro & Evidence
Steps to Reproduce:
1. Initialize a discovery workspace and issue at least one root grant through the PreToolUse hook.
2. Place a truncated or non-JSON file with a `.json` extension in `root-grants/` (simulates an interrupted write).
3. Invoke any controlled root call, including the doctor.

Expected:
The call selects and validates only the grant relevant to it. Undecodable neighbouring grants are skipped and reported. Fail-closed semantics apply to the selected grant only. Consumed or expired grants are pruned, and grant writes are atomic (write then rename).

Actual:
Every root call is refused because decoding the unrelated malformed file fails, and the condition persists until the file is removed by hand.

Observed behavior on current code (verified by code reading in the research record; no test was run):
- `prepare_discovery_agent` and every controlled root tool are refused with `AUTHORIZATION_RECORD_INVALID` when any `.json` file in `root-grants/` fails `decodeRootGrant` (for example the text `{`).
- `run_discovery_doctor` does not throw. `consumeOptionalRootGrant` catches the `DiscoveryAuthorizationError` and returns `null`, so the doctor downgrades its capability projection to `DISCOVERY_ENFORCEMENT_UNAVAILABLE ... (context-missing)` even when a valid doctor grant exists.
- The existing test "rejects a malformed grant in the partition instead of skipping it" in `extensions/drm-harness/test/discovery-root-grant.test.ts` pins the defective behavior as intended.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: identified in code review `docs/features/active/2026-10-17-legacy-discovery-and-parity-980/code-review.2026-10-30T10-19.md` (Minor).

## Scope & Non-Goals
- In scope:
  - Tolerant two-stage scan in `consumeRootGrant` (`extensions/drm-harness/src/discovery-root-grant.ts`): select by identity, strictly decode only the selected grant, skip and report undecodable or unreadable neighbours, ignore staging-name files.
  - Expiry-only pruning of decodable expired grants and their `.consumed` latch, best-effort and reported.
  - Skipped and pruned reporting on the consume result, and a skipped suffix on refusal messages.
  - Doctor reporting in `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`: one `DISCOVERY_ROOT_GRANT_SKIPPED` warning per skipped file, and the verified capability when a malformed unrelated grant is present.
  - PowerShell atomic write helper `Write-DiscoveryStoreFileAtomic` in `DiscoveryRootGrant.psm1`, used by the `WriteText` entry of `Get-DiscoveryDefaultStore` in `DiscoveryAuthorization.psm1`, with all three byte-identical copies of each module edited.
- Out of scope / non-goals:
  - `consumeToolAuthorization` in `extensions/drm-harness/src/discovery-authorization.ts`. It has the same decode-all loop over `<invocation>/authorizations/`, scoped to one invocation. It is a follow-up candidate.
  - The separate default store and non-atomic `WriteText` in `DiscoveryStartRecord.psm1`. It is a follow-up candidate.
  - `extensions/drm-harness/src/repo-automation-service-discovery.ts`. It is not edited; it is near the 500-line guidance tier and needs no change, because it propagates `consumeRootGrant` refusals unchanged.
  - Changing the grant file name (for example keying it by `input_sha256`) or the root-grant record schema (research approach B, rejected).
  - Quarantining or renaming undecodable files (research approach C, rejected).
  - Pruning undecodable files, orphan `*.staging-*` files, or unexpired grants.
  - A new store seam key in `Get-DiscoveryDefaultStore` or a new PowerShell module file.
  - Changes to `DiscoveryAuthorizationError` in `discovery-authorization-record.ts`.
- Explicitly excluded systems, integrations, or datasets:
  - `packages/discovery-runtime` (Python) and `packages/mcp-server`; neither reads `root-grants/`.
  - The MCP gate `admitControlledToolCall` in `mcp-discovery-authorization-gate.ts`; it receives the refusal message, including the skipped suffix, through the existing `withCode` path and is not edited.

## Root Cause Analysis
`consumeRootGrant` lists every entry in `root-grants/`, reads every name ending in `.json`, and passes every text to the strict decoder `decodeRootGrant`. The first decode failure throws `AUTHORIZATION_RECORD_INVALID` for the whole call before selection by `tool`, `operation`, and `input_sha256` runs. A file that has nothing to do with the call therefore refuses it.

Two conditions make the failure persistent and likely:
1. No code prunes grant files or `.consumed` latches, so a bad file stays until removed by hand.
2. The PowerShell writer is not atomic. `Get-DiscoveryDefaultStore` `WriteText` opens the final `grant-<nonce>.json` path with `FileMode.CreateNew` and writes into it, so a concurrent consumer can read an empty or partial file, and an interrupted hook leaves a truncated `.json` file permanently.

The defect was deferred from issue #980 by user decision so that feature could merge.

## Proposed Fix

### Design summary (what changes where):
Research design A is adopted.

1. `extensions/drm-harness/src/discovery-root-grant.ts`: replace the decode-all loop with a tolerant two-stage scan, add expiry-only pruning, and report skipped and pruned files.
2. `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`: the doctor obtains the skipped list on both the admitted and refused paths and emits one `DISCOVERY_ROOT_GRANT_SKIPPED` warning per skipped file.
3. `DiscoveryRootGrant.psm1` (three copies): add `Write-DiscoveryStoreFileAtomic`.
4. `DiscoveryAuthorization.psm1` (three copies): the `WriteText` entry of `Get-DiscoveryDefaultStore` delegates to `Write-DiscoveryStoreFileAtomic`.

### Boundaries and invariants to preserve:
- The grantable check (`isGrantableOperation`) runs before any store operation; a non-grantable call still throws `AUTHORIZATION_REQUEST_INVALID` with no store operation recorded.
- Fail-closed for the selected grant: a file whose identity fields equal the call and that fails strict decode refuses the call with `AUTHORIZATION_RECORD_INVALID`, and no latch is written.
- Refusal codes `DISCOVERY_HOST_BINDING_REQUIRED`, `AUTHORIZATION_CONSUMED`, `AUTHORIZATION_EXPIRED`, and `AUTHORIZATION_AMBIGUOUS` keep their current conditions and code prefixes.
- Replay protection: a grant that is current or not yet valid is never pruned, so a replay of a consumed, unexpired grant still finds its `.consumed` latch and is refused with `AUTHORIZATION_CONSUMED`.
- The grant file itself is never rewritten; consumption remains the exclusive creation of the `<grant>.json.consumed` latch.
- `decodeRootGrant` stays strict and its error messages (`Root grant record is malformed: <detail>`) are unchanged.
- The PowerShell grant path stays `<authority>/root-grants/grant-<nonce>.json`; the `Get-DiscoveryDefaultStore` key set stays exactly `EnsureDirectory, ListEntries, ReadText, ReplaceText, WriteText`.
- A `WriteText` failure still surfaces as a thrown error, so the existing `STORE` deny outcome in `Get-DiscoveryRootDecision` is unchanged.
- The three copies of each PowerShell module remain byte-identical.

### Dependencies or blocked work:
- None external. The work edits six distinct production PowerShell files (two modules times three copies), which exceeds the direct-mode PowerShell batch cap of three (`POWERSHELL_LARGE_PATH_REQUIRED`). The run uses the orchestrated large path, with the routing recorded in a non-terminal checkpoint before the first edit.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
See `## File Inventory`.

#### Functions/classes/CLI commands impacted:
- `consumeRootGrant` (behavior change, documented contract change).
- New exported `scanRootGrants({ location, io, tool, operation, digest, now })`: pure scan over the store seam that returns selected records, the selected-invalid file (if any), skipped files, and expired names. Exported so the doctor can obtain the skipped list without parsing message text.
- New exported `pruneExpiredRootGrants(io, directory, expiredNames)`: removes `<name>` then `<name>.consumed`, catches `DiscoveryAuthorityError` only, and returns pruned names and failures.
- New exported types `RootGrantSkip { name, reason }`, `RootGrantPruneFailure { name, detail }`, and the scan result type.
- `ConsumedRootGrant` gains `skipped` and `pruned`.
- `consumeOptionalRootGrant` returns the grant (or `null`) together with the skipped list; `projectDoctorCapability` appends the skip warnings.
- New PowerShell function `Write-DiscoveryStoreFileAtomic` (exported from `DiscoveryRootGrant.psm1`).
- `Get-DiscoveryDefaultStore` `WriteText` body.

#### Data flow and validation changes:
`consumeRootGrant` runs in this order:
1. Grantable check (unchanged, before any store operation).
2. Digest via `computeInputDigest`.
3. Scan. For each entry name ending in `.json` (names such as `<final>.staging-<nonce>` and `<grant>.json.consumed` are ignored by the suffix filter):
   - An `AUTHORITY_IO` read error, or text that is not JSON or not an object, is skipped and reported with a reason. Identity cannot be read without the text, so such a file is a neighbour by construction.
   - A file whose `tool`, `operation`, and `input_sha256` (read as strings) equal the call is selected and passed to `decodeRootGrant`. A decode failure is recorded as the selected-invalid file.
   - A non-selected file is strictly decoded only to decide pruning. A decode failure skips and reports it. A decodable file with `expires_at <= now` is listed as expired.
   - A selected decodable file with `expires_at <= now` is also listed as expired.
   - For each selected decodable file, the scan reads whether its `.consumed` latch exists and records that state, before any pruning.
4. Prune the expired names (best-effort; see error handling).
5. If a selected file failed strict decode, throw `AUTHORIZATION_RECORD_INVALID` naming the file.
6. Existing candidate, live, current, and ambiguous chain over the decoded selected records, with the live check using the latch state recorded by the scan, so a consumed, expired grant is still refused with `AUTHORIZATION_CONSUMED` after its files are pruned.
7. Latch creation via `io.createExclusive`, unchanged.

Every refusal raised after the scan appends a deterministic suffix when files were skipped, of the form `; skipped <n> undecodable root grant file(s): <name> (<reason>)[, ...]`.

Not-yet-valid grants (`issued_at > now`) and current grants are never pruned. Undecodable files are never pruned, because their age is unknown and an older non-atomic hook may still be writing them.

PowerShell `Write-DiscoveryStoreFileAtomic -Path -Text -StagingPath [-CreateNew] [-MoveNoReplace] [-Remove]`:
1. Create the staging file through `-CreateNew {param($Path, [byte[]]$Bytes)}` (default: `[IO.File]::Open(stage, CreateNew, Write, None)`, write, dispose in a `finally`).
2. Publish through `-MoveNoReplace {param($Source, $Destination)}` (default: `[IO.File]::Move(stage, final, $false)`).
3. On failure of either step, remove the stage through `-Remove {param($Path)}` (default: `[IO.File]::Delete(stage)`) best-effort and rethrow the original error. A failure of `-Remove` is written to the verbose stream and never replaces the original error.
The function declares `SupportsShouldProcess`. `Get-DiscoveryDefaultStore` `WriteText` calls it with `StagingPath = "$Path.staging-$(Get-DiscoveryAuthorizationNonce)"`. The staging name does not end in `.json`, so the consumer never reads a staged file. Paths are built with `/`, and the `.json` and `.staging-` suffixes are lowercase.

#### Error handling and logging updates:
- Pruning catches `DiscoveryAuthorityError` only (for example `AUTHORITY_IO` on Windows `EPERM`/`EBUSY`). Each failure is returned as a `RootGrantPruneFailure` on the result and is never rethrown; the call outcome is unchanged. `ENOENT` is already ignored by `createNodeAuthorityStoreIO().remove`, so concurrent pruners are benign. This is explicit, reported handling, not a silent catch.
- Removal order is grant file first, then latch. A crash between the two leaves an orphan latch that matches no `.json` file and is harmless.
- The doctor emits one finding per skipped file: code `DISCOVERY_ROOT_GRANT_SKIPPED`, `severity: "warning"`, `pointer: "/summary/deployment"`, and a `next_action` that names the file for removal. The constant is defined locally in the agent file or in `discovery-capability-record.ts`.
- The PowerShell helper rethrows the original error after removing the stage, so the caller's existing `STORE` deny path reports it.

#### Rollback/feature-flag considerations (if applicable):
No feature flag. Rollback is a revert of the TypeScript and PowerShell changes; no data migration is involved, and grants written by either version are readable by the other.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
- `ConsumedRootGrant` keeps `rootGrantRef`, `host`, `sessionId`, `parentAgentId`, `path`, and `record`, and adds `skipped: readonly RootGrantSkip[]` and `pruned: { names: readonly string[]; failures: readonly RootGrantPruneFailure[] }` (exact shape fixed by the plan).
- Refusal message suffix format as stated under Data flow.
- Doctor `discovery.findings` gains zero or more `DISCOVERY_ROOT_GRANT_SKIPPED` warnings.
- Grant record JSON shape and file name are unchanged.

#### Required configuration keys and defaults:
None. The grant TTL default (300 s) is unchanged.

#### Backward-compatibility expectations:
- Deliberate contract change: a refusal may now prune expired grants. The current `consumeRootGrant` docblock statements "Every `.json` entry ... is decoded strictly" and "A refusal before the latch leaves every grant untouched" no longer hold and are rewritten to describe the selected-only strict decode and expiry-only pruning.
- Side effect: tool authorizations and sentinel observations written through the same `Get-DiscoveryDefaultStore` `WriteText` seam also become atomic (staged under a non-`.json` name, then published without replacement). The `Get-DiscoveryDefaultStore` docblock changes from "WriteText creates the file exclusively" to "stages then publishes without replacement".
- Grants written by older pushed-down hook copies (non-atomic, same file name) are consumed by the new scanner. A truncated file belonging to the call itself still refuses that one call with `DISCOVERY_HOST_BINDING_REQUIRED`, which is accepted fail-closed behavior.

#### Performance constraints (latency/throughput/memory):
The scan remains one read per `.json` entry per call. Directory size stays bounded because expired grants are pruned. Pruning adds at most two removals per expired grant.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
  - The server knows only `tool`, `operation`, and the recomputed `input_sha256` of a call; selection by file name is not possible, so a directory scan is required.
  - `computeInputDigest` (TypeScript) and `Get-DiscoveryInputDigest` (PowerShell) produce the same digest.
  - No PowerShell code reads `root-grants/`; the hook only writes.
- Constraints (budget, performance, compatibility):
  - File sizes: `DiscoveryAuthorization.psm1` is near the 500-line guidance tier, so the helper is placed in `DiscoveryRootGrant.psm1` and `DiscoveryAuthorization.psm1` changes by about two lines. `discovery-root-grant.ts` stays below 500 lines; if a split is needed, a new production file requires its own 90/75 entry in `extensions/drm-harness/jest.discovery-coverage.json`. New Jest tests move to a sibling file such as `discovery-root-grant.scan.test.ts` if `discovery-root-grant.test.ts` would pass 500 lines.
  - Large-path routing is required for the PowerShell edits.
  - Tests must not create temporary files.
- External dependencies (services, libraries, releases):
  - .NET `File.Move(source, destination, overwrite: false)`: on Linux and macOS it uses `rename()` when the destination is absent and throws on `EEXIST`; on Windows it maps to `MoveFileEx` without `MOVEFILE_REPLACE_EXISTING`. The Windows behavior is the documented .NET behavior and was not re-verified by the research.
  - The pushed-down hook copies and the installed extension ship on separate release cadences.

## Data / API / Config Impact
- User-facing or API changes: refusal messages may carry the skipped suffix; the doctor may report `DISCOVERY_ROOT_GRANT_SKIPPED` warnings; the doctor reports the verified capability in the presence of a malformed unrelated grant.
- Data or migration considerations: expired grants and their latches are removed from `root-grants/` on root calls. Existing orphan `*.staging-*` files (none exist before this change) are an accepted residual; nothing prunes them.
- Logging/telemetry updates (if any): diagnostics are carried on the result (`skipped`, `pruned`) and in doctor findings; no new logger.
- Compatibility notes (CLI flags, config schemas, versioning): no schema, file name, CLI flag, or pack-manifest change. No new module file, so manifests and expected-path lists are unchanged.

## File Inventory

Production (TypeScript):
- `extensions/drm-harness/src/discovery-root-grant.ts`
- `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`
- Optional: `extensions/drm-harness/src/discovery-capability-record.ts` (only if the finding code constant is placed there)

Production (PowerShell, each with all three byte-identical copies):
- `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthorization.psm1`
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`

Tests:
- `extensions/drm-harness/test/discovery-root-grant.test.ts` (replace the decode-all test; add scan, prune, and suffix tests), or a sibling `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` if size requires.
- `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` (doctor with a malformed unrelated grant).
- `extensions/drm-harness/test/discovery-store-test-helpers.ts` (a `failRemoveWith` toggle on `MemoryStoreIO` that can raise a `DiscoveryAuthorityError` or a plain `Error`, following the existing `failPublish` pattern).
- `tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1` (atomic helper tests with scriptblock fakes).
- `tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1` (optional: default `WriteText` delegates to `Write-DiscoveryStoreFileAtomic`, via `Mock -ModuleName DiscoveryAuthorization`).

Mirror and parity contract tests (run, not edited):
- `tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1`
- `tests/scripts/dev_tools/test_discovery_publication_contracts.py`
- `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and the pack-manifest completeness and dependency-closure tests.

Docs:
- Docblocks in `discovery-root-grant.ts` and `DiscoveryAuthorization.psm1`. The plan confirms whether `.dev/engineering/legacy-discovery-and-parity/architecture.md` and `enforcement.md` describe decode-all behavior and, if so, updates one sentence in each.

## Test Strategy
Seeded from issue:

- [ ] Unit coverage areas: grant selection ignores undecodable neighbours; malformed selected grant still refuses; pruning of expired and consumed grants; atomic write via temp-name plus rename (in-memory filesystem fake, no temp files in tests).
- [ ] Integration scenario to retest: doctor succeeds with a malformed unrelated grant present.
- [ ] Manual verification notes: confirm the hook-side grant writer (PowerShell) also writes atomically.

- Regression tests to add or update:
  - Replace "rejects a malformed grant in the partition instead of skipping it" with skip-and-report tests.
  - New skipped-neighbour admission test (`[expect-fail]` on current code: it fails with `AUTHORIZATION_RECORD_INVALID`).
  - New doctor test with a malformed unrelated grant (`[expect-fail]` on current code: it reports `context-missing`).
  - Extend "consumes the current grant beside an expired one issued for the same call" and "refuses an expired grant and a grant not yet valid" with pruning assertions.
- Unit tests (Jest and Pester) for the fixed behavior and boundaries:
  - Jest, all through `MemoryStoreIO`: skipped neighbour (not JSON, not an object, unreadable, envelope-invalid non-selected); selected-malformed refusal; selected-identity with invalid envelope refusal; expired grant and latch pruned; current latched grant not pruned and replay `AUTHORIZATION_CONSUMED`; not-yet-valid grant not pruned; prune failure reported and outcome unchanged; refusal message suffix; staging-name files ignored; grantable check still precedes any store operation.
  - Pester, with scriptblock fakes: order is stage create then move; move failure removes the stage and rethrows; an existing destination throws; create failure removes the stage and rethrows; the stage name does not end in `.json`; `-WhatIf` performs no seam call.
  - Pester, default seams of `Write-DiscoveryStoreFileAtomic`: the defaults run only against a path in a directory that does not exist, where each one fails and creates nothing; the tests assert that the directory, the final path, and the stage are absent before and after the call. The exact arguments of each default are pinned through the function's syntax tree. No default runs where it could succeed.
- Edge cases and negative scenarios: empty `root-grants/`; only undecodable files present (refusal `DISCOVERY_HOST_BINDING_REQUIRED` with suffix); `expires_at` exactly equal to `now` (pruned and refused as expired); orphan `.consumed` latch with no grant.
- Error handling and logging verification: prune failures appear in `pruned.failures`; skip reasons appear in `skipped`; doctor warning fields (`code`, `severity`, `pointer`, `next_action`) are asserted.
- Coverage impact and targets for changed lines/modules: `discovery-root-grant.ts` and `repo-automation-service-discovery-agent.ts` meet their 90% line and 75% branch entries in `extensions/drm-harness/jest.discovery-coverage.json`; `DiscoveryRootGrant.psm1` meets 85% line coverage (the real `[IO.File]` defaults stay one-line scriptblocks, and the absent-directory tests run them). Per-file figures are compared with the Phase 0 baseline; for PowerShell the compared figure is line coverage.
- Toolchain commands to run (format, lint, type-check, architecture, unit, contract, integration): per language per the mandatory toolchain loop; task checks use `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <paths>` and the launcher `pester` suite with `-TestPath` (suite names confirmed against `config/test-cadence.json` by the plan).
- Manual validation steps (if required): optional live hook run on Windows and Linux writing a grant; not required for acceptance, because the atomic helper is proven through seams, the syntax tree of its defaults, and the absent-directory tests.
- Evidence: fail-before evidence under `<FEATURE>/evidence/regression-testing/`, baseline under `<FEATURE>/evidence/baseline/`, with clock-read timestamps.

## Acceptance Criteria
- [ ] A root call whose own grant is valid is admitted and its `.consumed` latch is written when an undecodable `.json` neighbour exists in `root-grants/`, and the result's `skipped` list names that neighbour with a reason.
- [ ] A selected file (its `tool`, `operation`, and `input_sha256` equal the call) that fails strict decode refuses the call with `AUTHORIZATION_RECORD_INVALID` naming the file, and no latch is written.
- [ ] Refusals for no candidate, consumed, expired, and ambiguous candidates keep the codes `DISCOVERY_HOST_BINDING_REQUIRED`, `AUTHORIZATION_CONSUMED`, `AUTHORIZATION_EXPIRED`, and `AUTHORIZATION_AMBIGUOUS`, and each refusal message carries the skipped suffix when files were skipped and no suffix when none were.
- [ ] After a scan that passed the grantable check, each decodable grant with `expires_at <= now` is removed together with its `.consumed` latch, and the removed names appear in the result's `pruned` list.
- [ ] Current and not-yet-valid grants are not pruned, and a replay of a consumed, unexpired grant is refused with `AUTHORIZATION_CONSUMED`; a replay of a consumed, expired grant is also refused with `AUTHORIZATION_CONSUMED`, decided from the latch state read before pruning.
- [ ] A prune failure raised as `DiscoveryAuthorityError` does not change the call outcome and is reported in the result's prune failures; any other error raised by a removal propagates out of `consumeRootGrant`.
- [ ] Files whose names do not end in `.json` (including `*.staging-*` and `*.consumed`) are neither read nor reported as skipped.
- [ ] A non-grantable call still throws `AUTHORIZATION_REQUEST_INVALID` with no store operation recorded.
- [ ] With a valid doctor grant and a malformed unrelated grant present, `run_discovery_doctor` reports the verified capability and a `DISCOVERY_ROOT_GRANT_SKIPPED` warning finding for that file and no other skip finding, with `severity` `warning`, `pointer` `/summary/deployment`, and a `next_action` naming the file.
- [ ] The doctor emits a `DISCOVERY_ROOT_GRANT_SKIPPED` warning for each skipped file on the refused path as well as on the admitted path.
- [ ] `Write-DiscoveryStoreFileAtomic` creates the staging file before publishing, stages under a name that does not end in `.json`, publishes without replacement, throws when the destination exists, and on a create or publish failure removes the stage and rethrows the original error.
- [ ] `Get-DiscoveryDefaultStore` `WriteText` delegates to `Write-DiscoveryStoreFileAtomic` with a `<path>.staging-<nonce>` staging path, and its key set remains `EnsureDirectory, ListEntries, ReadText, ReplaceText, WriteText`.
- [ ] Existing root-decision assertions on `RecordPath` (`root-grants/grant-<nonce>.json`) and `$store.Writes` pass unchanged.
- [ ] The `consumeRootGrant` docblock states the selected-only strict decode and that a refusal may prune expired grants, and the `Get-DiscoveryDefaultStore` docblock states that `WriteText` stages then publishes without replacement.
- [ ] The existing test "rejects a malformed grant in the partition instead of skipping it" is replaced by skip-and-report tests and no longer exists.
- [ ] Each PowerShell module copy listed under `## File Inventory` (`.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, and `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/`) is byte-identical to its `.claude/lib/discovery-validation/` source, and `DiscoveryValidation.Manifest.Tests.ps1`, `test_discovery_publication_contracts.py`, and the push-down resource contract tests pass.
- [ ] Per-file coverage for `extensions/drm-harness/src/discovery-root-grant.ts` and `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` meets their 90% line and 75% branch entries in `jest.discovery-coverage.json`, and `DiscoveryRootGrant.psm1` meets 85% line coverage.
- [ ] No new or changed test creates temporary or real files; Jest tests use `MemoryStoreIO`, and Pester tests use scriptblock fakes, except that the default seams of `Write-DiscoveryStoreFileAtomic` run against a directory that does not exist, where they create nothing.
- [x] Fail-before evidence under `evidence/regression-testing/` shows the skipped-neighbour admission test failing on the pre-fix code with `AUTHORIZATION_RECORD_INVALID`.
- [ ] `consumeToolAuthorization`, `DiscoveryStartRecord.psm1`, and `repo-automation-service-discovery.ts` are unchanged on the branch.
- [ ] The full toolchain loop passes for TypeScript and PowerShell in a single clean pass.

## Risks & Mitigations
- Technical or operational risks:
  - The contract change (a refusal may prune expired grants) could surprise reviewers.
  - Replay safety depends on the expiry-only prune rule; a later change that prunes latched, unexpired grants reopens a replay window.
  - A `catch` around `io.remove` could be read as silent error handling.
  - Older pushed-down hook copies stay non-atomic until a push-down refresh; a truncated file for the call itself still refuses that call.
  - A hook killed between staging and publish leaves a `*.staging-*` file that nothing prunes (accepted residual).
  - Mirror drift: editing one PowerShell copy without the other two fails the parity contract tests.
  - Six PowerShell files exceed the direct-mode batch budget.
  - Isolated subagents run the default branch's hook copies, so the writer change is proven by Pester only, not by a live hook run.
  - Pester `Mock` leakage across shard files.
  - A default-seam test pointed at an existing directory would create a real file.
- Mitigations and rollbacks:
  - State the contract change in this spec and in both docblocks.
  - Pin replay safety with the current-latched-grant test.
  - Narrow the prune catch to `DiscoveryAuthorityError` and return every failure on the result, covered by a test.
  - The skip path keeps older non-atomic writes from refusing unrelated calls.
  - Each PowerShell edit task names all three copies; no new module file is added.
  - Record large-path routing in the checkpoint before the first edit.
  - Inject seams as scriptblock parameters and scope mocks with `-ModuleName` inside `It`/`BeforeEach`.
  - The default-seam tests assert that their directory is absent before and after the call.
  - Rollback is a revert; no data migration.

## Rollout & Follow-up
- Release/rollout steps: ships with the next extension release and push-down refresh; the consumer change takes effect with the installed extension, the writer change with the pushed-down hook modules.
- Post-fix monitoring or clean-up tasks: follow-up candidates for the same decode-all pattern in `consumeToolAuthorization` and the non-atomic `WriteText` in `DiscoveryStartRecord.psm1`; optional pruning of orphan `*.staging-*` files if a file-age seam is added.
- Links: issue https://github.com/drmoisan/drm-copilot/issues/1007; research `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/research/research.2026-12-31T00-05.md`; origin review `docs/features/active/2026-10-17-legacy-discovery-and-parity-980/code-review.2026-10-30T10-19.md`.
