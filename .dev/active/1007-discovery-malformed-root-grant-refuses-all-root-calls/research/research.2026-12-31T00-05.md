# Research: discovery malformed root grant refuses all root calls (Issue #1007)

- Timestamp: 2026-12-31T00-05 (UTC, read from a network time service because this agent has no shell clock)
- Work mode: full-bug
- Scope: the TypeScript root-grant consumer, the PowerShell root-grant writer, their tests, mirrors, and gates.
- Method: read-only inspection with Read, Grep, Glob, and one WebFetch of the .NET runtime source. No command was run. Facts that need `git` or `gh` are marked `ORCHESTRATOR-CONFIRM`.

Issue line numbers (`extensions/drm-copilot/src/discovery-root-grant.ts` lines 228-245) are stale. The repository is now drm-harness, and the consumer is `extensions/drm-harness/src/discovery-root-grant.ts`. The decode-all loop is still in `consumeRootGrant` of that file.

## 1. Current Consumer

File: `extensions/drm-harness/src/discovery-root-grant.ts` (311 lines).

Exported symbols:
- `ROOT_GRANT_SCHEMA`, `ROOT_GRANTS_PARTITION` (`"root-grants"`), `ROOT_GRANT_CONSUMED_SUFFIX` (`".consumed"`), `ROOT_GRANT_RECORD_KEYS` (16 keys).
- `RootGrantRecord`, `ConsumedRootGrant` (`rootGrantRef`, `host`, `sessionId`, `parentAgentId`, `path`, `record`), `ConsumeRootGrantOptions` (`location`, `io`, `tool`, `operation`, `inputs`, `now`).
- `rootGrantsDirectory(location)`, which returns `<location.directory>/root-grants`.
- `decodeRootGrant(text)`, a strict decoder. It throws `AUTHORIZATION_RECORD_INVALID` (`"Root grant record is malformed: <detail>"`, where detail is `not JSON`, `not an object`, `key set`, or `envelope fields`).
- `consumeRootGrant(options)`.

Private helpers: `refuseNamed`, `recordInvalid`, `isGrantableOperation`.

`consumeRootGrant` runs in this order:
1. `isGrantableOperation(tool, operation)`. A failure throws `AUTHORIZATION_REQUEST_INVALID` before any store operation. A test pins that no store operation runs.
2. `digest = computeInputDigest(tool, operation, inputs)`.
3. Enumeration. `io.listEntries(directory)` returns the sorted entry names. Every name ending in `.json` is read with `io.readText`. A `null` result is skipped, and any other read error propagates. **Every** text is passed to `decodeRootGrant`. The first decode failure throws `AUTHORIZATION_RECORD_INVALID` for the whole call. This is the defect.
4. Selection. Decoded records whose `tool`, `operation`, and `input_sha256` equal the call are candidates. With no candidates, the call throws `DISCOVERY_HOST_BINDING_REQUIRED`.
5. Liveness. A candidate is live when `state === "issued"` and no `<path>.consumed` latch exists. With no live candidate, the call throws `AUTHORIZATION_CONSUMED`.
6. Expiry. A live record is current when `issued_at <= now < expires_at`, comparing `Date.parse` values. With no current record, the call throws `AUTHORIZATION_EXPIRED`. With more than one, it throws `AUTHORIZATION_AMBIGUOUS`.
7. Consumption. `io.createExclusive("<path>.consumed", canonicalJson({consumed_at, grant_ref}))` creates the latch. `AUTHORITY_LOCKED` maps to `AUTHORIZATION_CONSUMED` ("consumed concurrently"), and every other error propagates. The grant file itself is never rewritten.

How consumption and expiry are represented: a grant is consumed by a sibling latch file `<grant>.json.consumed`. The record's `state` field is always `issued` when the writer creates it. Expiry is the `expires_at` field, which the writer sets to `issued_at` + TTL (default 300 s). Nothing removes grant or latch files. There is no pruning anywhere in `src/`.

### Callers (complete; from a grep of `consumeRootGrant` over `extensions/drm-harness/src`, `test`, `packages`, `src`, and `tests`)

| Caller | File | Behavior on refusal |
|---|---|---|
| `consumeOptionalRootGrant` (used by `projectDoctorCapability` for `run_discovery_doctor`/`doctor`) | `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | Catches every `DiscoveryAuthorizationError` and returns `null`. The doctor then reports the deficiency `context-missing`. |
| `prepareDiscoveryAgentOperation` (`prepare_discovery_agent`/`prepare-agent`) | same file | Propagates: prepare is refused. |
| `DiscoveryServiceBase.consumeDiscoveryRootGrant` | `extensions/drm-harness/src/repo-automation-service-discovery.ts` | Propagates to `admitControlledToolCall` in `extensions/drm-harness/src/mcp-discovery-authorization-gate.ts`. That function re-raises through `withCode`, so every controlled root tool call is refused before its handler runs. |

`packages/discovery-runtime` (Python) does not read `root-grants/`. `root-grant` appears there only as a schema kind in `catalog.py`. `packages/mcp-server` has no direct reference. The standalone server uses the shared service implementation, as the comment in `repo-automation-service-discovery.ts` states (`ORCHESTRATOR-CONFIRM` if the build wiring matters).

### Reproduction status

Verified by reading the code; no test was run. On current code, one `.json` file under `root-grants/` that `decodeRootGrant` rejects (for example the text `{`) causes:
- Prepare and every controlled root tool to be refused with `AUTHORIZATION_RECORD_INVALID`.
- `run_discovery_doctor` to return its result without throwing. Its capability projection is downgraded to `DISCOVERY_ENFORCEMENT_UNAVAILABLE ... (context-missing)`, even when a valid doctor grant exists. The issue's phrase "refuses ... run_discovery_doctor" therefore shows up as a wrong diagnostic, not an exception.

The existing test `"rejects a malformed grant in the partition instead of skipping it"` in `extensions/drm-harness/test/discovery-root-grant.test.ts` asserts this behavior as intended. The bug therefore reproduces on current code.

Adjacent instance, not in the issue's scope: `consumeToolAuthorization` in `extensions/drm-harness/src/discovery-authorization.ts` has the same decode-all loop over `<invocation>/authorizations/`, which is scoped to one invocation. `consumeSentinelGrant` in `discovery-sentinel.ts` already skips undecodable observations: it catches the error by `error.name === "DiscoveryAuthorizationError"` and continues. That is an existing precedent in the repository for skipping undecodable neighbours.

## 2. Grant Writer

- Record builder: `ConvertTo-DiscoveryRootGrantRecord` in `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` (164 lines). It builds an ordered dictionary with exactly the 16 schema keys, `id` = `grant_ref` = `grant-<Nonce>`, `state = 'issued'`, `issued_at = Now`, and `expires_at = Now + TtlSeconds` (default 300). Timestamps use the format `yyyy-MM-ddTHH:mm:ssZ`.
- Writer: `Write-DiscoveryRootGrant -Location -Record -Store`. It writes to the path `<authority>/root-grants/<grant_ref>.json`, that is, `grant-<20 hex nonce>.json`. It calls `Store.EnsureDirectory` and then `Store.WriteText(path, ConvertTo-Json + "\n")`.
- Caller: `Get-DiscoveryRootDecision` in `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`. A write failure becomes the deny outcome `STORE`. The nonce comes from `Get-DiscoveryAuthorizationNonce` (10 random bytes, lowercase hex).
- Real store: `Get-DiscoveryDefaultStore` in `DiscoveryAuthorization.psm1`, with keys `ReadText`, `ListEntries`, `WriteText`, `ReplaceText`, and `EnsureDirectory`. `WriteText` opens the final path with `[IO.File]::Open(..., FileMode.CreateNew, FileAccess.Write, FileShare.None)` and writes the bytes into it.
- **Writes are not atomic today.** The final `.json` name exists from the moment `CreateNew` returns. A concurrent consumer can read an empty or partial file, and an interrupted hook leaves a truncated `.json` file permanently. This is exactly the malformed file the issue describes.
- Hook entry points that use the default store: `.claude/hooks/enforce-discovery-artifact-gate.ps1`, `.codex/hooks/enforce-discovery-artifact-gate.ps1`, and `.github/hooks/discovery-pre-tool.ps1` call `Get-DiscoveryPreToolDecision`. The three `discovery-capability-probe.ps1` hooks and `DiscoveryCapability.psm1` also use `Get-DiscoveryDefaultStore`. There is no hook-level twin of the writer. The writer exists only in the shared module and its two bundle copies (section 5).
- The same `WriteText` seam also writes tool authorizations and sentinel observations. `DiscoveryStartRecord.psm1` has its own separate default store with an identical non-atomic `CreateNew` `WriteText`, which is outside this issue.

### Grant JSON shape

`$schema` (`urn:drm-copilot:discovery:2.0.0:root-grant`), `schema_version` (`2.0.0`), `artifact_kind` (`root-grant`), `id`, `grant_ref`, `host`, `session_id`, `parent_agent_id`, `tool`, `operation`, `input_sha256` (64 hex), `tool_use_id` (string or null), `handler_sha256`, `issued_at`, `expires_at`, `state` (`issued` \| `consumed` \| `revoked`). There is no consumed marker inside the record; the marker is the sibling `.consumed` latch. The schema is `schemas/discovery/v2/root-grant.schema.json`, with a copy under `packages/discovery-runtime/.../_resources/`.

## 3. Selection by Name Versus Scan

- The file name `grant-<nonce>.json` carries no call identity. The server knows only `tool`, `operation`, and the recomputed `input_sha256`. It does not receive the host `tool_use_id`, the session, or the nonce. Selecting a grant by name is therefore impossible today, and a directory scan is required.
- The identity fields that link a call to its grant are `tool`, `operation`, and `input_sha256` (`sha256(canonical_json({inputs, operation, tool}))`). `computeInputDigest` in TypeScript and `Get-DiscoveryInputDigest` in PowerShell implement the same digest.
- A deterministic name (for example `<input_sha256>.<nonce>.json`) would let the consumer filter by name before decoding. That would change the writer's path contract, and the pushed-down hook copies and the installed extension ship on separate release cadences (`## MCP Surfaces Run the Installed Extension` in the execution-environment brief). A new consumer that selected only by name would not find grants written by an older hook. This approach is rejected below.

## 4. Existing Tests and Gates

TypeScript (Jest, `extensions/drm-harness/test/`):
- `discovery-root-grant.test.ts` (290 lines): admission, refusals, and the `decodeRootGrant` table.
- `discovery-grant-test-support.ts` (266 lines): `issueRootGrant` writes `root-grants/<ref>.json` with `issued_at 11:59:00Z` and `expires_at 12:04:00Z`. `rootGrantPath`, and `ROOT_GRANT_REF = "grant-0123456789abcdef0001"`.
- `discovery-store-test-helpers.ts` (100 lines): the `MemoryStoreIO` in-memory fake. It implements `readText`, `createExclusive` (`AUTHORITY_LOCKED` on an existing key), `publish`, `remove`, `ensureDirectory`, and `listEntries`, and it records `operations`. `remove` already exists, so pruning needs no new seam on the TypeScript side. Nothing touches the real filesystem.
- `repo-automation-service-discovery.doctor.test.ts` (157 lines), `repo-automation-service-discovery-agent.test.ts` (332 lines), `repo-automation-service-discovery.test.ts` (487 lines), `mcp-discovery-authorization-gate.test.ts`, and `mcp-tools.discovery.test.ts`. The last two mock `consumeDiscoveryRootGrant` and are unaffected.
- Coverage: `./src/discovery-root-grant.ts` has `{ "lines": 90, "branches": 75 }` in `extensions/drm-harness/jest.discovery-coverage.json`, which `jest.config.cjs` merges into `coverageThreshold`. `./src/repo-automation-service-discovery-agent.ts` also has 90/75 there. A new TypeScript production file needs its own entry in this JSON file.

PowerShell (Pester, `tests/scripts/claude-lib/discovery-validation/`):
- `DiscoveryRootGrant.Tests.ps1` (94 lines): record shape against the schema, `Write-DiscoveryRootGrant` through the `Get-GateStore` in-memory fake, and the precondition.
- `DiscoveryAuthorization.Tests.ps1` (404 lines): root decisions assert `RecordPath` = `root-grants/grant-<nonce>.json` and `$store.Writes` = `@(RecordPath)`. The test `'provides a filesystem store and a hex nonce by default'` pins `Get-DiscoveryDefaultStore` keys to exactly `EnsureDirectory, ListEntries, ReadText, ReplaceText, WriteText`.
- `DiscoveryGate.TestSupport.ps1` (286 lines): `Get-GateStore`, whose `WriteText` throws on an existing key and appends to `Writes`.
- Hook entry-point suites (`tests/scripts/{claude,codex,copilot}-hooks/discovery-entrypoints.Tests.ps1` and `tests/scripts/dev-tools/Test-DiscoveryHostCapability.Entry.Tests.ps1`) mock `Get-DiscoveryDefaultStore`, so they never run the real seams.
- The real `WriteText` and `ReplaceText` scriptblocks are not exercised by any test today, because exercising them would require writing files.

Tests that assert behavior the fix changes:

| Test | File | Disposition |
|---|---|---|
| `"rejects a malformed grant in the partition instead of skipping it"` | `discovery-root-grant.test.ts` | **Must change.** It asserts `AUTHORIZATION_RECORD_INVALID` for an unrelated `junk.json`. Replace it with skip-and-report tests. |
| `"consumes the current grant beside an expired one issued for the same call"` | same | Still passes. The expired grant is now also pruned; add an assertion for that. |
| `"refuses an expired grant and a grant not yet valid"` | same | Still passes, because the decision uses the in-memory scan. Pruning of the 12:04:00 case is new observable behavior and should be asserted. |
| `"refuses %s as not root-grantable before any lookup"` | same | Unaffected if pruning runs after the grantable check. |
| `decodeRootGrant` table (message `"Root grant record is malformed"`) | same | Unaffected; the strict decoder is kept. |
| Doctor `codes(result)` exact-list assertions | `repo-automation-service-discovery.doctor.test.ts` | Unaffected while no undecodable file is seeded. The new doctor finding appears only when files are skipped. |
| `added(io, before)` / `added.every(endsWith(".consumed"))` | doctor and agent suites | Unaffected. Pruning removes keys and does not add them. |
| `'writes the record exclusively under root-grants ...'` (`$store.Writes` = `@($path)`) | `DiscoveryRootGrant.Tests.ps1` | Unaffected if atomicity lives inside the default `WriteText` (recommended). It would break if `Write-DiscoveryRootGrant` staged through the seam. |
| Root decision `RecordPath` and `Writes` assertions | `DiscoveryAuthorization.Tests.ps1` | Unaffected under the recommended design. The file name stays `grant-<nonce>.json`. |
| `Get-DiscoveryDefaultStore` key-set assertion | `DiscoveryAuthorization.Tests.ps1` | Unaffected if no store key is added (recommended). It must be updated if a new seam key is added. |

No existing test asserts the exact text of `DISCOVERY_HOST_BINDING_REQUIRED`, `AUTHORIZATION_CONSUMED`, `AUTHORIZATION_EXPIRED`, or `AUTHORIZATION_AMBIGUOUS` messages beyond the code prefix. Grep for each message string over `extensions/drm-harness/test/**` and `tests/**` matched only `"Root grant record is malformed"`. Appending a skipped-file suffix to a message therefore breaks no assertion.

## 5. Mirror, Parity, and File-Size Constraints

Byte-identical copies of each PowerShell module in scope (three each):
- `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`, and `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryRootGrant.psm1`.
- `DiscoveryAuthorization.psm1` at the same three locations.

Tests that pin the copies:
- `tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1`: SHA-256 equality between `.claude/lib/...` and the claude-customizations bundle, and between `.claude/lib/...` and `resources/lib/...`, plus a `.codex/lib/discovery-validation/<name>` entry in the Codex `core.json`.
- `tests/scripts/dev_tools/test_discovery_publication_contracts.py`: lists both module names and asserts that the bytes are equal.
- `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and the pack-manifest completeness and dependency-closure tests (execution-environment brief, `## Contract Tests That Pin Mirrored Files`).
- Pack manifests already list both modules: `resources/claude-customizations/pack-manifests/core.json` (`.claude/lib/...`) and `resources/codex-and-agents-customizations/pack-manifests/core.json` (`.codex/lib/...`). Adding no new module file leaves every manifest and expected-path list unchanged. A new module file would require edits to `DiscoveryValidation.Manifest.Tests.ps1` `ExpectedPaths`, `test_discovery_publication_contracts.py`, both `core.json` files, `extensions/drm-harness/test/packaging/discovery-resources.test.ts`, and the three copies.

There is no `.codex/hooks` or `.github/hooks` copy of the writer logic; those hooks import the shared module. The TypeScript consumer has no mirror.

Batch budget: two PowerShell modules times three copies is six distinct production PowerShell files. That exceeds the direct-mode cap of three (`POWERSHELL_LARGE_PATH_REQUIRED`), and bundle copies count against it. The run needs the orchestrated large path with a non-terminal checkpoint in the item worktree. If only `DiscoveryAuthorization.psm1` changes (recommended), the count is three copies, which is at the cap but not over it.

File sizes (logical lines, from the Grep line counts):

| File | Lines | Tier status |
|---|---|---|
| `extensions/drm-harness/src/discovery-root-grant.ts` | 311 | below 500; the fix adds about 80-120 and stays below 500 |
| `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | 364 | below 500 |
| `extensions/drm-harness/src/repo-automation-service-discovery.ts` | 487 | at the 500 guidance boundary; do not edit (no change needed) |
| `extensions/drm-harness/src/discovery-authority.ts` | 394 | not edited |
| `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1` (x3) | 479 | **near 500**; about 30 added lines would cross the 500 guidance tier (no gate fails until 801) |
| `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` (x3) | 164 | below 500 |
| `.claude/lib/discovery-validation/DiscoveryAuthority.psm1` (x3) | 493 | near 500; avoid |
| `extensions/drm-harness/test/discovery-root-grant.test.ts` | 290 | below 500; new tests can go here or in a sibling file |
| `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` | 157 | below 500 |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1` | 404 | below 500; put new atomic-write tests in `DiscoveryRootGrant.Tests.ps1` (94) or a new test file |

Because `DiscoveryAuthorization.psm1` is at 479 lines, the atomic-write helper belongs in `DiscoveryRootGrant.psm1` (164 lines), which `DiscoveryAuthorization.psm1` already imports. `Get-DiscoveryDefaultStore`'s `WriteText` then delegates to it with a one-line change. The helper's name describes its general purpose.

## 6. Concurrency, Rename Semantics, and Reporting

### Pruning race

The consumer's replay protection is the existence check on `<grant>.consumed` followed by an exclusive latch create. Suppose a pruner removes a latched grant that is not yet expired. A concurrent replay of the same call can read the grant text before the removal, find the latch already removed, and create a new latch, which admits a replay. Removing the grant before the latch narrows the window but does not close it.

Rule: prune only records that decode and whose `expires_at <= now`, together with their latch. An expired record is refused by the validity-window check whatever its latch state, so removing it cannot admit anything. A consumed grant is therefore pruned once its TTL (300 s) has passed. That satisfies "consumed or expired grants are pruned" without a replay window.

Other cases:
- A record with `state` `consumed` or `revoked` is never written by the current writer; it is pruned under the same expiry rule.
- A not-yet-valid record (`issued_at > now`) is not pruned.
- An undecodable `.json` file is not pruned. The consumer cannot read its age, and an older non-atomic hook copy may still be writing it. It is skipped and reported.
- Removal order: grant file first, then latch. A crash between the two leaves an orphan latch. An orphan latch matches no `.json` and is harmless; it can be pruned on a later scan when no `<name>` without the suffix exists.
- Pruning is best-effort and never changes the call's outcome. `createNodeAuthorityStoreIO().remove` ignores `ENOENT`, so a concurrent pruner of the same file is benign. Any other error raises `DiscoveryAuthorityError("AUTHORITY_IO")`. That error is caught, recorded as a prune failure in the diagnostics, and not rethrown. This is an explicit, reported handling, not a silent catch.
- On Windows, a file held open by another process without `FILE_SHARE_DELETE` makes `unlink` fail with `EPERM`/`EBUSY`. That case is handled by the same rule. No PowerShell code reads `root-grants/` (the hook only writes), so the only concurrent holder is the writer's staging file, which is never pruned.

### Atomic write in PowerShell

The design is: stage under a name that does not end in `.json`, then move the file to the final name without replacement.
- Stage path: `<final>.staging-<nonce>`, for example `grant-x.json.staging-<20 hex>`. The consumer's `.endsWith(".json")` filter and the `.consumed` suffix already exclude it.
- Write: `[IO.File]::Open(stage, CreateNew, Write, None)`, write the bytes, dispose. Then `[IO.File]::Move(stage, final, $false)`. On failure, remove the stage best-effort and rethrow, so the existing `STORE` deny path is unchanged.
- Windows: `File.Move(src, dst, overwrite: false)` maps to `MoveFileEx` without `MOVEFILE_REPLACE_EXISTING`. It fails when the destination exists and is atomic on one volume. This is the documented .NET behavior; it was not re-fetched here.
- Linux and macOS: verified from `dotnet/runtime` `src/libraries/System.Private.CoreLib/src/System/IO/FileSystem.Unix.cs` (WebFetch). With `overwrite: false`, `MoveFile` uses `rename()` when the destination does not exist. Otherwise it uses link plus unlink, and `EEXIST` throws. The existence check before `rename` is not atomic. Because the final name carries a 20-hex random nonce, a collision is not a practical concern, and the publish step itself (`rename`) is atomic.
- Do not use `Move-Item -Force`, which overwrites. Do not use `[IO.File]::Move(..., $true)` or `ReplaceText` (`WriteAllText`), which replace and truncate in place.
- Node `fs.renameSync` replaces an existing target on both platforms (libuv uses `MOVEFILE_REPLACE_EXISTING` on Windows). It is not needed here, because the TypeScript side writes only the latch through `createExclusive` (`flag: "wx"`), and the consumer tests only whether the latch exists.
- Residual: a hook killed between staging and moving leaves a `*.staging-*` file. The consumer skips it, but nothing prunes it, because neither seam exposes file age. Record this as an accepted residual.

### Reporting skipped neighbours

- `RepoAutomationExecutionResult` (MCP) carries no generic diagnostics list. The doctor result carries `discovery.findings: DiscoveryFinding[]` with a free-form string `code` (`discovery-service-types.ts`). `projectCapabilityDiagnostics` in `discovery-capabilities.ts` already composes gateway findings into it.
- The MCP gate (`admitControlledToolCall`) forwards only `root_grant_ref` and has no diagnostics channel. Refusal messages flow into the MCP summary through `withCode`.
- Recommended channels:
  1. A `skipped` list (`{ name, reason }`) and a `pruned` list on `ConsumedRootGrant`.
  2. A deterministic suffix on every refusal message when files were skipped, for example `"; skipped 1 undecodable root grant file(s): junk.json (not JSON)"`.
  3. In `projectDoctorCapability`, one warning finding per skipped file. Use a new code constant, for example `DISCOVERY_ROOT_GRANT_SKIPPED`, `severity: "warning"`, `pointer: "/summary/deployment"`, and a `next_action` that names the file for removal.
- For channel 3 to work on the refusal path, `consumeOptionalRootGrant` needs the skipped list even when consumption is refused. Exporting a pure scan function (below) lets doctor obtain it without parsing message text.

## 7. Recommended Design

### Candidate approaches

- **A. Two-stage tolerant scan in the consumer, with expiry-based pruning, plus atomic writes in the default PowerShell store (selected).** Each `.json` file is parsed with `JSON.parse`.
  - A file that is not JSON, not an object, or unreadable is skipped and reported.
  - A file whose `tool`, `operation`, and `input_sha256` (read as strings) equal the call is **selected**. It goes through strict `decodeRootGrant`, and a failure refuses the call with `AUTHORIZATION_RECORD_INVALID` naming the file. That is fail-closed for the selected grant only.
  - A non-selected file is strictly decoded only to decide pruning. A decode failure skips and reports it.
  - Advantages: no change to the writer's file name or the record schema, so it works with grants from older pushed-down hooks. It follows the existing sentinel skip precedent. It needs no new TypeScript seam.
  - Limitations: still O(n) reads per call. The directory stays bounded because pruning removes expired files.
- **B. Deterministic file name keyed by `input_sha256`, with name-filtered selection.** Rejected. It changes the writer path contract in three PowerShell copies and the TypeScript test support, breaks the `RecordPath` assertions, and fails across the hook-versus-extension version skew described in section 3.
- **C. Keep decode-all but quarantine (rename) undecodable files.** Rejected. It mutates neighbours whose age is unknown, so it can rename a file an older hook is still writing. It also needs a rename seam that `AuthorityStoreIO.publish` provides only with replace semantics.

### Proposed TypeScript changes (`extensions/drm-harness/src/discovery-root-grant.ts`)

- New exported types:
  - `RootGrantSkip { readonly name: string; readonly reason: string }`
  - `RootGrantPruneFailure { readonly name: string; readonly detail: string }`
  - `RootGrantScan { selected: {path, record}[]; skipped: RootGrantSkip[]; expired: string[] }`, with a separate field or throw for a selected-but-invalid file.
- New exported pure function `scanRootGrants({ location, io, tool, operation, digest, now })`, which runs the scan described in approach A.
- New exported function `pruneExpiredRootGrants(io, directory, expiredNames)`. It removes `<name>` and then `<name>.consumed`, catches `DiscoveryAuthorityError` only, and returns the pruned names and the failures.
- `consumeRootGrant` order: grantable check (unchanged and pre-lookup) → digest → scan → prune expired → if the selected record is invalid, throw `AUTHORIZATION_RECORD_INVALID` naming the file → the existing candidate, live, current, and ambiguous chain on decoded selected records → latch. Refusals append the skipped suffix. `ConsumedRootGrant` gains `skipped` and `pruned`, and a refusal error could carry `skipped` on a typed subclass or property. `DiscoveryAuthorizationError` is defined in `discovery-authorization-record.ts`, and adding a property there widens scope. The alternative is for doctor to call `scanRootGrants` itself.
- `readText` errors (`AUTHORITY_IO`) on a non-selected file: skip and report. Identity cannot be read without the text, so this is a neighbour by construction. If the unreadable file was the call's own grant, the call still fails closed with `DISCOVERY_HOST_BINDING_REQUIRED`.
- Update the module docblock and the `consumeRootGrant` doc, which now says "Every `.json` entry ... is decoded strictly" and "A refusal before the latch leaves every grant untouched". Pruning of expired grants on a refusal is a deliberate contract change, and the doc must state it.

### Proposed doctor change (`repo-automation-service-discovery-agent.ts`)

`consumeOptionalRootGrant` returns `{ grant | null, skipped }`. `projectDoctorCapability` adds one `DISCOVERY_ROOT_GRANT_SKIPPED` warning per skipped file to `discovery.findings` after the capability projection. With a valid doctor grant beside a malformed neighbour, the doctor reports the verified capability plus the skip warning. This is the issue's integration scenario, provable in the doctor unit suite with `MemoryStoreIO`.

### Proposed PowerShell changes

- `DiscoveryRootGrant.psm1` (three copies): add an exported `Write-DiscoveryStoreFileAtomic` (name subject to the PSScriptAnalyzer approved-verb check; `Write` is approved). Parameters: `-Path`, `-Text`, `-StagingPath`, and scriptblock seams `-CreateNew {param($Path, [byte[]]$Bytes)}`, `-MoveNoReplace {param($Source, $Destination)}`, and `-Remove {param($Path)}`, with real `[IO.File]` defaults. It stages, moves, and on failure removes the stage and rethrows. Add `SupportsShouldProcess`, because the function changes state.
- `DiscoveryAuthorization.psm1` (three copies): change the body of `Get-DiscoveryDefaultStore`'s `WriteText` to call `Write-DiscoveryStoreFileAtomic` with `StagingPath = "$Path.staging-$(Get-DiscoveryAuthorizationNonce)"`. The key set is unchanged, so the key-set test stays green. Update the docblock ("WriteText creates the file exclusively" becomes "stages then publishes without replacement"). The net size change is about +2 lines, which keeps the file below 500.
- Side effect: tool authorizations and observations written through the same store also become atomic. This is a benefit and within the same module, but the spec should state it.
- Out of scope: `DiscoveryStartRecord.psm1`'s separate store (noted as a follow-up candidate).

### Candidate file inventory

Production:
- `extensions/drm-harness/src/discovery-root-grant.ts`
- `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`
- `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`, plus `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` and `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`, plus the same two bundle copies

That is six PowerShell files and requires the large path. Optionally, the doctor finding code constant can go in `discovery-capability-record.ts`, or locally in the agent file.

Tests:
- `extensions/drm-harness/test/discovery-root-grant.test.ts`: replace the decode-all test, and add tests for the skipped neighbour, the selected-malformed refusal, the selected-identity-valid-envelope-invalid refusal, expiry pruning with its latch, no pruning of a current latched grant (replay still `AUTHORIZATION_CONSUMED`), no pruning of a not-yet-valid grant, a prune failure reported but not thrown, the refusal message suffix, and staging-name files ignored. A sibling `discovery-root-grant.scan.test.ts` is an option if the file approaches 500 lines.
- `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`: the doctor is verified with a malformed unrelated grant present and emits the skip warning.
- `extensions/drm-harness/test/discovery-store-test-helpers.ts`: possibly a `failRemove` toggle, following the existing `failPublish` pattern.
- `tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1`: atomic helper tests with in-memory scriptblock fakes (order: stage create, then move; move failure removes the stage and rethrows; an existing destination throws; the stage name does not end in `.json`).
- `DiscoveryAuthorization.Tests.ps1`: optionally assert that the default `WriteText` delegates (Mock `Write-DiscoveryStoreFileAtomic -ModuleName DiscoveryAuthorization`).

Mirrors: the four bundle copies above. Coverage config: no new production file, so `jest.discovery-coverage.json` is unchanged. If a TypeScript split creates a new file, add a 90/75 entry.

Docs: issue fields only. `.dev/engineering/legacy-discovery-and-parity/architecture.md` and `enforcement.md` mention root grants and may need one sentence each (`ORCHESTRATOR-CONFIRM` whether they describe decode-all behavior; this was not read in full).

### Risks

- The pruning contract change ("refusal leaves every grant untouched" no longer holds for expired files) could surprise reviewers. State it in the spec and docblock.
- Replay safety depends on the expiry-only rule. A future change that prunes latched, unexpired grants reopens the replay window. Pin this with a test.
- An older pushed-down hook stays non-atomic until a push-down refresh. The skip path mitigates this, but a truncated file for the call itself still refuses that one call with `DISCOVERY_HOST_BINDING_REQUIRED`. That is accepted fail-closed behavior.
- The large-path routing requirement (six PowerShell files) must be in the checkpoint before the first edit.
- Isolated subagents run `main`'s hook copies. The writer change is proven by Pester only, not by a live hook run.

## Behavior Semantics (Proposed Acceptance Conditions)

1. A root call whose own grant is valid is admitted, and its latch is written, when an undecodable `.json` neighbour exists. The result lists the neighbour in `skipped`.
2. A selected file (its identity fields equal the call) that fails strict decode refuses the call with `AUTHORIZATION_RECORD_INVALID`, and no latch is written.
3. Refusal codes for zero, consumed, expired, and ambiguous candidates are unchanged. A refusal message carries the skipped suffix when files were skipped.
4. After any scan that passed the grantable check, each decodable grant with `expires_at <= now` is removed together with its latch. Current and not-yet-valid grants are kept. A replay of a consumed, unexpired grant is still `AUTHORIZATION_CONSUMED`.
5. A prune failure does not change the call's outcome and is reported.
6. With a malformed unrelated grant present, the doctor reports the verified capability and one skip warning.
7. The PowerShell default `WriteText` never exposes a partially written final file. It stages under a non-`.json` name, publishes without replacement, and fails without leaving the stage when the publish step fails.

## Testing Implications

- Jest: all in-memory through `MemoryStoreIO`, with no temporary files. The per-file gates are 90% lines and 75% branches for `discovery-root-grant.ts` and `repo-automation-service-discovery-agent.ts`. Run the task check through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension` with the test paths (suite name per `config/test-cadence.json`, `ORCHESTRATOR-CONFIRM`).
- Pester: scriptblock fakes only. The real `[IO.File]` defaults would be uncovered lines. Keep them to one-line default scriptblocks so `DiscoveryRootGrant.psm1` stays at or above 85% line coverage. Run through the launcher `pester` suite with `-TestPath`.
- Fail-before: the new skipped-neighbour admission test fails on current code with `AUTHORIZATION_RECORD_INVALID`, and the doctor test fails with `context-missing`. Both are valid `[expect-fail]` regression tests.
- Contract and parity: after the edits, run `DiscoveryValidation.Manifest.Tests.ps1`, `test_discovery_publication_contracts.py`, and the push-down resource contract tests.

## Numeric Derivation Evidence

Claim N1: each in-scope PowerShell module exists in exactly 3 byte-identical copies.
- Complete Family: every file named `DiscoveryRootGrant.psm1` or `DiscoveryAuthorization.psm1` in the worktree.
- Exhaustive Search Scope: the whole worktree root, recursively.
- Inclusion Rules: an exact file-name match.
- Exclusion Rules: none; `node_modules` holds no `.psm1` of these names.
- Primary Search Strategy or Query Expression: Glob `**/DiscoveryRootGrant.psm1` and Glob `**/DiscoveryAuthorization.psm1`.
- Primary Member Set: `.claude/lib/discovery-validation/`, `extensions/drm-harness/resources/lib/discovery-validation/`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/` (for each name).
- Primary Count: 3 per module.
- Cross-check Search Strategy or Query Expression: the parity tests' declared paths. In `DiscoveryValidation.Manifest.Tests.ps1`, `ExpectedPaths` (`.claude/lib/...`) is compared with `resources/claude-customizations/<relative>` and with `resources/lib/discovery-validation/<name>`. The pack manifests list `.claude/lib/...` (claude core.json) and `.codex/lib/...` (codex core.json, published from `resources/lib`).
- Cross-check Member Set: the source `.claude/lib/...`, the claude bundle copy, and the `resources/lib` copy.
- Cross-check Count: 3 per module.
- Member-set Comparison: the normalized sets are identical (source, claude bundle, resources/lib).

Claim N2: the existing test that asserts decode-all refusal is exactly 1.
- Complete Family: tests under `extensions/drm-harness/test/**` and `tests/**` that seed an undecodable root grant or assert `AUTHORIZATION_RECORD_INVALID` from `consumeRootGrant`.
- Exhaustive Search Scope: `extensions/drm-harness/test/**`, `tests/**`.
- Inclusion Rules: the test calls `consumeRootGrant` (directly or through a service) with an undecodable `root-grants/*.json` present.
- Exclusion Rules: direct `decodeRootGrant` table tests (decoder unchanged).
- Primary Search Strategy or Query Expression: Grep `root-grant|rootGrant|RootGrant|junk|malformed` over the discovery service and MCP test files, plus Grep `rootGrantsDirectory` over the test tree.
- Primary Member Set: `discovery-root-grant.test.ts` › `"rejects a malformed grant in the partition instead of skipping it"`.
- Primary Count: 1.
- Cross-check Search Strategy or Query Expression: Grep for each refusal message string (`No root grant was issued|already consumed or revoked|outside its validity window|issued root grants match|Root grant record is malformed|consumed concurrently`) over `extensions/drm-harness/test/**` and `tests/**`, then read the matching test. A match in the decoder table is excluded; the decode-all test asserts the code `AUTHORIZATION_RECORD_INVALID`, found by the primary search.
- Cross-check Member Set: the only `consumeRootGrant` test that writes a non-grant `.json` (`junk.json`) is the same test. Confirmed by reading every `io.files.set(` under `root-grants` in `discovery-root-grant.test.ts`.
- Cross-check Count: 1.
- Member-set Comparison: identical.

## Automation Feasibility

No third-party UI, hosted service, or manual console step is involved. Every behavior is exercised through in-memory fakes in Jest and Pester, and CI runs both suites. Manual verification is optional (a live hook writing a grant on Windows and Linux). It is not required for acceptance, because the atomic helper is proven through seams.

## Pre-Mortem

- Review checklists: a reviewer flags the changed docblock contract ("a refusal leaves every grant untouched") or a `catch` around `io.remove` as silent error handling. Mitigation: the plan updates both docblocks, and the prune catch is narrowed to `DiscoveryAuthorityError` with every failure returned in `pruned`/diagnostics and covered by a test.
- Coverage: `discovery-root-grant.ts` (90/75) and `repo-automation-service-discovery-agent.ts` (90/75) gain branches (skip reasons, prune failure, selected-invalid, refusal suffix), and `DiscoveryRootGrant.psm1` gains real-I/O default scriptblocks. Mitigation: one test per new branch with `MemoryStoreIO` toggles. The PowerShell defaults stay one-line scriptblocks. Per-file figures are compared with the `Phase 0 baseline`.
- Mirror parity: an edit to a `.claude/lib` module without its two bundle copies fails `DiscoveryValidation.Manifest.Tests.ps1` and `test_discovery_publication_contracts.py`. Six PowerShell files also exceed the direct-mode batch budget. Mitigation: each PowerShell edit task names all three copies, the run uses the large route with a non-terminal checkpoint, the plan adds no new module file (no manifest edits), and no fact in the execution-environment brief changes (no brief-update task needed).
- File size: `DiscoveryAuthorization.psm1` is at 479 lines. Placing the helper there crosses the 500 guidance tier. Mitigation: the helper goes in `DiscoveryRootGrant.psm1` (164 lines), and `DiscoveryAuthorization.psm1` changes by about +2 lines. `repo-automation-service-discovery.ts` (487) is not edited. New TypeScript tests go into a sibling file if `discovery-root-grant.test.ts` would pass 500.
- Test isolation: a test of the atomic writer that touches the real filesystem breaks the no-temp-file rule, and a Pester `Mock` on a module function can leak across shard files. Mitigation: seams are injected as scriptblock parameters. Mocks use `-ModuleName` inside `It`/`BeforeEach` scope. No environment or global state is set.
- CI-only behavior: the Linux hook-suite job and the case-sensitive filesystem could expose path joins with backslashes or a staging-name filter that depends on case. Mitigation: paths are built with `/` as the existing modules do, the suffix is `.json` and `.staging-` in lowercase, and tests use the existing forward-slash fixture locations. Windows rename semantics are proven only through seams; Windows CI runs the same fakes.
- Evidence: fail-before evidence for the skip and doctor tests, and the baseline coverage, must be under `<FEATURE>/evidence/regression-testing/` and `evidence/baseline/` with clock-read stamps. Mitigation: the plan names `fail-before.<timestamp>.md`, the Phase 0 baseline, and the final-QA artifacts under the canonical folders, and it records PoshQC counts from `artifacts/pester/pester-junit.xml`, not from the MCP result.
