# Research: UX run state and approval manifest (#1326)

- Issue: #1326 (child of epic #1325, `ux-gated-workflow`, wave 0)
- Branch: `feature/ux-run-state-and-approval-manifest-1326`
- Mode: preparation, research only
- Timestamp note: the researcher had no clock access; the orchestrator renamed the file to the clock-read UTC time at which it received the research (2026-12-31T01-27).
- Citation convention: files and symbols only. No line numbers and no commit SHAs.

## Summary

All Planned Contract Names in `.dev/epics/ux-gated-workflow/epic.md` can be kept. The recommended design is:

1. A Python validator, `scripts/dev_tools/validate_ux_state.py`, that validates `artifacts/orchestration/ux-state.json` and reuses the existing `blocked_reason` vocabulary module.
2. A byte-for-byte TypeScript port under `extensions/drm-harness/src/lib/validate/`, wired into the dispatcher and the MCP type surfaces.
3. A shared parity corpus under `tests/fixtures/ux_state/`.
4. A PowerShell library, `.claude/lib/ux-workflow/UxWorkflow.psm1`, that owns approval-record validation, manifest recomputation and staleness, dependency-tag invalidation, resumption, readiness, and profile reading.
5. Two profile data files kept next to the library.

Five items need an orchestrator or spec decision:

- **Gate classification.** The preimplementation gate treats a consuming-repository `.json` write under `.dev/ux/` as an implementation write.
- **Mechanical mirror.** `.claude/lib/ux-workflow/` must be byte-mirrored into the bundle and listed in a pack manifest, or two existing contract tests fail. This conflicts with the spec text that puts "distribution" out of scope.
- **Exact-message test.** One existing jest test pins the full `artifact_type` error message.
- **jest config size.** `extensions/drm-harness/jest.config.cjs` is at 699 lines. New coverage entries need a sibling JSON threshold map.
- **Tier classification.** `quality-tiers.yml` must get an entry for the new `.claude/lib/ux-workflow` project folder.

## Current State Analysis

### Q1. Adding an orchestration artifact type end to end

The artifact type is enforced by validator logic plus prose. No JSON Schema is imported (see `scripts/harness-generation/sources/rules/orchestrator-state.md` and the "Foreign Schema Warning" in `scripts/harness-generation/sources/rules/parallel-orchestration.md`).

Production touch points, all verified by reading:

| Surface | File and symbol | Change |
|---|---|---|
| Python CLI | `scripts/dev_tools/validate_orchestration_artifacts.py`, `build_parser`, `_validate_errors_only`, `main` | Import `validate_ux_state_text`. Add `"ux-state"` to the simple-subparser tuple (`policy-audit`, `code-review`, `feature-audit`, `epic-kickoff`, `parallel-kickoff`), or add a dedicated subparser if a flag such as `--require-gate-ready` is wanted. Add one routing branch. The success message `"{artifact_type} validation passed: {path}"` and the fallback `Unsupported artifact type:` stay as they are. |
| TS dispatcher | `extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts`, `dispatchValidatorErrors` | Add an import and `case "ux-state"`. |
| MCP input resolver | `extensions/drm-harness/src/mcp-tool-inputs.ts`, `VALID_ARTIFACT_TYPES` | Add `"ux-state"`. The error text `Field 'artifact_type' must be one of: ${list}. Got '${type}'.` is built from the set. |
| MCP definitions | `extensions/drm-harness/src/mcp-tool-definitions.ts` and `extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts`, the `artifact_type` enum of `validate_orchestration_artifacts` | Add `"ux-state"` to both enums, identically. |
| MCP service call | `extensions/drm-harness/src/lib/validate/validate-orchestration-service-call.ts`, `extensions/drm-harness/src/mcp-handlers/template-validation-handlers.ts` | No change; both are type-agnostic. |
| MCP server package | `packages/mcp-server/package.json` (esbuild bundle of the extension) | No change. A grep found no separate `artifact_type` list in `packages/`. |
| Harness source | `scripts/harness-generation/sources/mcp-servers.json` names the tool `validate_orchestration_artifacts` only | No change, so no generator run is needed. |

Tests that pin the type list:

- `extensions/drm-harness/test/mcp-tool-inputs-parallel-validation.test.ts` asserts the full error message: `"Field 'artifact_type' must be one of: plan, policy-audit, code-review, feature-audit, orchestrator-state, epic-orchestrator-state, epic-planner-state, epic-kickoff, parallel-orchestrator-state, parallel-planner-state, parallel-kickoff. Got 'not-an-artifact'."` This test must be updated to append `, ux-state` (set insertion order).
- These tests are not affected:
  - `extensions/drm-harness/test/mcp-tool-inputs.test.ts` matches a prefix only.
  - `extensions/drm-harness/test/mcp-parallel-validation-definitions.test.ts` uses `arrayContaining`/`toContain` and asserts the two definition enums are equal. It stays green if both enums are updated together.
  - `extensions/drm-harness/test/mcp-epic-validation-definitions.test.ts` uses `toEqual(expect.arrayContaining(...))`.
  - `extensions/drm-harness/test/mcp-repo-automation-tool-definitions.test.ts` uses `toContain`.
  - `extensions/drm-harness/test/mcp-discovery-tool-definitions.test.ts` covers the separate discovery enum.
- Python: no test pins the subparser list. `tests/scripts/dev_tools/test_validate_orchestration_artifacts_parallel_dispatch.py` uses `parallel-status-doc` as its unknown-type probe.

Pre-existing inconsistency, recorded only and out of scope: both definition enums advertise `portable-orchestration-handoff`, but `VALID_ARTIFACT_TYPES` does not list it.

Parity corpus pattern: `tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py` (with a `MINIMUM_CASE_COUNT` floor) and `extensions/drm-harness/test/lib/validate/parallel-state-scheduling-parity.test.ts` read the same files, `tests/fixtures/parallel_state_scheduling/*.json`, in the shape `{name, artifact_type, checkpoint, expected_errors}`. The Python side serializes with `json.dumps(case["checkpoint"])`, and the TS side calls `validateArtifact`. Error strings must match byte for byte. Do not interpolate values with `!r`/`repr` in messages that the parity corpus covers, because Python single-quote repr and the TS rendering differ for some values. Use the plain `{value}` or a JSON rendering in both languages.

Dispatch test pattern: monkeypatch `_read_text` with `build_read_text_stub` from `tests/scripts/dev_tools/validate_orchestration_artifacts_test_support.py`. Tests use no temp files.

Invalid-JSON message convention: the parallel validators use `f"{CONTEXT} is not valid JSON: {exc}."` and `f"{CONTEXT} root must be a JSON object."` (`validate_parallel_planner_state_text`), and the TS port mirrors them (`parallel-planner-state-core.ts`). The exception detail text differs between `json.JSONDecodeError` and `JSON.parse`, so the parity corpus should not include an invalid-JSON case, or the detail should be omitted from the message.

### Q2. Preimplementation gate `$script:CheckpointPaths`

Copies, each holding the same literal array of seven paths:

- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`

The seven paths are `orchestrator-state`, `parallel-planner-state`, `parallel-orchestrator-state`, `epic-planner-state`, `epic-orchestrator-state`, `powershell-orchestrator-state`, and `csharp-orchestrator-state`, all under `artifacts/orchestration/`.

Consumers:

- `Test-ImplementationPath`. A target whose normalized path ends with a listed literal (`(^|/)<literal>$`, case-insensitive) is bookkeeping. Any other target with extension `.py|.ps1|.psm1|.ts|.tsx|.js|.jsx|.cs|.json|.yml|.yaml` is implementation, except for the known development-docs roots. The function's comment refers to "seven names"; update that wording.
- Sibling legs (`enforce-orchestration-preimplementation-gate-bookkeeping.ps1`, `-records.ps1`, `-release.ps1`, `-release-receipt.ps1`) read `@($script:CheckpointPaths)[0]` as the orchestrator-state suffix to derive the worktree root. `ux-state.json` must therefore be appended at the end of the array, never inserted first.

Behavior after the addition:

- A Write or Edit of `artifacts/orchestration/ux-state.json` no longer requires a ready orchestrator-state.
- The presence of `ux-state.json` does not admit implementation writes. Readiness is still read from orchestrator-state.
- The suffix match also exempts a path that only ends with the literal. This is the same accepted widening as the existing entries.

A separate list exists: `$script:DocsEstateCheckpointPaths` in `.claude/hooks/enforce-orchestration-preimplementation-gate-docs.ps1`, with copies under `.codex/hooks/` and in both bundles. Its presence check makes the docs leg decline. The epic decision D13 names only `$script:CheckpointPaths`. Recommendation: leave `$script:DocsEstateCheckpointPaths` unchanged, because a UX run is not an orchestration run that should suppress the docs-estate leg. The spec should state this explicitly so reviewers do not report an inconsistency.

Tests:

- These hold local copies of the list. They do not break, but each should gain the ux-state literal:
  - `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1`, Context "issue #535 checkpoint write exemptions", `$script:ExemptCheckpointLiterals`
  - `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1`, `$CheckpointLiterals`
  - `tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1` overrides the array to its first element only, so it is not affected.
- Behavioral parity between the Claude and Codex copies: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`, with shared cases in `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`. Add a path case for ux-state.
- Bundle byte identity: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py`. All four copies must be edited identically.

The gate files are not in `config/file-size-baseline.json`. Adding one line keeps them far below the hard limit.

### Q3. pr-body receipt SHA-256 pattern

`Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`:

- Reads raw bytes through the injectable seam `Get-PrBodyFileBytes` (in `.claude/hooks/enforce-pr-author-skill.ps1`, `[System.IO.File]::ReadAllBytes`, returns `$null` when the file is absent).
- Hashes the bytes with `[System.Security.Cryptography.SHA256]::Create()` / `ComputeHash` inside `try/finally Dispose`.
- Renders the hash as `([System.BitConverter]::ToString($hashBytes) -replace '-', '').ToLowerInvariant()` and compares it to the stored value case-insensitively.
- Runs ordered, short-circuit checks with reason codes: `PATH_NONCANONICAL`, `RECEIPT_MISSING` (includes invalid JSON), `NUMBER_MISMATCH`, `HASH_MISMATCH` (includes an unreadable body), and `STALE` (`created_at` parsed with InvariantCulture and AssumeUniversal|AdjustToUniversal, which must be strictly newer than the context timestamp).
- Is documented as a policy-level check, not cryptographic.

`.gitattributes` `* text=auto eol=lf` keeps checkout bytes stable across platforms.

A compact equivalent exists in `.codex/hooks/authorize-root-epic-invocation.ps1`, `Get-LowerSha256` (`[Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($bytes)).ToLowerInvariant()`). The receipt record built by `Get-RootEpicInvocationReceipt` in the same file (`session_id`, `created_at`, `expires_at`, `prompt_sha256`, a repository key, consumption fields, written to a non-workspace store) is the closest repository precedent for the D11 receipt fields. The receipt store itself belongs to the downstream child `ux-approval-capture-and-write-boundaries`.

Recommendation: `UxWorkflow.psm1` hashes evidence files from raw bytes through an injectable byte-reader seam, uses lowercase hex, compares case-insensitively, and returns ordered reason codes.

### Q4. `.claude/lib/<name>/` conventions and what keeps the tests green

Module conventions:

- Bare `.psm1` modules, with no manifest except `.claude/lib/discovery-validation/DiscoveryAuthority.psd1`.
- An optional `Invoke-*.ps1` CLI wrapper.
- Sibling submodules imported via `Import-Module (Join-Path $PSScriptRoot ...)`, as in `.claude/lib/blast-radius/BlastRadius.psm1`. This is the split pattern for staying under the 500-line guidance tier.
- Data next to the module, loaded from `$PSScriptRoot`. Precedent: `.claude/lib/docs/schemas/v1/*.schema.json`, loaded by `DocsSchema.psm1`.
- Tests at `tests/scripts/claude-lib/<folder>/<Module>.Tests.ps1`.

Automatic pickup:

- `config/poshqc-coverage.json` roots include `.claude/lib`.
- `config/poshqc-scan.json` scans `tests/scripts`.

Mechanical requirements that existing tests enforce:

1. `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py::test_bundled_claude_payload_contains_all_repo_runtime_contracts` requires every distributable repository `.claude` file (excluding agent-memory, state, and worktrees) to exist byte-identically under `extensions/drm-harness/resources/claude-customizations/.claude/`.
2. `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts` walks `.claude/lib/**` and requires each bundled file to be listed in a pack manifest. The Python twin `test_push_down_claude_pack_manifest_completeness.py` enumerates agents, hooks, and skills only. Precedent: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` lists `.claude/lib/child-recovery/*`, `agent-memory/*`, `regeneration/*`, `review-verdict/*`, and the `.claude/lib/docs/schemas/v1/*` data files.
3. `scripts/dev_tools/quality_tiers_contract.py` discovers every `.claude/lib/<name>` folder that holds a file as a project (rule R4). `scripts/dev_tools/check_quality_tiers.py` fails with QT008 when a discovered project has no entry in `quality-tiers.yml`. Add `- path: ".claude/lib/ux-workflow"` with `tier: T3`, matching the sibling libraries.

Minimum to stay green: the repository files, byte copies in the Claude bundle, `core.json` entries for each file, and a `quality-tiers.yml` entry. This is a mechanical mirror, not distribution as the epic means it (skills, agents, pack wiring for consumers, parity matrix). The spec should state that the mirror is in scope for this child.

### Q5. `blocked_reason` vocabulary reuse

- Python: `scripts/dev_tools/_orchestrator_state_blocked_reason.py` provides `MECHANICAL_BLOCKED_REASONS`, `NON_MECHANICAL_BLOCKED_REASONS`, `VALID_BLOCKED_REASONS` (adds `none`), and `classify_blocked_reason`. `classify_blocked_reason` returns `not_blocked`, `mechanical`, or `non_mechanical`, and raises `ValueError("invalid blocked_reason: ...")`.
- TS: `extensions/drm-harness/src/lib/validate/orchestrator-state-blocked-reason.ts` provides `MECHANICAL_BLOCKED_REASONS`, `NON_MECHANICAL_BLOCKED_REASONS`, `VALID_BLOCKED_REASONS`, `classifyBlockedReason`, and `BlockedReasonClass`.
- PowerShell: `.claude/lib/orchestrator-state/OrchestratorState.psm1` holds the same two arrays.

Mapping for ux-state:

- Waiting for a human: `human_decision_required` (non-mechanical).
- Penpot or a tool unavailable: `external_dependency`.
- Technical failure: a mechanical member such as `validator_failed`.

Import the existing modules. Do not copy the lists. This keeps the vocabulary single-sourced per language.

### Q6. Application profiles

No application-profile concept exists in the repository today. The closest precedents are:

- Consumer-owned configuration at a fixed destination path: `docs/documentation-estate/docs-profile.json`, validated by the docs lib against `.claude/lib/docs/schemas/v1/docs-profile.schema.json`.
- Optional consumer configuration: `config/preimplementation-gate.json`.

Recommendation:

- Ship the two profiles as data next to the library: `.claude/lib/ux-workflow/profiles/web-react.json` and `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json`. Validate their shape in `UxWorkflow.psm1`; no JSON Schema is imported.
- The consumer selects a profile through a committed file at `.dev/ux/application-profile.json`, holding `profile_id` and concrete `production_paths` and `preview_paths` that override the profile's defaults.
- No profile is ever applied implicitly. A missing selection is a readiness refusal with a next action, never a fallback to Electron (D8).

### Q7. Coverage configuration

- jest: `extensions/drm-harness/jest.config.cjs` uses per-file `coverageThreshold` entries (lines 85, branches 75) with no `global` key. The file is 699 lines. Sibling JSON maps (`jest.discovery-coverage.json`, `jest.docs-coverage.json`, `jest.push-down-coverage.json`, and others) are spread in with one line each. Add `jest.ux-workflow-coverage.json` covering the new TS file(s) and add one spread line to the config.
- Python: `pyproject.toml` `[tool.coverage.run] source` includes `scripts/dev_tools`, so the new validator is measured automatically.
- PowerShell: picked up automatically through `config/poshqc-coverage.json`.
- Thresholds: line 85 / branch 75 for Python and TS; line 85 for PowerShell (NFR in `epic.md`).

### Q8. Generated-file constraints

- `config/harness-parity-matrix.json` has entries only for agents, skills, rules, hook registrations, MCP, settings, prompts, and related kinds. It has no library or hook-file entries.
- No generated file and no parity entry changes in this child. The gate edit is a hook body change, not a registration.
- If a prose contract rule is wanted, it would be a new source under `scripts/harness-generation/sources/rules/` plus a generator run. Recommendation: document the contract in this feature's `spec.md` and in module/validator docstrings, and leave a rule to the skills child.

## Candidate Approaches

**Recommended: split responsibility by artifact.**

- Python and TS validate `ux-state.json`, which is the dispatcher-routed artifact.
- PowerShell `UxWorkflow.psm1` validates approval records and manifests and performs recomputation, staleness, invalidation, resumption, and readiness against the filesystem through seams.

Reasons:

- It matches the existing split: dispatcher validators are pure-text, and `.claude/lib` modules own hook-facing behavior.
- The downstream consumers are PowerShell hooks (approval capture, write boundary).
- Only the ux-state schema needs cross-language parity.

**Rejected alternatives:**

- Validate approval records and manifests in all three languages. This triples the parity surface with no consumer in Python or TS during this epic.
- Store gate status only in approval records with no ux-state. This contradicts D13 and UX-09, which require a resumable run-state artifact.
- Import a JSON Schema for validation. This is prohibited by the "Foreign Schema Warning" convention.

## Behavior Semantics

- Gate order is G1, G2, G3, G4. A gate may be `approved` only when every upstream gate is `approved`.
- Write scope: before G3 approval, preview and production writes are denied. After G3, preview is permitted. After G4, production is permitted. The enforcement hook is downstream; this child records `next_permitted_scope`.
- Approval requires:
  - a receipt reference whose `gate`, `option`, repository and workflow scope match the record;
  - an `expires_at` later than the injected clock;
  - a `manifest_sha256` equal to the recomputed manifest hash.
- A record whose `source` is `recommendation`, `directive`, `validator`, or `hash_only` is rejected (UX-07).
- UX-04: revised or combined candidates get a new option id. An approval binds to one option id and one manifest hash, so it never transfers.
- UX-08 / D15: when the set of changed input tags is T, reopen every gate whose `depends_on` intersects T, and every gate that transitively depends on it through `gate:Gx` tags. Gates not reached stay usable. A change to an untagged input is recorded as a correction with a materiality statement and reopens nothing. A change to any file in an approval's manifest makes that approval stale, whatever its tags.
- UX-09 resumption: reread `ux-state.json` and every referenced approval record, then recompute each manifest. Report the stage, decisions, remaining questions, target references, and blockers, plus the missing or changed paths. Waiting for a human and technical failure are distinguished through `blocked_reason` classification.
- UX-10 readiness: refuse when any manifest entry is missing or changed, when a blocking finding for the gate is open, or when an upstream gate is not approved. Always return a non-empty `next_action`.
- UX-15: reuse of a shared visual foundation is an explicit `reuses[]` entry that points at another workflow's approval record and its `manifest_sha256`. New decisions still need their own approval.

## Requirements Mapping

### `ux-state.json` (validated by Python and TS)

| Key | Rule |
|---|---|
| `schema_version` | Integer, must be `1`. |
| `artifact_type` | Must be `"ux-state"`. |
| `workflow_slug` | Kebab-case. |
| `repository` | Non-empty string. |
| `profile_id` | String or null. |
| `record_root` | Must equal `.dev/ux/<workflow_slug>/`. |
| `stage` | One of `audit_discovery`, `structure`, `visual`, `interaction`, `handoff`, `complete`. |
| `gates` | Object with exactly `G1`, `G2`, `G3`, `G4`. Each holds `status` (`not_started`, `in_review`, `approved`, `stale`, `reopened`), `approval_record_path` (string or null; required when approved), `manifest_sha256` (64 lowercase hex or null; required when approved), and `depends_on` (list of strings). |
| `pending_decision` | `{gate, question, options[]}` or null. |
| `blocked_reason` | Shared vocabulary. |
| `blocker_detail` | String or null. |
| `remaining_questions` | List of strings. |
| `target_refs` | List of strings. |
| `blocking_findings` | List of `{id, gate, disposition: open|resolved|accepted}`. |
| `next_action` | Non-empty string. |
| `last_updated` | ISO-8601 UTC. |

Invariants:

- Gate order is monotonic.
- `human_decision_required` requires a non-null `pending_decision`.
- A mechanical `blocked_reason` requires `blocker_detail`.
- `blocked_reason` `none` with a pending decision is an error.
- `stage` `complete` requires every gate to be approved.

### Approval record: `.dev/ux/<slug>/approvals/<gate>-<sequence>.json` (validated by PowerShell)

Fields:

- `schema_version`
- `gate`
- `scope {repository, workflow_slug}`
- `option`
- `candidate_lineage[]` (optional)
- `manifest_sha256`
- `receipt {receipt_sha256, session, recorded_at, expires_at}` (a reference only; the receipt itself is never committed)
- `accepted_uncertainties[]`
- `next_permitted_scope` (`none`, `preview`, or `production`)
- `depends_on[]` (`gate:Gx` or `input:<tag>`)
- `reuses[]` (`{workflow_slug, gate, approval_record_path, manifest_sha256}`)
- `source` (must be `owner_receipt`)

### Approval manifest: `.dev/ux/<slug>/approvals/<gate>-<sequence>.manifest.json`

Fields:

- `schema_version`
- `gate`
- `workflow_slug`
- `entries[]` of `{path, sha256}`, sorted by ordinal path
- `penpot[]` (optional) of `{file_id, page_id, board_id, export_path, export_sha256}`

`manifest_sha256` is the SHA-256 of the manifest file's raw bytes, hashed the same way as the pr-body pattern. The writer emits canonical bytes (UTF-8, no BOM, LF, sorted keys) so that recomputation is stable.

### Durable layout: `.dev/ux/<slug>/`

`brief.md`, `alternatives/`, `evidence/`, `approvals/`, `corrections.md`, `handoff.md`.

### Proposed `UxWorkflow.psm1` surface

Split into submodules if the file would exceed 500 lines.

- `Get-UxApprovalManifestHash`
- `New-UxApprovalManifest`
- `Test-UxApprovalManifestCurrent`
- `Test-UxApprovalRecord`
- `Get-UxInvalidatedGates`
- `Get-UxResumptionReport`
- `Test-UxGateReadiness`
- `Get-UxApplicationProfile`

All file and clock access goes through injectable scriptblock seams.

### Files to change

New:

- `scripts/dev_tools/validate_ux_state.py`
- `extensions/drm-harness/src/lib/validate/ux-state-core.ts`
- `extensions/drm-harness/jest.ux-workflow-coverage.json`
- `.claude/lib/ux-workflow/UxWorkflow.psm1` (plus submodules)
- `.claude/lib/ux-workflow/profiles/web-react.json`
- `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json`
- Bundle copies of the `.claude/lib/ux-workflow/` files under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/`
- `tests/fixtures/ux_state/*.json`

Edited:

- `scripts/dev_tools/validate_orchestration_artifacts.py`
- `orchestration-artifacts.ts`
- `mcp-tool-inputs.ts`
- `mcp-tool-definitions.ts`
- `mcp-repo-automation-tool-definitions.ts`
- `jest.config.cjs` (one line)
- The four gate copies
- `pack-manifests/core.json`
- `quality-tiers.yml`

Line counts of the edited TS files: `mcp-tool-definitions.ts` 487, `mcp-repo-automation-tool-definitions.ts` 450, `mcp-tool-inputs.ts` 479. All stay under 500 after a one-line addition.

## Testing Implications

- Python:
  - `tests/scripts/dev_tools/test_validate_ux_state.py`, parametrized boundary matrices for each invariant.
  - `tests/scripts/dev_tools/test_validate_orchestration_artifacts_ux_dispatch.py`, using the `_read_text` stub.
  - `tests/scripts/dev_tools/test_ux_state_parity.py`, with a minimum case-count floor.
- TS:
  - `extensions/drm-harness/test/lib/validate/ux-state-core.test.ts`
  - `extensions/drm-harness/test/lib/validate/ux-state-parity.test.ts`
  - Update `mcp-tool-inputs-parallel-validation.test.ts`.
  - Add `ux-state` `toContain` assertions to the MCP definition tests.
- Pester:
  - `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Tests.ps1`, plus a split file per concern if a file would exceed 500 lines. Cover recomputation, staleness, invalidation (including transitive and correction cases), readiness refusals, resumption with missing or changed evidence, record rejection paths (UX-07, UX-04), profile reading, and the Electron non-default rule.
  - Extend the three gate-test literal lists and the Parity.Cases file.
- All approvals, receipts, and Penpot identifiers in fixtures are synthetic and labeled `"fixture": true` or named with a `fixture-` prefix. Tests use in-memory seams and no temp files.
- Cadence (from the baseline evidence): pester and pytest are measured at T6 with the diagnostic failed, and jest-extension at T0. Phase gates run test selections; the Phase 0 baseline and final QA are local-full.

## Pre-Mortem

- Review checklists: a reviewer may flag the gate edit as incomplete because `$script:DocsEstateCheckpointPaths` is not updated, or flag the bundle and `core.json` mirror as out-of-scope distribution. Mitigation: the spec states both decisions explicitly, and the plan cites this research.
- Coverage: the new TS file lacks a per-file threshold because `jest.config.cjs` has no global key, so coverage would go unenforced; PowerShell seams left untested would also drop line coverage. Mitigation: add `jest.ux-workflow-coverage.json` with lines 85 / branches 75, and add Pester cases for every seam path.
- Mirror parity: the four gate copies, the Claude bundle lib copies, and the Python/TS parity corpus must stay identical. Mitigation: one plan task edits all copies, and the task check runs `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the gate Parity tests, and both parity-corpus tests.
- File size: `jest.config.cjs` is at 699 lines. `validate_orchestration_artifacts.py` is about 503 lines and grows by a few lines. `UxWorkflow.psm1` could exceed 500 lines. Mitigation: use a sibling JSON coverage map, split helpers into `_ux_state_*.py` modules, and split the PowerShell module into submodules imported from `$PSScriptRoot`.
- Test isolation: Pester tests that hash real files or read the clock would break determinism. Mitigation: inject byte-reader and clock seams; use in-memory fixtures; no temp files.
- CI-only behavior: the epic runs with `child_ci` `integration_only`, so integration-dependent checks resolve only in CI. `check_quality_tiers.py` fails CI if the new lib folder is unclassified. The installed MCP server does not expose `ux-state` until an extension release. Mitigation: add the `quality-tiers.yml` entry in the same task as the lib; run `check_quality_tiers.py` locally; validate through the Python CLI during this epic rather than the installed MCP tool.
- Evidence: evidence must go to `.dev/active/1326-ux-run-state-and-approval-manifest/evidence/<kind>/`, and fixture approvals must never resemble real receipts. Mitigation: canonical evidence paths and a `fixture` label on every simulated approval and receipt.

## Automation Feasibility

No step in this child requires human interaction. Every behavior is exercised with synthetic fixtures:

- simulated approval records
- simulated receipt references (`receipt_sha256` and session values marked as fixtures)
- simulated Penpot file, page, and board identifiers and export hashes
- simulated profile selections

Real receipt capture (`/ux-approve`) and Penpot access belong to downstream children. Validators, the library, and the gate change can all be verified by the local toolchain plus CI.

## Open Decisions for the Spec or Orchestrator

1. **Consuming-repository `.dev/ux/**/*.json` writes.** Approval records, manifests, and `application-profile.json` are classified as implementation by `Test-ImplementationPath`, because only the known development-docs root prefixes are exempt. Without a ready orchestrator-state these writes are denied. Options:
   - Add a `.dev/ux/` exemption in this child, which widens the gate.
   - Defer the exemption to the write-boundary child in wave 1.
   - Store the records as `.md` with fenced JSON.

   Recommendation: defer to the wave-1 write-boundary child and record the dependency. Wave-0 tests do not write these files.
2. **Mirror of `.claude/lib/ux-workflow/`.** Adding the bundle copies and `core.json` entries is required for existing tests. Confirm that this mechanical mirror counts as in scope.
3. **`$script:DocsEstateCheckpointPaths`.** The recommendation is to leave it unchanged.
4. **Contract documentation.** Document the contract in `spec.md` and docstrings rather than in a new generated rule.

## Unverified for the Orchestrator

- Git history and GitHub state: whether #1325 and #1326 labels, links, or other open PRs touch the same files.
- Exact current CI job layout and whether `check_quality_tiers.py` runs in the quality-checks workflow on this branch (the manifest comment says it does; the workflow file was not read).
- Line counts other than those stated, including the exact count of `validate_orchestration_artifacts.py`.
- The release cadence that determines when the installed MCP server exposes `ux-state`.
