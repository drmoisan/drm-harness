# 2026-12-30-ux-run-state-and-approval-manifest — Spec

- **Issue:** #1326
- **Parent (optional):** epic #1325 (`ux-gated-workflow`), wave 0, no dependencies
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Ready for Planning
- **Version:** 1.0
- **Work Mode:** full-feature
- **Primary design source:** `.dev/active/1326-ux-run-state-and-approval-manifest/research/research.2026-12-31T01-27.md` (cited below as "the research")
- **Epic manifest:** `.dev/epics/ux-gated-workflow/epic.md`
- **Decision record:** `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16 take precedence over `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md`)

## Overview

The gated UX workflow of epic #1325 needs a shared foundation that every other child of the epic consumes: a validated run-state artifact, a durable record layout, an approval record shape that binds an owner decision to hashed review material, an approval-manifest hash and staleness check, dependency-tag invalidation, resumption verification, gate readiness checks, and an application profile that declares production and preview paths. Without these contracts, the approval-capture hooks, the write-boundary hook, evidence capture, the skills, and the engineering handoff have no common state or approval model to read.

This child is wave 0 of the epic. It owns the interface contracts listed in `## Downstream Interface Contracts` and the acceptance scenarios UX-04, UX-07 (record side), UX-08, UX-09, UX-10, and UX-15. It adopts the recommended design of the research: responsibility is split by artifact.

- Python and TypeScript validate `artifacts/orchestration/ux-state.json`, the dispatcher-routed artifact, against a shared parity corpus.
- The PowerShell library `.claude/lib/ux-workflow/UxWorkflow.psm1` validates approval records and manifests and performs manifest recomputation, staleness, dependency-tag invalidation, resumption, readiness, gate-state queries, and profile reading. All file and clock access goes through injectable scriptblock seams.

The downstream consumers of the record-side contracts are PowerShell hooks (approval capture and the write boundary), so only the `ux-state` schema needs cross-language parity.

## Orchestrator Decisions

The research left open decisions for the orchestrator. The orchestrator settled them as follows; this spec adopts each one.

1. **`.dev/ux/**/*.json` writes in consuming repositories.** This child adds no preimplementation-gate exemption for `.dev/ux/`. `Test-ImplementationPath` continues to classify a `.json` write under `.dev/ux/` as an implementation write. The `.dev/ux/` write classification is deferred to the wave-1 child `ux-approval-capture-and-write-boundaries` and is recorded as a cross-child dependency in `## Cross-Child Dependencies`. Wave-0 tests write no files.
2. **Mechanical mirror of the library.** The byte mirror of `.claude/lib/ux-workflow/` into `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/`, one `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` entry per mirrored file, and a `quality-tiers.yml` entry for `.claude/lib/ux-workflow` are in scope, because existing contract tests require them (`tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts`, and `scripts/dev_tools/check_quality_tiers.py` rule QT008). Skills, agents, the parity matrix (`config/harness-parity-matrix.json`), and consumer-facing distribution remain out of scope. The mirror is a mechanical requirement of the repository, not distribution as the epic uses the term.
3. **Preimplementation gate checkpoint list.** `artifacts/orchestration/ux-state.json` is appended at the end of `$script:CheckpointPaths` in every copy of `enforce-orchestration-preimplementation-gate.ps1`: `.claude/hooks/`, `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`. It is appended, never inserted first, because the sibling legs (`enforce-orchestration-preimplementation-gate-bookkeeping.ps1`, `-records.ps1`, `-release.ps1`, `-release-receipt.ps1`) read `@($script:CheckpointPaths)[0]` as the orchestrator-state suffix. `$script:DocsEstateCheckpointPaths` in `enforce-orchestration-preimplementation-gate-docs.ps1` and its copies stays unchanged, because a UX run is not an orchestration run that should suppress the docs-estate leg. Reviewers should not report the unchanged docs list as an inconsistency.
4. **Contract documentation.** The contract is documented in this spec and in the module and validator docstrings (`scripts/dev_tools/validate_ux_state.py`, `extensions/drm-harness/src/lib/validate/ux-state-core.ts`, `.claude/lib/ux-workflow/UxWorkflow.psm1` comment-based help). No new generated rule is authored; a prose rule, if needed, belongs to the skills child.
5. **Validation languages.** Approval records, manifests, invalidation, resumption, readiness, gate-state queries, and profile reading are validated and implemented in the PowerShell library only. Only `ux-state.json` has Python and TypeScript validators, with a shared parity corpus under `tests/fixtures/ux_state/`.
6. **Profiles.** The profiles ship as `.claude/lib/ux-workflow/profiles/web-react.json` and `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json`. A consuming repository selects one through `.dev/ux/application-profile.json`. A missing selection is a readiness refusal with a next action, never an Electron default (D8).
7. **TypeScript coverage thresholds.** Per-file thresholds for the new TypeScript file(s) go into a sibling `extensions/drm-harness/jest.ux-workflow-coverage.json`, spread into `extensions/drm-harness/jest.config.cjs` with one line, because `jest.config.cjs` is near the 700-line advisory tier.

## Contract Changes

All Planned Contract Names in epic.md are kept; no planned name is renamed or removed. The plan revision granted by owner directive OD-1 adds the following contracts at the request of downstream children:

- **Codex copy of the library (#1327).** The library is published to Codex destinations at `.codex/lib/ux-workflow/`. It follows the existing virtual-directory pattern of `.codex/lib/epic-wave` and `.codex/lib/development-docs`: the files are stored once, as a byte copy of `.claude/lib/ux-workflow/`, under `extensions/drm-harness/resources/lib/ux-workflow/`; the pair `.codex/lib/ux-workflow` to `lib/ux-workflow` is added to `VIRTUAL_RESOURCE_DIRECTORIES` in `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` and in `scripts/dev_tools/push_down_codex_and_agents_customizations.py`; and each published path is listed in `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`. No physical `.codex/lib/` directory is created, because `test_no_physical_codex_lib_directory_exists` forbids one, and no `config/harness-parity-matrix.json` entry changes. For the Codex copy only, this supersedes the Non-Goals statement that the Claude bundle mirror is the only bundle change. A second pair, `.codex/lib/ux-workflow/profiles` to `lib/ux-workflow/profiles`, follows the first in both lists, because the publishers list only the files directly under a virtual root; the Python publisher CLI with `--packs` is a known exclusion, because it already publishes no virtual directory when the source root is the repository root.
- **Blocker classification inside the library.** The published Codex copy cannot reach `.claude/lib/orchestrator-state/`, so the library classifies `blocked_reason` values through `.claude/lib/ux-workflow/UxBlockedReason.psm1` (`Get-UxBlockerClassification -BlockedReason <string>`). Its mechanical and non-mechanical lists are pinned to `$script:MECHANICAL_BLOCKED_REASONS` and `$script:NON_MECHANICAL_BLOCKED_REASONS` of `.claude/lib/orchestrator-state/OrchestratorState.psm1` by a Pester parity test. The Python and TypeScript validators still import their vocabulary modules (S1).
- **`receipt_sha256` (#1327).** `receipt.receipt_sha256` is the SHA-256 of the receipt file's raw bytes, rendered as 64 lowercase hexadecimal characters. `Get-UxReceiptHash -ReceiptPath <string> -ByteReader <scriptblock>` computes it and returns `$null` when the file is unreadable.
- **Seam-driven gate state and profile reads (#1327).** `Read-UxGateState -StatePath <string> -ByteReader <scriptblock> [-Gate <string>]` reads `ux-state.json` only through the byte reader and returns `[pscustomobject]@{ Found; ReasonCode; Gates; PermittedScope; NextAction }`; `ReasonCode` is `STATE_MISSING` (unreadable) or `STATE_MALFORMED` (invalid JSON, `artifact_type` other than `ux-state`, or a `gates` object without exactly `G1` to `G4` with S1 statuses), and `PermittedScope` is `none` when `Found` is false. Every library function reads files and the time only through its mandatory `-ByteReader` or `-Clock` parameter; the library supplies no default reader or clock. `Get-UxApplicationProfile` keeps its signature and reads only the selection path and `<ProfileRoot>/<profile_id>.json` through `-ByteReader`.
- **`evidence_viewports` (#1329).** S5 gains the optional field `evidence_viewports`: when present, a non-empty list of objects with exactly the keys `name`, `width`, and `height`, where `name` is kebab-case and unique within the list and `width` and `height` are positive integers. A malformed value is `PROFILE_MALFORMED`. An absent field is returned as `$null`. The shipped profiles omit it.
- **Resumption fixture switch.** `Get-UxResumptionReport` gains the optional switch `-AllowFixture`, passed to `Test-UxApprovalRecord` when the report validates each referenced approval record.

The planned approval-record field list is kept in full. This spec adds the following fields to the record without renaming or removing a planned field: `schema_version`, `approved_at`, `receipt.expires_at`, `candidate_lineage`, `reuses`, `source`, and the optional `fixture` marker. The planned "gate-state query" receives the function name `Get-UxGateState`; the epic named the capability but no function.

Clarifications (issue #1326 repeat preflight). These state how existing rules are read; they change no contract name, parameter, code, or result shape:

- **Non-empty strings and `schema_version`.** In S1 and S3 to S6, a non-empty string holds at least one character other than space, tab, LF, CR, VT, and FF. A JSON number equal to 1, including `1.0`, satisfies `schema_version`; a boolean does not.
- **`MANIFEST_STALE`.** `Test-UxApprovalRecord` returns `MANIFEST_STALE` when the manifest file hash matches the record but `Test-UxApprovalManifestCurrent` returns `Current` false for any reason, including `MANIFEST_MALFORMED`.
- **Readiness material codes.** `Test-UxGateReadiness` maps `MANIFEST_MISSING`, `MANIFEST_MALFORMED`, `ENTRY_MISSING`, and `PENPOT_EXPORT_MISSING` to `REVIEW_MATERIAL_MISSING`, and `MANIFEST_HASH_MISMATCH`, `ENTRY_HASH_MISMATCH`, and `PENPOT_EXPORT_HASH_MISMATCH` to `REVIEW_MATERIAL_CHANGED`. The expected hash is `gates.<Gate>.manifest_sha256` when it is non-null, otherwise the recomputed hash of `-ManifestPath`.
- **Current record in invalidation.** The current record of a gate is the supplied record whose `gate` is that gate and whose `manifest_sha256` equals `gates.<Gate>.manifest_sha256` in `-State`; other records for the gate are ignored. Its manifest path is `gates.<Gate>.approval_record_path` with the trailing `.json` replaced by `.manifest.json`.

## Behavior

- **Run state.** `artifacts/orchestration/ux-state.json` is a disposable run-state artifact (D13) with `artifact_type: "ux-state"`. It records the current stage, the status of gates G1 to G4, the pending decision or blocker, remaining questions, target references, blocking findings, and the next action. Waiting for a human is distinguished from technical failure through the existing `blocked_reason` vocabulary. It validates through the Python CLI, the TypeScript port, and the MCP tool `validate_orchestration_artifacts`.
- **Durable records.** Committed records live under `.dev/ux/<workflow-slug>/` in the consuming repository (D13). This child defines the layout and the record shapes; it writes no records.
- **Approval records.** An approval record binds gate, repository and workflow scope, option, `manifest_sha256`, a receipt reference (`receipt_sha256`, session, time), accepted uncertainties, next permitted scope, and `depends_on` tags (D11, D12). A record is valid only with `source: "owner_receipt"` and a receipt reference that the injected receipt lookup confirms. An agent recommendation, a directive, validator success, or a bare hash never stands in for a receipt (UX-07).
- **Approval manifests.** A manifest lists a SHA-256 for every evidence file, plus optional Penpot file, page, and board identifiers and export hashes (D12). Every dependent action recomputes the hashes. The hashing follows the pr-body receipt pattern of `Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`: raw bytes through an injectable reader, SHA-256, lowercase hexadecimal, case-insensitive comparison, and ordered reason codes.
- **Non-transfer (UX-04).** A revised or combined candidate receives a new option identifier. An approval binds to one option identifier and one manifest hash, so it never transfers to another candidate; `candidate_lineage` is informational and never satisfies an approval check.
- **Invalidation (UX-08, D15).** A change to a tagged input reopens every gate whose `depends_on` contains that tag and every gate that depends on a reopened gate through a `gate:Gx` tag. A change to an untagged input reopens nothing and is returned as a correction whose materiality the `ux-reviewer` states downstream. A change to any file listed in an approval's manifest makes that approval stale regardless of tags. Gates that are not reached remain usable.
- **Resumption (UX-09).** Resumption rereads `ux-state.json` and every referenced approval record, recomputes each manifest, and reports the stage, decisions, remaining questions, target references, and blockers, together with the missing and changed paths.
- **Readiness (UX-10).** A gate is not reported ready when review material is missing or changed, a blocking finding for the gate is open, an upstream gate is not approved, or (for G3 and G4) no application profile is selected. Every result carries a non-empty `next_action`.
- **Shared visual foundation (UX-15).** A later workflow reuses an approved foundation only through an explicit `reuses[]` entry that names the other workflow's approval record and its `manifest_sha256`. The reuse entry is verified like any manifest binding; it never substitutes for an approval of the new workflow's own gate.
- **Application profiles (D8, D14).** A profile declares `production_paths` and `preview_paths`. The `web-react` and `electron-react-sidecar` profiles ship with the library. No profile is applied implicitly.

## Schema Definitions

Error strings use literal, context-prefixed text. Messages covered by the parity corpus render values with plain interpolation or JSON rendering, never Python `repr`, so the Python and TypeScript strings are byte-identical. No JSON Schema file is authored or imported (Foreign Schema Warning in `scripts/harness-generation/sources/rules/parallel-orchestration.md`).

### S1. `ux-state.json` — `artifacts/orchestration/ux-state.json`

Validated by `validate_ux_state_text` (Python) and `validateUxStateText` (TypeScript). Error prefix: `UX state`.

| Key | Type | Required | Rule |
| --- | --- | --- | --- |
| `schema_version` | int | required | must be `1` (a boolean is rejected) |
| `artifact_type` | string | required | must be `"ux-state"` |
| `workflow_slug` | string | required | kebab-case: lowercase letters and digits separated by single hyphens |
| `repository` | string | required | non-empty |
| `profile_id` | string or null | required | non-empty when a string |
| `record_root` | string | required | must equal `.dev/ux/<workflow_slug>/` |
| `stage` | string | required | one of `audit_discovery`, `structure`, `visual`, `interaction`, `handoff`, `complete` |
| `gates` | object | required | exactly the keys `G1`, `G2`, `G3`, `G4`; each value per the gate table below |
| `pending_decision` | object or null | required | `{gate, question, options}`; `gate` in `G1`..`G4`; `question` non-empty; `options` a non-empty list of non-empty strings |
| `blocked_reason` | string | required | member of the shared `blocked_reason` vocabulary, including `none` |
| `blocker_detail` | string or null | required | non-empty when a string |
| `remaining_questions` | list[str] | required | non-empty strings |
| `target_refs` | list[str] | required | non-empty strings |
| `blocking_findings` | list[object] | required | entries `{id, gate, disposition}`; `id` non-empty and unique; `gate` in `G1`..`G4`; `disposition` one of `open`, `resolved`, `accepted` |
| `next_action` | string | required | non-empty |
| `last_updated` | string | required | ISO 8601 UTC date-time ending in `Z` |
| `fixture` | bool | optional | boolean when present; marks a synthetic test artifact |

Gate value (`gates.Gx`):

| Key | Type | Rule |
| --- | --- | --- |
| `status` | string | one of `not_started`, `in_review`, `approved`, `stale`, `reopened` |
| `approval_record_path` | string or null | required non-null when `status` is `approved`; when a string, must start with `<record_root>approvals/` |
| `manifest_sha256` | string or null | 64 lowercase hexadecimal characters; required non-null when `status` is `approved` |
| `depends_on` | list[str] | each entry matches `gate:G[1-4]` or `input:<non-empty tag>` |

Cross-field invariants:

- **I1 Gate order.** A gate may have status `approved` only when every earlier gate in the order G1, G2, G3, G4 has status `approved`.
- **I2 Waiting for a human.** `blocked_reason` `human_decision_required` requires a non-null `pending_decision`.
- **I3 Technical failure.** A mechanical `blocked_reason` (classified by the shared vocabulary module) requires a non-null `blocker_detail`.
- **I4 Unblocked state.** `blocked_reason` `none` with a non-null `pending_decision` is an error.
- **I5 Completion.** `stage` `complete` requires every gate to have status `approved`.
- **I6 Root.** A non-object root, or text that is not valid JSON, yields a single error. The invalid-JSON message is `UX state is not valid JSON.` with no decoder detail, so the parity corpus can include the case.

Vocabulary reuse: the Python validator imports `scripts/dev_tools/_orchestrator_state_blocked_reason.py` (`VALID_BLOCKED_REASONS`, `classify_blocked_reason`); the TypeScript port imports `extensions/drm-harness/src/lib/validate/orchestrator-state-blocked-reason.ts` (`VALID_BLOCKED_REASONS`, `classifyBlockedReason`). The lists are not copied. Mapping guidance for producers: waiting for a human uses `human_decision_required`; Penpot or a tool being unavailable uses `external_dependency`; a technical failure uses a mechanical member such as `validator_failed`.

Unknown top-level keys are tolerated, matching the existing orchestration validators.

### S2. Durable record layout — `.dev/ux/<workflow-slug>/`

| Path | Content |
| --- | --- |
| `brief.md` | G1 brief |
| `alternatives/` | candidate structures and directions |
| `evidence/` | evidence files listed in manifests |
| `approvals/<gate>-<sequence>.json` | approval record (S3) |
| `approvals/<gate>-<sequence>.manifest.json` | approval manifest (S4) |
| `corrections.md` | corrections from untagged input changes, with materiality statements |
| `handoff.md` | engineering handoff (owned by the handoff child) |

`<sequence>` is a positive integer; a new approval for the same gate takes the next sequence and never overwrites an earlier record. The profile selection lives at `.dev/ux/application-profile.json` (S6). Approval receipts are never stored in the repository (D11, D13).

### S3. Approval record — `.dev/ux/<slug>/approvals/<gate>-<sequence>.json`

Validated by `Test-UxApprovalRecord`.

| Field | Type | Rule |
| --- | --- | --- |
| `schema_version` | int | must be `1` |
| `gate` | string | `G1`..`G4`; must equal the gate in the file name when a path is supplied |
| `scope.repository` | string | non-empty; must equal the expected repository |
| `scope.workflow_slug` | string | kebab-case; must equal the expected workflow slug |
| `option` | string | non-empty option identifier; must equal the expected option for the candidate under review |
| `candidate_lineage` | list[str] | optional; option identifiers the candidate was derived from; informational only |
| `manifest_sha256` | string | 64 lowercase hexadecimal characters; must equal the recomputed hash of the manifest file |
| `receipt.receipt_sha256` | string | 64 lowercase hexadecimal characters |
| `receipt.session` | string | non-empty |
| `receipt.recorded_at` | string | ISO 8601 UTC; time the capture hook wrote the receipt |
| `receipt.expires_at` | string | ISO 8601 UTC; later than `receipt.recorded_at` |
| `approved_at` | string | ISO 8601 UTC; time the coordinator consumed the receipt; not earlier than `receipt.recorded_at` and earlier than `receipt.expires_at` |
| `accepted_uncertainties` | list[str] | non-empty strings; may be an empty list |
| `next_permitted_scope` | string | `none` for G1 and G2, `preview` for G3, `production` for G4 |
| `depends_on` | list[str] | entries `gate:G[1-4]` or `input:<tag>`; for G2, G3, and G4 must contain the immediately preceding gate tag (for example `gate:G2` for G3) |
| `reuses` | list[object] | optional; entries `{workflow_slug, gate, approval_record_path, manifest_sha256}` (UX-15) |
| `source` | string | must be `owner_receipt` |
| `fixture` | bool | optional; a record with `fixture: true` is rejected unless the caller passes `-AllowFixture` |

The required preceding-gate tag makes the transitive closure over `gate:Gx` tags equal to "that gate and all downstream gates" (D15).

Rejection reason codes, evaluated in order with short-circuit, one code per result: `RECORD_MALFORMED`, `FIXTURE_NOT_ALLOWED`, `SOURCE_NOT_OWNER_RECEIPT`, `SCOPE_MISMATCH`, `GATE_MISMATCH`, `OPTION_MISMATCH`, `RECEIPT_REFERENCE_MISSING`, `RECEIPT_NOT_FOUND`, `RECEIPT_MISMATCH`, `RECEIPT_EXPIRED`, `MANIFEST_MISSING`, `MANIFEST_HASH_MISMATCH`, `MANIFEST_STALE`, `REUSE_INVALID`.

- `SOURCE_NOT_OWNER_RECEIPT` covers `source` values such as `recommendation`, `directive`, `validator`, and `hash_only` (UX-07).
- `RECEIPT_NOT_FOUND` and `RECEIPT_MISMATCH` come from the injected `-ReceiptLookup` seam. The lookup takes `receipt_sha256` and `session` and returns a receipt object (`gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, `session`, `recorded_at`, `expires_at`) or `$null`. A mismatch on any of those fields is `RECEIPT_MISMATCH`. The real lookup is supplied by `ux-approval-capture-and-write-boundaries`; wave-0 tests supply a fixture lookup.
- `RECEIPT_EXPIRED` applies when `approved_at` is not earlier than `expires_at`, and, with `-AtRecordTime`, when the injected clock is not earlier than `expires_at`. An approval consumed before expiry remains valid after the receipt expires, so resumption does not invalidate earlier approvals.
- `OPTION_MISMATCH` is the UX-04 check: a record for option `option-b` does not satisfy a check for `option-b-r1` or a combined `option-a-b`, even when `candidate_lineage` names `option-b`.

### S4. Approval manifest — `.dev/ux/<slug>/approvals/<gate>-<sequence>.manifest.json`

| Field | Type | Rule |
| --- | --- | --- |
| `schema_version` | int | must be `1` |
| `gate` | string | `G1`..`G4` |
| `workflow_slug` | string | kebab-case |
| `entries` | list[object] | non-empty; `{path, sha256}`; `path` repository-relative with forward slashes; `sha256` 64 lowercase hexadecimal; sorted by ordinal `path`; no duplicate paths |
| `penpot` | list[object] | optional; `{file_id, page_id, board_id, export_path, export_sha256}`; all non-empty strings; `export_sha256` 64 lowercase hexadecimal |

Canonical bytes: UTF-8 without BOM, LF line endings, object keys sorted ordinally, two-space indentation, one trailing LF. `New-UxApprovalManifest` emits these bytes so recomputation is stable. `manifest_sha256` is the SHA-256 of the manifest file's raw bytes, rendered as lowercase hexadecimal.

Staleness reason codes from `Test-UxApprovalManifestCurrent`: `MANIFEST_MISSING`, `MANIFEST_HASH_MISMATCH`, `MANIFEST_MALFORMED`, `ENTRY_MISSING`, `ENTRY_HASH_MISMATCH`, `PENPOT_EXPORT_MISSING`, `PENPOT_EXPORT_HASH_MISMATCH`. The result lists every missing and changed path, not only the first.

### S5. Application profile — `.claude/lib/ux-workflow/profiles/<profile_id>.json`

| Field | Type | Rule |
| --- | --- | --- |
| `schema_version` | int | must be `1` |
| `profile_id` | string | kebab-case; must equal the file base name |
| `description` | string | non-empty |
| `production_paths` | list[str] | non-empty list of non-empty repository-relative glob patterns |
| `preview_paths` | list[str] | non-empty list of non-empty repository-relative glob patterns; no pattern appears in both lists |
| `boundary_checks` | list[str] | members of `http`, `ipc`, `sidecar_lifecycle` |
| `capture_window_sizes` | list[object] | non-empty; `{name, width, height}`; positive integers; names unique |

Shipped profiles (default pattern values are data that a consumer overrides through the selection file):

- `web-react`: `boundary_checks` `["http"]`; `production_paths` `["src/**"]`; `preview_paths` `["previews/**", ".storybook/**", "mocks/**"]`.
- `electron-react-sidecar`: `boundary_checks` `["http", "ipc", "sidecar_lifecycle"]`; `production_paths` `["src/main/**", "src/preload/**", "src/renderer/**", "sidecar/**"]`; `preview_paths` `["previews/**", ".storybook/**", "mocks/**"]`.

Both shipped profiles carry `capture_window_sizes` entries for a desktop and a narrow width; the exact values are set in the plan and consumed by the evidence child.

### S6. Profile selection — `.dev/ux/application-profile.json` (consuming repository)

| Field | Type | Rule |
| --- | --- | --- |
| `schema_version` | int | must be `1` |
| `profile_id` | string | names a shipped profile |
| `production_paths` | list[str] | optional; replaces the profile default when present |
| `preview_paths` | list[str] | optional; replaces the profile default when present |

`Get-UxApplicationProfile` reason codes: `PROFILE_NOT_SELECTED` (selection file absent), `SELECTION_MALFORMED`, `PROFILE_UNKNOWN`, `PROFILE_MALFORMED`. Each refusal carries a non-empty `next_action`. No code path returns a profile when the selection is absent; there is no default profile (D8).

## Downstream Interface Contracts

These are the exact interfaces later children consume. A downstream plan's Phase 0 verification reconciles against the integration branch.

| Contract | Interface | Consumers |
| --- | --- | --- |
| `ux-state` schema | S1; Python `validate_ux_state_text(text: str) -> list[str]` in `scripts/dev_tools/validate_ux_state.py`; TypeScript `validateUxStateText(text: string): string[]` in `extensions/drm-harness/src/lib/validate/ux-state-core.ts`; CLI `validate_orchestration_artifacts.py ux-state <path>`; MCP `validate_orchestration_artifacts` with `artifact_type: "ux-state"` | skills child (coordinator), write-boundary hook, handoff child |
| Durable record layout | S2 | all children |
| Approval record shape | S3; `Test-UxApprovalRecord -Record <hashtable> -ExpectedRepository <string> -ExpectedWorkflowSlug <string> -ExpectedGate <string> -ExpectedOption <string> -ManifestPath <string> -ReceiptLookup <scriptblock> -ByteReader <scriptblock> -Clock <scriptblock> [-AtRecordTime] [-AllowFixture]` returning `[pscustomobject]@{ Valid; ReasonCode; Detail }` | capture child (receipt lookup), skills child (coordinator), handoff child |
| Approval manifest format and hash recomputation | S4; `New-UxApprovalManifest -Gate -WorkflowSlug -EvidencePaths [-Penpot] -ByteReader` returning `[pscustomobject]@{ Text; Sha256 }` (no file write); `Get-UxApprovalManifestHash -ManifestPath -ByteReader` returning a lowercase hexadecimal string or `$null` when the file is unreadable; `Test-UxApprovalManifestCurrent -ManifestPath -ExpectedSha256 -ByteReader` returning `[pscustomobject]@{ Current; ReasonCodes; MissingPaths; ChangedPaths }` | evidence child (emits entries), Penpot adapter, skills child |
| Invalidation | `Get-UxInvalidatedGates -State <hashtable> -ApprovalRecords <hashtable[]> -ChangedInputTags <string[]> -ChangedPaths <string[]> -ByteReader` returning `[pscustomobject]@{ ReopenedGates; StaleApprovals; Corrections }` | skills child (coordinator and `ux-reviewer`) |
| Gate-state query | `Get-UxGateState -State <hashtable> [-Gate <string>]` returning per-gate `Status`, `Approved`, and the run-level `PermittedScope` (`none`, `preview`, or `production`) | write-boundary hook, skills child |
| Readiness | `Test-UxGateReadiness -State -Gate -ManifestPath -ByteReader [-Profile]` returning `[pscustomobject]@{ Ready; ReasonCodes; NextAction }` | skills child, handoff child |
| Resumption | `Get-UxResumptionReport -StatePath -ByteReader -Clock -ReceiptLookup` returning stage, decisions, remaining questions, target references, blockers (with classification `waiting_for_human`, `external_dependency`, `technical_failure`, or `not_blocked`), pending decision, missing paths, changed paths, stale gates, and next action | skills child |
| Profile schema and read function | S5, S6; `Get-UxApplicationProfile -SelectionPath <string> -ProfileRoot <string> -ByteReader <scriptblock>` returning `[pscustomobject]@{ Found; Profile; ReasonCode; NextAction }` | write-boundary hook, evidence child, skills child |

`PermittedScope` is `production` only when G4 is approved and current, `preview` when G3 is approved and current and G4 is not, and `none` otherwise. A gate with status `stale` or `reopened` is not approved.

Readiness reason codes: `UPSTREAM_NOT_APPROVED`, `REVIEW_MATERIAL_MISSING`, `REVIEW_MATERIAL_CHANGED`, `BLOCKING_FINDING_OPEN`, `PROFILE_NOT_SELECTED` (G3 and G4 only). An empty manifest is `REVIEW_MATERIAL_MISSING`.

Invalidation semantics:

1. Seed: every gate whose current approval record's `depends_on` contains `input:<tag>` for a tag in `ChangedInputTags`.
2. Stale: every approval whose manifest lists a path in `ChangedPaths`, or whose recomputed manifest hash differs from its `manifest_sha256`; its gate is added to the seed and reported in `StaleApprovals`.
3. Closure: add every gate whose approval `depends_on` contains `gate:Gx` for a gate already in the set, until no gate is added.
4. Corrections: every tag in `ChangedInputTags` named by no `depends_on`, and every path in `ChangedPaths` listed in no manifest, is returned in `Corrections` with materiality `pending_review`. It reopens nothing.
5. Gates outside the result remain usable.

The function returns the result; it does not modify `ux-state.json` or write `corrections.md`.

## Cross-Child Dependencies

- **`.dev/ux/` write classification (owned by `ux-approval-capture-and-write-boundaries`).** Until that child lands, the preimplementation gate classifies `.json` writes under `.dev/ux/` in a consuming repository as implementation writes. The coordinator cannot write approval records, manifests, or `application-profile.json` through the gate without a ready orchestrator-state. This child ships no exemption.
- **Receipt lookup (owned by `ux-approval-capture-and-write-boundaries`).** `Test-UxApprovalRecord` and `Get-UxResumptionReport` require an injected `-ReceiptLookup`. The real receipt store and lookup function are delivered downstream.
- **Evidence manifest entries (owned by `ux-visual-evidence-and-design-tools`).** Evidence capture emits `entries[]` and `penpot[]` items in the S4 format.
- **Installed MCP server.** The installed MCP server exposes `ux-state` only after an extension release, which this epic does not perform (D4). During the epic, `ux-state` is validated through the Python CLI.

## Inputs / Outputs

- Inputs:
  - `artifacts/orchestration/ux-state.json` text (Python CLI, TypeScript dispatcher, MCP tool).
  - Approval records, manifests, evidence files, profile files, and the selection file, read through the `-ByteReader` seam.
  - The current time, read through the `-Clock` seam.
  - Receipts, read through the `-ReceiptLookup` seam.
- Outputs:
  - Validators return lists of error strings. The CLI prints errors to stderr and exits 1, or prints `ux-state validation passed: <path>` and exits 0 (existing dispatcher behavior).
  - Library functions return objects; no library function writes a file.
- Config keys and defaults: no new config key. Profile defaults are data in `.claude/lib/ux-workflow/profiles/`.
- Versioning: every new schema carries `schema_version: 1`. Changes are additive; existing artifact types, validators, and tests keep their behavior.

## API / CLI Surface

```text
$ python scripts/dev_tools/validate_orchestration_artifacts.py ux-state artifacts/orchestration/ux-state.json
ux-state validation passed: artifacts/orchestration/ux-state.json
```

- `ux-state` joins the simple-subparser group of `build_parser` in `scripts/dev_tools/validate_orchestration_artifacts.py` (no flags), with one routing branch. An unknown type still fails with `Unsupported artifact type: <type>`.
- `dispatchValidatorErrors` in `extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts` gains `case "ux-state"`.
- `VALID_ARTIFACT_TYPES` in `extensions/drm-harness/src/mcp-tool-inputs.ts` gains `"ux-state"` at the end of the set; the error message in `extensions/drm-harness/test/mcp-tool-inputs-parallel-validation.test.ts` is updated to end with `, ux-state. Got 'not-an-artifact'.`
- The `artifact_type` enums in `extensions/drm-harness/src/mcp-tool-definitions.ts` and `extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts` both gain `"ux-state"`, identically.
- PowerShell functions are listed in `## Downstream Interface Contracts`.

## Data & State

- `ux-state.json` is disposable run state; `.dev/ux/<slug>/` records are durable and committed by the consuming repository (D13).
- Gate statuses transition `not_started` -> `in_review` -> `approved`; invalidation moves an approved gate to `stale` (manifest change) or `reopened` (tagged-input change or upstream closure). Transition legality beyond invariants I1 and I5 is the coordinator's behavior in the skills child.
- Adding `ux-state.json` to `$script:CheckpointPaths` exempts writes to it from the readiness requirement; its presence does not admit implementation writes, which are still decided by orchestrator-state. The suffix match also exempts any path ending with the literal, which is the same accepted widening as the existing entries.
- Migration: none. No artifact exists yet.

## Constraints & Risks

- Synthetic fixtures only. Every simulated approval record, receipt, receipt lookup result, `ux-state` fixture, and Penpot identifier is labeled: JSON fixtures carry `"fixture": true`, and session and Penpot identifiers use a `fixture-` prefix. Fixture records are rejected unless `-AllowFixture` is passed.
- No npm dependencies are added. Generated harness files change only through their sources and the generator; this child changes no generated file and no parity-matrix entry.
- Approval receipts are never committed; the record holds a receipt reference only. **Disclosure (D11):** the receipt reference prevents an agent from fabricating an approval, because a valid record requires a receipt that only the owner's typed prompt produces. It is not cryptographic authentication: any process that can write the receipt store or the record can forge both, and the check proves consistency, not origin.
- Tests write no files and read no real clock; all file and clock access is injected.
- File size: `extensions/drm-harness/jest.config.cjs` grows by one line only. `scripts/dev_tools/validate_orchestration_artifacts.py` is above the 500-line guidance tier; validator helpers go into `_ux_state_*.py` modules if `validate_ux_state.py` would exceed 500 lines. `UxWorkflow.psm1` is split into submodules imported from `$PSScriptRoot` if it would exceed 500 lines.
- Coverage: line >= 85% and branch >= 75% for new Python and TypeScript; line >= 85% for new PowerShell (no branch gate).
- Risk: reviewers may report the unchanged `$script:DocsEstateCheckpointPaths` or the bundle mirror as defects. Mitigation: Orchestrator Decisions 2 and 3.
- Risk: the Python and TypeScript error strings diverge. Mitigation: the shared corpus is read by both test suites with a minimum case-count floor, and messages avoid `repr`.
- Risk: gate copies or bundle mirrors drift. Mitigation: one plan task edits every copy; its check runs the bundle contract tests and the gate parity tests.

## Implementation Strategy

- New production files:
  - `scripts/dev_tools/validate_ux_state.py` (plus `_ux_state_*.py` helpers if needed)
  - `extensions/drm-harness/src/lib/validate/ux-state-core.ts`
  - `.claude/lib/ux-workflow/UxWorkflow.psm1` (plus submodules if needed)
  - `.claude/lib/ux-workflow/profiles/web-react.json`
  - `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json`
  - byte copies of every `.claude/lib/ux-workflow/` file under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/`
  - `extensions/drm-harness/jest.ux-workflow-coverage.json`
- Edited files:
  - `scripts/dev_tools/validate_orchestration_artifacts.py`
  - `extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts`
  - `extensions/drm-harness/src/mcp-tool-inputs.ts`
  - `extensions/drm-harness/src/mcp-tool-definitions.ts`
  - `extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts`
  - `extensions/drm-harness/jest.config.cjs` (one spread line)
  - every copy of `enforce-orchestration-preimplementation-gate.ps1` (append the literal; update the `Test-ImplementationPath` comment that counts the names)
  - `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`
  - `quality-tiers.yml` (`- path: ".claude/lib/ux-workflow"`, `tier: T3`)
- Tests:
  - Python: `tests/scripts/dev_tools/test_validate_ux_state.py`, `tests/scripts/dev_tools/test_validate_orchestration_artifacts_ux_dispatch.py` (using `build_read_text_stub` from `validate_orchestration_artifacts_test_support.py`), `tests/scripts/dev_tools/test_ux_state_parity.py`.
  - TypeScript: `extensions/drm-harness/test/lib/validate/ux-state-core.test.ts`, `extensions/drm-harness/test/lib/validate/ux-state-parity.test.ts`, the updated `mcp-tool-inputs-parallel-validation.test.ts`, and `ux-state` `toContain` assertions in the MCP definition tests.
  - Shared corpus: `tests/fixtures/ux_state/*.json`, each `{name, artifact_type, checkpoint, expected_errors, fixture: true}`.
  - Pester: `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Tests.ps1`, split by concern if a file would exceed 500 lines; the literal lists in `enforce-orchestration-preimplementation-gate.Tests.ps1` (`$script:ExemptCheckpointLiterals`), `enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1` (`$CheckpointLiterals`), and `tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1`; a ux-state path case in `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`.
- Dependency changes: none.
- Logging: none; validators and library functions return results.
- Rollout: additive. Nothing consumes the contracts until wave 1. Fast mode: this child opens no pull request and merges directly into `epic/ux-gated-workflow-integration`; CI-dependent criteria are verified by integration CI.

## Non-Goals

- The approval receipt capture hook (Claude UserPromptSubmit hook and Codex extension of `authorize-root-epic-invocation.ps1`) and the receipt store.
- The write-boundary PreToolUse hook and the `.dev/ux/` write classification.
- Evidence capture with headless Chrome.
- The Penpot adapter and live Penpot checks.
- Skills (`ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`, `ux-implementation-handoff`) and agents (`ux-brief-facilitator`, `ux-designer`, `ux-reviewer`).
- Distribution: pack wiring for consumers, parity-matrix entries, generator sources, and an extension release. The mechanical bundle mirror of Orchestrator Decision 2 is the only bundle change.
- Python or TypeScript validators for approval records, manifests, or profiles.
- Changes to `$script:DocsEstateCheckpointPaths`.
- Cryptographic authentication of approvals (D11).
- Fixing the pre-existing inconsistency that the MCP definition enums advertise `portable-orchestration-handoff` while `VALID_ARTIFACT_TYPES` does not list it.

## Acceptance Criteria

- [ ] UX-04: `Test-UxApprovalRecord` returns `OPTION_MISMATCH` when an approval recorded for a candidate option is checked against a revised candidate option or a combined candidate option, including when the record's `candidate_lineage` names the original option, as shown by Pester tests using fixture records.
- [ ] UX-07 (record side): `Test-UxApprovalRecord` rejects a fixture record for each of these cases with the stated reason code: malformed record (`RECORD_MALFORMED`), `source` of `recommendation`, `directive`, `validator`, or `hash_only` (`SOURCE_NOT_OWNER_RECEIPT`), repository or workflow scope mismatch (`SCOPE_MISMATCH`), missing receipt reference (`RECEIPT_REFERENCE_MISSING`), receipt not returned by the lookup (`RECEIPT_NOT_FOUND`), receipt whose gate, option, scope, hash, or session differs (`RECEIPT_MISMATCH`), expired receipt (`RECEIPT_EXPIRED`), and manifest hash that differs from the recomputed hash (`MANIFEST_HASH_MISMATCH`).
- [ ] UX-07 (record side): a record carrying a bare `manifest_sha256` with no receipt reference is rejected, and a record with `fixture: true` is rejected with `FIXTURE_NOT_ALLOWED` unless `-AllowFixture` is passed, as shown by Pester tests.
- [ ] D11: an approval whose `approved_at` is earlier than `receipt.expires_at` remains valid when the injected clock is later than `receipt.expires_at`, and is rejected with `RECEIPT_EXPIRED` under `-AtRecordTime` with that clock, as shown by Pester tests.
- [ ] D12: `Get-UxApprovalManifestHash` returns the lowercase hexadecimal SHA-256 of the raw bytes supplied by the injected byte reader and returns `$null` for an unreadable file; `New-UxApprovalManifest` emits the S4 canonical bytes with entries sorted by ordinal path, and recomputing the hash of its output returns its reported `Sha256`.
- [ ] D12: `Test-UxApprovalManifestCurrent` reports `ENTRY_MISSING`, `ENTRY_HASH_MISMATCH`, `PENPOT_EXPORT_MISSING`, `PENPOT_EXPORT_HASH_MISMATCH`, `MANIFEST_MISSING`, and `MANIFEST_HASH_MISMATCH` for the corresponding fixture inputs and lists every missing and changed path in one result.
- [ ] UX-08: `Get-UxInvalidatedGates` reopens the gate whose `depends_on` names a changed `input:` tag and every gate reached through `gate:Gx` tags, leaves gates outside that closure out of the result, returns an untagged changed input as a correction with materiality `pending_review` without reopening any gate, and reports an approval as stale when any file in its manifest changed regardless of tags, as shown by Pester tests.
- [ ] D15: `Test-UxApprovalRecord` rejects a G2, G3, or G4 record whose `depends_on` lacks the immediately preceding gate tag with `RECORD_MALFORMED`.
- [ ] UX-09: `Get-UxResumptionReport` returns the stage, approved decisions with record paths, remaining questions, target references, pending decision, and blockers from a fixture `ux-state.json`, lists missing and changed evidence paths when a manifest entry is absent or altered, and classifies `human_decision_required` as `waiting_for_human` and a mechanical `blocked_reason` as `technical_failure`.
- [ ] UX-10: `Test-UxGateReadiness` returns `Ready = $false` with `REVIEW_MATERIAL_MISSING` for a missing or empty manifest, `REVIEW_MATERIAL_CHANGED` for a changed entry, `BLOCKING_FINDING_OPEN` for an open blocking finding on that gate, and `UPSTREAM_NOT_APPROVED` for an unapproved earlier gate, and every result, ready or not, carries a non-empty `NextAction`.
- [ ] UX-15: a record whose `reuses[]` entry names another workflow's approval record and matching `manifest_sha256` validates; a `reuses[]` entry with a mismatched hash or a missing record is rejected with `REUSE_INVALID`; and a reuse entry never satisfies the approval check for the new workflow's own gate.
- [ ] D8: `Get-UxApplicationProfile` returns `Found = $false` with `PROFILE_NOT_SELECTED` and a non-empty `NextAction` when `.dev/ux/application-profile.json` is absent, never returns the `electron-react-sidecar` profile without an explicit selection, and `Test-UxGateReadiness` for G3 and G4 refuses with `PROFILE_NOT_SELECTED` when no profile is supplied.
- [ ] D8, D14: `.claude/lib/ux-workflow/profiles/web-react.json` and `.claude/lib/ux-workflow/profiles/electron-react-sidecar.json` exist and pass the S5 profile validation in Pester, each with non-empty, disjoint `production_paths` and `preview_paths`; a selection file that overrides the path lists returns the overridden lists, and an unknown `profile_id` returns `PROFILE_UNKNOWN`.
- [ ] D14: `Get-UxGateState` returns `PermittedScope` `none` before G3 is approved, `preview` when G3 is approved and G4 is not, `production` when G4 is approved, and treats a `stale` or `reopened` gate as not approved, as shown by Pester tests.
- [ ] D13: `scripts/dev_tools/validate_ux_state.py` exposes `validate_ux_state_text(text) -> list[str]` and enforces every S1 key rule and invariants I1 to I6, with a valid case and each malformed case covered by Pytest, and imports the `blocked_reason` vocabulary from `scripts/dev_tools/_orchestrator_state_blocked_reason.py` rather than copying it.
- [ ] D13: `python scripts/dev_tools/validate_orchestration_artifacts.py ux-state <path>` exits 0 with `ux-state validation passed: <path>` for a valid fixture and exits 1 with the validator errors for an invalid fixture, as shown by a dispatch test using the `_read_text` stub; an unknown artifact type still fails with `Unsupported artifact type:`.
- [ ] D13: `extensions/drm-harness/src/lib/validate/ux-state-core.ts` exposes `validateUxStateText`, `dispatchValidatorErrors` routes `ux-state` to it, and the TypeScript and Python parity tests read the same `tests/fixtures/ux_state/*.json` corpus and assert byte-identical error lists, with a minimum case-count floor in the Python test.
- [ ] D13: `VALID_ARTIFACT_TYPES` in `mcp-tool-inputs.ts` and the `artifact_type` enums in `mcp-tool-definitions.ts` and `mcp-repo-automation-tool-definitions.ts` contain `ux-state`; `mcp-tool-inputs-parallel-validation.test.ts` asserts the updated full message; the MCP definition tests assert `ux-state` on both definition surfaces.
- [ ] D13: every copy of `enforce-orchestration-preimplementation-gate.ps1` ends `$script:CheckpointPaths` with `artifacts/orchestration/ux-state.json`, keeps `artifacts/orchestration/orchestrator-state.json` as the first element, and leaves `$script:DocsEstateCheckpointPaths` unchanged; the gate test literal lists and the parity cases include the ux-state path, and the Claude and Codex gate parity tests pass.
- [ ] The bundle copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` are byte-identical to `.claude/lib/ux-workflow/`, every bundled file is listed in `pack-manifests/core.json`, `quality-tiers.yml` classifies `.claude/lib/ux-workflow` as T3, and `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `claude-pack-manifest-completeness.test.ts`, and `scripts/dev_tools/check_quality_tiers.py` pass.
- [ ] Every simulated approval record, receipt, receipt lookup result, `ux-state` fixture, and Penpot identifier in the tests is labeled as a fixture (`"fixture": true` or a `fixture-` prefix), and no test creates a temporary file or reads the system clock.
- [ ] `spec.md` and the comment-based help of `UxWorkflow.psm1` state that the receipt reference prevents agent fabrication and is not cryptographic authentication (D11).
- [ ] New Python and TypeScript files reach line coverage >= 85% and branch coverage >= 75%, new PowerShell files reach line coverage >= 85%, per-file TypeScript thresholds are declared in `extensions/drm-harness/jest.ux-workflow-coverage.json` and spread into `jest.config.cjs`, and every new or edited production and test file stays at or below 800 lines.
- [ ] No npm dependency is added and no generated harness file or `config/harness-parity-matrix.json` entry changes, as shown by the branch diff.
- [ ] The full toolchain loop (format, lint, type check, architecture, unit, contract, integration) passes for the Python, TypeScript, and PowerShell surfaces on the integration branch after merge (pending integration CI).
- [ ] The quality-checks and test workflows on `epic/ux-gated-workflow-integration` complete successfully for the merge commit of this child (pending integration CI).

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests
- [ ] Behavior matches acceptance criteria on Claude and Codex gate copies
- [ ] Tests added for Python, TypeScript, and PowerShell surfaces
- [ ] Edge cases and error handling covered by tests
- [ ] Contract documented in this spec and in module and validator docstrings
- [ ] Toolchain pass completed (format -> lint -> type-check -> test)

## Seeded Test Conditions (from potential)

- [ ] Unit coverage for the Python validator, the TypeScript port, and the PowerShell module
- [ ] Parity corpus shared by the Python and TypeScript validators
- [ ] Pester coverage for manifest recomputation, staleness, invalidation, readiness, and resumption
