# Research refresh: delivered upstream contracts (Issue #1330)

Timestamp: 2027-01-02T01-39
Basis: reading of `epic/ux-gated-workflow-integration` (#1326, #1329, #1369 merged, main synced with #1370), of the branch `feature/ux-approval-capture-and-write-boundaries-1327` through `git show`, and of the plan and spec of #1328. No test was run. This file supplements `research.2026-12-31T01-27.md`; where they differ, this file governs.

## 1. Delivered facts per contract row

### V-1 gate state (delivered, #1326)

- `UxWorkflow.psm1` exports `Get-UxApprovalManifestHash`, `Get-UxReceiptHash`, `New-UxApprovalManifest`, `Test-UxApprovalManifestCurrent`, `Test-UxApprovalRecord`, `Get-UxApplicationProfile`, `Get-UxGateState`, `Read-UxGateState`, `Get-UxInvalidatedGates`, `Test-UxGateReadiness`, `Get-UxBlockerClassification`, `Get-UxResumptionReport`. `UxGateState.psm1` also exports `Read-UxStateDocument`, which the root module does not re-export and which #1327 imports directly.
- `Read-UxStateDocument -StatePath -ByteReader` returns `State, ReasonCode, Detail`. `Read-UxGateState -StatePath -ByteReader [-Gate]` returns `Found, ReasonCode, Gates, PermittedScope, NextAction`. `Get-UxGateState -State [-Gate]` returns `Gates` (per gate `Status`, `Approved`) and `PermittedScope`.
- Reason codes: `STATE_MISSING`, `STATE_MALFORMED`. Gate statuses: `not_started`, `in_review`, `approved`, `stale`, `reopened`.
- State fields: `schema_version`, `artifact_type`, `workflow_slug`, `repository`, `profile_id`, `record_root`, `stage`, `gates.Gx{status, approval_record_path, manifest_sha256, depends_on}`, `pending_decision`, `blocked_reason`, `blocker_detail`, `remaining_questions`, `target_refs`, `blocking_findings[{id, gate, disposition}]` with disposition `open`, `resolved`, or `accepted`, `next_action`, `last_updated`, optional `fixture`.
- The state is read through a byte reader, not a text reader.
- No state field holds the selected option, so the only source of `-ExpectedOption` is the record's own `option`. The option comparison therefore proves only that the record agrees with the receipt, not with an independent selection.

### V-2 manifest (delivered, #1326)

- `Test-UxApprovalManifestCurrent -ManifestPath -ExpectedSha256 -ByteReader` returns `Current, ReasonCodes, MissingPaths, ChangedPaths`. Codes: `MANIFEST_MISSING`, `MANIFEST_MALFORMED`, `MANIFEST_HASH_MISMATCH`, `ENTRY_MISSING`, `ENTRY_HASH_MISMATCH`, `PENPOT_EXPORT_MISSING`, `PENPOT_EXPORT_HASH_MISMATCH`.
- The first differing path is the ordinal first over `MissingPaths` plus `ChangedPaths`.
- Manifest file: `entries[{path, sha256}]` and a separate optional list `penpot[{file_id, page_id, board_id, export_path, export_sha256}]`.

### V-3 approval record (delivered, #1326)

- `Test-UxApprovalRecord -Record -ExpectedRepository -ExpectedWorkflowSlug -ExpectedGate -ExpectedOption -ManifestPath -ReceiptLookup -ByteReader -Clock [-AtRecordTime] [-AllowFixture]` returns `Valid, ReasonCode, Detail`.
- Code order: `RECORD_MALFORMED`, `FIXTURE_NOT_ALLOWED`, `SOURCE_NOT_OWNER_RECEIPT`, `SCOPE_MISMATCH`, `GATE_MISMATCH`, `OPTION_MISMATCH`, `RECEIPT_REFERENCE_MISSING`, `RECEIPT_NOT_FOUND`, `RECEIPT_MISMATCH`, `RECEIPT_EXPIRED`, `MANIFEST_MISSING`, `MANIFEST_HASH_MISMATCH`, `MANIFEST_STALE`, `REUSE_INVALID`.
- The record does not store receipt consumption. `-ReceiptLookup` is mandatory and is called positionally with `(receipt_sha256, session)`; `$null` gives `RECEIPT_NOT_FOUND`. The V-3 branch of the plan for a stored consumption therefore does not apply, and the lookup branch is settled.
- A record stays valid after its receipt expires when `approved_at` is earlier than `expires_at`. An approval recorded after expiry gives `RECEIPT_EXPIRED`.
- Record fields: `gate`, `scope{repository, workflow_slug}`, `option`, optional `candidate_lineage`, `manifest_sha256`, `receipt{receipt_sha256, session, recorded_at, expires_at}`, `approved_at`, `accepted_uncertainties`, `next_permitted_scope`, `depends_on`, optional `reuses[{workflow_slug, gate, approval_record_path, manifest_sha256}]`, `source: owner_receipt`, optional `fixture`. Files: `.dev/ux/<slug>/approvals/<gate>-<sequence>.json` and the sibling `.manifest.json` (`ConvertTo-UxManifestPath`).
- `MANIFEST_*` codes of this function would mask refusal code 5 if they were reported as refusal code 3. The writer keeps its documented order only when its adapter defers the `MANIFEST_*` codes to the manifest check.
- A record with `fixture: true` needs `-AllowFixture`.

### Invalidation (delivered, #1326)

- `Get-UxInvalidatedGates -State -ApprovalRecords -ChangedInputTags -ChangedPaths -ByteReader` returns `ReopenedGates, StaleApprovals, Corrections`.

### V-4 Codex route of the library: `route: upstream`

- Both publishers already hold `.codex/lib/ux-workflow` from `lib/ux-workflow` and `.codex/lib/ux-workflow/profiles` from `lib/ux-workflow/profiles`. A publisher lists only files directly under a virtual root, so each subfolder needs its own pair.
- Existing tests: `tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py` (`test_ux_workflow_directory_publishes_stored_resources`, `test_ux_workflow_resources_match_claude_lib_sources`, `test_ux_workflow_pairs_are_last_two_virtual_directories`) and `extensions/drm-harness/test/lib/push-down/codex-agents-ux-workflow-directory.test.ts`. Both files assert that the two `ux-workflow` pairs are the last two entries, so a new pair goes before them.

### V-5 profiles, templates, tools (delivered, #1326, #1329, #1369)

- `.claude/lib/ux-workflow/profiles/`: `electron-react-sidecar.json`, `web-react.json`.
- `.claude/lib/ux-evidence/`: `Invoke-UxEvidenceCapture.ps1`, `Invoke-UxPenpotAdapter.ps1`, `UxChromeResolution.psm1`, `UxEvidenceCapture.psm1`, `UxPenpotJournal.psm1`, `UxPenpotObservation.psm1`, `penpot-live-check-runbook.md`, and `templates/` with `ipc-mock-adapter.ts.template`, `msw-handlers.ts.template`, `preview-guidance.md`, `sidecar-mock-adapter.ts.template`, `storybook-story.tsx.template`.
- `ux-evidence` has Claude bundle copies and Claude `core.json` entries. It has no Codex route: no `extensions/drm-harness/resources/lib/ux-evidence/`, no publisher pair, no Codex `core.json` entry. The #1329 spec (Scope note OQ-3, Non-Goals) assigns the Codex copies to this child. The present plan does not cover them.
- The `ux-evidence` modules import `../ux-workflow/`, which resolves in `.codex/lib/` too.
- `Invoke-UxEvidenceCaptureRun` in `UxEvidenceCapture.psm1` hard-codes the profile root `.claude/lib/ux-workflow/profiles` for the case without `-Viewport`. On a Codex-only installation that folder does not exist, so a capture without `-Viewport` fails; a capture with `-Viewport` does not read a profile. The #1327 hooks resolve the same folder from the `ModuleBase` of the loaded `UxWorkflow` module, which works in both trees.

### V-6, V-8, V-10 (delivered, #1326)

- V-6: `artifacts/orchestration/ux-state.json` is in `$script:CheckpointPaths`.
- V-8: no production or preview path of either profile lies under `.dev/potential/` or `.dev/ux/`.
- V-10: `validate_ux_state_text(text) -> list[str]` in `scripts/dev_tools/validate_ux_state.py`; `validateUxStateText` in `extensions/drm-harness/src/lib/validate/ux-state-core.ts`; CLI `validate_orchestration_artifacts.py ux-state <path>`; MCP type `ux-state`.

### V-9 approval capture and write boundary (#1327, on its branch, not merged)

- Libraries `.claude/lib/ux-approval/UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1`, stored for Codex in `resources/lib/ux-approval/`, with the publisher pair `.codex/lib/ux-approval` before the `ux-workflow` pairs.
- `Get-UxApprovalReceiptLookup -RepositoryRoot -Repository -WorkflowSlug -ByteReader [-StoreRoot] [-ProfileResolver]` returns the script block for `-ReceiptLookup` (decision CD-1). `Get-UxApprovalRepositoryKey -RepositoryRoot` gives the 64-hex value for the state field `repository` and the record field `scope.repository`. A receipt resolves only for the worktree root and user profile in which it was typed.
- Claude capture is a `UserPromptExpansion` hook matched on `ux-approve` (not `UserPromptSubmit`); Codex capture is a `UserPromptSubmit` hook. Both are `record-ux-approval.ps1` with the entry function `Invoke-UxApprovalCaptureHook`.
- Write boundary: `enforce-ux-write-boundary.ps1`, entry functions `Invoke-UxWriteBoundaryHook` and `Invoke-UxWriteBoundaryDecision` (the parameter names differ between the two trees). The Bash reader behind it is being reworked and will refuse a command whose quoted or nested parts it cannot read with certainty. No test of this child may depend on reader internals.
- Claude only: `enforce-ux-approve-typed-invocation.ps1`. Both trees: `enforce-orchestration-preimplementation-gate-ux-records.ps1` (decision CD-2), which exempts only `.dev/ux/application-profile.json`, `.dev/ux/<slug>/approvals/<gate>-<seq>.json`, and its `.manifest.json`.
- Skill `ux-approve`: `SKILL.md` is in Codex `core.json` and `shared.json`; `references/standard.md` is only in `shared.json`. That is the form of every shared skill: `core.json` lists no `references/standard.md`, `shared.json` lists 66.
- Prefixes: `UX_WRITE_BOUNDARY_BLOCKED:`, `UX_WRITE_BOUNDARY_UNCOVERED:`, `UX_APPROVE_MODEL_INVOCATION_BLOCKED:`.

### V-7 skills and agents (#1328, not started; names from its plan and spec)

- Skills `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`; agents `ux-brief-facilitator`, `ux-designer`, `ux-reviewer` (Claude Markdown and Codex TOML with the variants `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4`); Claude-only hook `enforce-ux-agent-write-scope.ps1` with the prefix `UX_AGENT_WRITE_SCOPE_BLOCKED:`.
- `ux-orchestrate` states the uncovered write paths under `## Enforcement Boundaries` and reports `ux-implementation-handoff` as unavailable under `### Handoff Request` until this child ships it.

## 2. Python pack mode (question 1 of the coordinator)

- Recorded evidence: `.dev/active/1326-ux-run-state-and-approval-manifest/evidence/other/codex-python-pack-mode-gap.2027-01-01T04-03.md`. With `--packs core` the Python Codex publisher publishes no `.codex/lib/` virtual directory; full-tree mode publishes all of them. Cause, from the code: stored resources are listed through the pack filter, which compares `extensions/drm-harness/resources/lib/...` paths with `.codex/lib/...` manifest paths.
- Affected acceptance criteria of #1330: none fail. The Codex-only criterion names the TypeScript `pushDownHarness`, whose filter does not drop these files. The criterion that both publishers publish `.codex/lib/ux-workflow/` is met by Python full-tree mode, and its test uses that mode.
- Remaining effect: a user who runs the Python CLI with `--packs core` receives UX hooks and skills without their libraries. The plan did not cover it. The gap affects every virtual directory, including `epic-wave`, and a fix changes shared publisher behavior, so it is a scope decision and is returned as a question.

## 3. Placement test (question 2 of the coordinator)

The selector "a path segment starts with `ux-` or contains `-ux-`" was compared with every bundle file that the epic and the #1327 branch add.

- Every such file is selected. Files with other names (`UxWorkflow.psm1`, `profiles/web-react.json`, `penpot-live-check-runbook.md`, `templates/*`) are selected through their `ux-workflow`, `ux-evidence`, or `ux-approval` folder. The names `record-ux-approval.ps1`, `enforce-ux-write-boundary.ps1`, `enforce-ux-approve-typed-invocation.ps1`, and `enforce-orchestration-preimplementation-gate-ux-records.ps1` do not start with `ux-` and are selected only through `-ux-`. A test that matched only the prefix would miss these four.
- Gap 1: the plan adds only `resources/lib/ux-workflow/` in its published form. `resources/lib/ux-approval/` and `resources/lib/ux-evidence/`, with subfolders, are not covered.
- Gap 2: the plan requires every `.agents/skills/ux-` path in both `core.json` and `shared.json`; `references/standard.md` is in `shared.json` only.
- Gap 3: a later epic file without either form would be skipped without a message. A fixed expected list taken from the [P0-T3] inventory closes this.

## 4. Existing tests that react to the writer files

`UxWorkflow.Manifest.Tests.ps1` (same file set and bytes in the Claude bundle, each file once in Claude `core.json`, a tier entry, no matrix entry) and `test_ux_workflow_resources_match_claude_lib_sources` (same set in `resources/lib/ux-workflow/`), together with the pack completeness tests, read the folders from disk. A new file under `.claude/lib/ux-workflow/` fails them until both copies and both `core.json` entries exist. The plan adds the files in Phase 1 and lists them in Phase 3, so the Phase 1 gate could not pass.

## 5. Writer consequences

1. State, records, manifests, and targets are read through `ReadBytes`. The exact `ReadText` set is `handoff-input.json` only.
2. `STATE_MALFORMED` maps to the refusal code `STATE_MISSING`.
3. `APPROVAL_RECORD_INVALID` covers every record code except the `MANIFEST_*` codes, which belong to `MANIFEST_HASH_MISMATCH`.
4. `BLOCKING_FINDING_OPEN` refuses for disposition `open` only. The schema has no open non-blocking finding; `accepted` and `resolved` pass.
5. Return-to-design conditions come from `Get-UxInvalidatedGates` called once per distinct `input:` tag of the records.
6. The writer needs a `ReceiptLookup` seam whose default is built from the #1327 lookup module, and a repository root seam. The CLI passes no `-AllowFixture`, so a fixture record through the real CLI is refused.
7. The golden output uses an injected lookup and a fixture repository value, so a path-derived repository key cannot make it depend on the platform.

## 6. Live checks

- Penpot: the live check of #1329 is recorded as verified on 2027-01-01 for the scoped read, create, property change, and SVG export (`.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/other/penpot-live-check.2027-01-01T19-12.md`). The interrupted write (runbook section 6) was not exercised live and needs the owner's session. It is open.
- `/ux-approve`: the live behavior of the capture hook and of the typed-invocation hook of #1327 is unverified until the owner runs its verification record. It is open.
- The #1330 criteria keep UX-12 as `unverified-live` with the missing prerequisite named. That stays accurate for the interrupted write, provided that the note and the document also state which steps were verified.

## 7. Questions that this child must not decide

- Q-A: `.dev/ux/<slug>/handoff/handoff-input.json` is not in the CD-2 exemption. Without a ready `orchestrator-state.json`, a coordinator's file-tool write of it is denied by the preimplementation gate in a consuming repository.
- Q-B: whether the Python pack-mode gap is fixed here or in a separate issue.
- Q-C: whether this child may change the profile root in `UxEvidenceCapture.psm1`, a file of #1329, so that a Codex-only capture works without `-Viewport`.
