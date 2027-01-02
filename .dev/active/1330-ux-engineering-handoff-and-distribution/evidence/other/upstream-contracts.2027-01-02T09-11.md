# Upstream contracts consumed by this child (issue #1330)

Timestamp: 2027-01-02T09-11
Command: `git show`, `git ls-tree`, and `git grep` over `origin/epic/ux-gated-workflow-integration` at 4e067b323f3284ad7cd7f720ebba74cb9d900e29, and `git rev-parse` of the same paths at HEAD
EXIT_CODE: 0
Output Summary: Every V check, every TC item, and every planned contract is present. Each file named below exists at HEAD with the same blob as on the integration branch.

## Fixed Checks

| ID | Status | Observed file and symbol | At HEAD |
| --- | --- | --- | --- |
| V-1 | present | `.claude/lib/ux-workflow/UxWorkflow.psm1` exports `Read-UxGateState -StatePath -ByteReader [-Gate]` (`Found`, `ReasonCode`, `Gates`, `PermittedScope`, `NextAction`) and `Get-UxGateState -State [-Gate]` (`Gates` with `Status` and `Approved`). `UxGateState.psm1` also exports `Read-UxStateDocument -StatePath -ByteReader` (`State`, `ReasonCode`, `Detail`). Codes `STATE_MISSING` and `STATE_MALFORMED`. Statuses `not_started`, `in_review`, `approved`, `stale`, `reopened`. A `blocking_findings` item has `id`, `gate`, and `disposition` (`open`, `resolved`, `accepted`; `scripts/dev_tools/validate_ux_state.py`) | same |
| V-2 | present | `UxManifest.psm1`: `Test-UxApprovalManifestCurrent -ManifestPath -ExpectedSha256 -ByteReader` (`Current`, `ReasonCodes`, `MissingPaths`, `ChangedPaths`) with the seven planned codes, and `Read-UxApprovalManifest` (`Sha256`, `Manifest`, `Defect`). A manifest holds `entries` (`path`, `sha256`) and optional `penpot` (`file_id`, `page_id`, `board_id`, `export_path`, `export_sha256`) | same |
| V-3 | present | `UxApprovalRecord.psm1`: `Test-UxApprovalRecord` with the planned parameters (`Valid`, `ReasonCode`, `Detail`). Code order: `RECORD_MALFORMED`, `FIXTURE_NOT_ALLOWED`, `SOURCE_NOT_OWNER_RECEIPT`, `SCOPE_MISMATCH`, `GATE_MISMATCH`, `OPTION_MISMATCH`, `RECEIPT_REFERENCE_MISSING`, `RECEIPT_NOT_FOUND`, `RECEIPT_MISMATCH`, `RECEIPT_EXPIRED`, `MANIFEST_MISSING`, `MANIFEST_HASH_MISMATCH`, `MANIFEST_STALE`, `REUSE_INVALID`. `-ReceiptLookup` is mandatory and is called by position with the receipt hash and the session. `UxGateState.psm1`: `Get-UxInvalidatedGates -State -ApprovalRecords -ChangedInputTags -ChangedPaths -ByteReader` (`ReopenedGates`, `StaleApprovals`, `Corrections`) | same |
| V-4 | present | `route: upstream`. `VIRTUAL_RESOURCE_DIRECTORIES` of `scripts/dev_tools/push_down_codex_and_agents_customizations.py` and of `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` ends with `.codex/lib/ux-workflow` and `.codex/lib/ux-workflow/profiles` | same |
| V-5 | present | `.claude/lib/ux-workflow/profiles/` holds both profiles. `.claude/lib/ux-evidence/` holds the seven planned files and `templates/` with `ipc-mock-adapter.ts.template`, `msw-handlers.ts.template`, `preview-guidance.md`, `sidecar-mock-adapter.ts.template`, and `storybook-story.tsx.template`. The Claude bundle holds 12 copies and the Claude `core.json` 12 entries. No Codex manifest, `resources/lib/` copy, or publisher pair names `ux-evidence` | same |
| V-6 | present | `$script:CheckpointPaths` of `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` holds `artifacts/orchestration/ux-state.json`. `enforce-orchestration-preimplementation-gate.Tests.ps1`, `enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1`, and `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` under `tests/scripts/claude-hooks/` name that path | same |
| V-7 | present | TC-9 to TC-12 hold. `config/harness-parity-matrix.json` holds `claude:skill:` and `codex:skill:` entries of `ux-approve`, `ux-brief`, `ux-design`, `ux-orchestrate`, and `ux-review`, and `claude:agent:` and `codex:agent:` entries of the three agents. The `.claude/` paths in the skill sources are listed below | same |
| V-8 | present | `electron-react-sidecar`: production `src/main/**`, `src/preload/**`, `src/renderer/**`, `sidecar/**`; `web-react`: production `src/**`; both: preview `previews/**`, `.storybook/**`, `mocks/**`. No entry lies under `.dev/potential/` or `.dev/ux/` | same |
| V-9 | present | TC-1 to TC-8 hold. The entry functions are listed below | same |
| V-10 | present | `validate_ux_state_text(text) -> list[str]` in `scripts/dev_tools/validate_ux_state.py`; `validateUxStateText` in `extensions/drm-harness/src/lib/validate/ux-state-core.ts`; the CLI choice `ux-state` in `scripts/dev_tools/validate_orchestration_artifacts.py`; the MCP type `ux-state` in `mcp-tool-inputs.ts`, `mcp-tool-definitions.ts`, and `mcp-repo-automation-tool-definitions.ts` | same |

## Merged Names of #1327 and #1328

| ID | Status | Observed file and symbol |
| --- | --- | --- |
| TC-1 | present | `UxApprovalReceiptLookup.psm1`: `Get-UxApprovalReceiptLookup -RepositoryRoot -Repository -WorkflowSlug -ByteReader [-StoreRoot] [-ProfileResolver]` returns a script block with `param($ReceiptSha256, $Session)` |
| TC-2 | present | `UxApprovalReceipt.psm1`: `Get-UxApprovalRepositoryKey -RepositoryRoot` returns the repository key |
| TC-3 | present | `record-ux-approval.ps1` in both hook trees; `Invoke-UxApprovalCaptureHook` in both |
| TC-4 | present | `enforce-ux-write-boundary.ps1` in both hook trees; `Invoke-UxWriteBoundaryHook` and `Invoke-UxWriteBoundaryDecision` in both |
| TC-5 | present | The pair `.codex/lib/ux-approval` stands before the `ux-workflow` pairs in both publishers; `extensions/drm-harness/resources/lib/ux-approval/` holds `UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1` |
| TC-6 | present | `enforce-ux-approve-typed-invocation.ps1` exists in `.claude/hooks/` only; `enforce-orchestration-preimplementation-gate-ux-records.ps1` exists in both trees and exempts the three named record forms |
| TC-7 | present | `ux-approve`: `SKILL.md` in the Codex `core.json` and `shared.json`; `references/standard.md` in `shared.json` only |
| TC-8 | present | `UX_WRITE_BOUNDARY_BLOCKED:` and `UX_WRITE_BOUNDARY_UNCOVERED:` in `enforce-ux-write-boundary.ps1`; `UX_APPROVE_MODEL_INVOCATION_BLOCKED:` in `enforce-ux-approve-typed-invocation.ps1` |
| TC-9 | present | `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`: both files of each in the Codex `shared.json`, none in the Codex `core.json` |
| TC-10 | present | The three agents in `.claude/agents/`; 18 files in `.codex/agents/` (base, `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` of each) |
| TC-11 | present | `enforce-ux-agent-write-scope.ps1` in `.claude/hooks/` only, with `UX_AGENT_WRITE_SCOPE_BLOCKED:` and `Invoke-UxAgentWriteScopeDecision -HookInputRaw -ProfileResolver` |
| TC-12 | present | `ux-orchestrate`: item `Uncovered paths` of `## Enforcement Boundaries`; `ux-approve`: `## Uncovered Paths`; `### Handoff Request` of `ux-orchestrate` states without a condition that `ux-implementation-handoff` is not available |

### Entry functions of the hooks

| Hook | Tree | Entry function and payload parameter | Seams |
| --- | --- | --- | --- |
| `record-ux-approval.ps1` | Claude, event `UserPromptExpansion`, matcher `ux-approve` | `Invoke-UxApprovalCaptureHook -PayloadRaw -SessionRoot` | `WorktreeResolver`, `StateExists`, `ByteReader`, `Clock`, `ProfileResolver`, `DirectoryCreator`, `FileExists`, `FileWriter`, `DependencyFailure` |
| `record-ux-approval.ps1` | Codex, event `UserPromptSubmit` | `Invoke-UxApprovalCaptureHook -PayloadRaw -SessionRoot` | the same list |
| `enforce-ux-write-boundary.ps1` | Claude | `Invoke-UxWriteBoundaryHook -SessionRoot -ReadPayload -DecisionArgument`; `Invoke-UxWriteBoundaryDecision -PayloadRaw -SessionRoot` | `StateExists`, `ByteReader`, `WorktreeListInvoker`, `ProfileResolver`, `ProfileRoot` |
| `enforce-ux-write-boundary.ps1` | Codex | `Invoke-UxWriteBoundaryHook -PayloadRaw -SessionRoot -DecisionArgument`; `Invoke-UxWriteBoundaryDecision -Payload -SessionRoot` (parsed object) | the same list |

### `.claude/` paths named by `.agents/skills/ux-*`

- `ux-design/SKILL.md`: line 10 `.claude/lib/ux-evidence/templates/` and its `preview-guidance.md`; lines 62 and 65 `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1`; line 68 `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` and `.claude/lib/ux-evidence/penpot-live-check-runbook.md`.
- `ux-orchestrate/SKILL.md`: line 205 `.claude/skills/orchestrate/SKILL.md`; lines 228 to 230 and 254 `.claude/lib/ux-workflow/` and `.claude/lib/ux-approval/` with `UxWorkflow.psm1`, `UxApprovalReceipt.psm1`, and `UxApprovalReceiptLookup.psm1`.
- `ux-approve`, `ux-brief`, and `ux-review`: none.

## Planned Contracts

| Planned contract | Status | Observed |
| --- | --- | --- |
| Run-state artifact type `ux-state` | present | V-1, V-6, V-10 |
| Shared PowerShell library `UxWorkflow.psm1` | present | V-1, V-2, V-3 |
| Application profile | present | V-5, V-8 |
| Durable record layout `.dev/ux/<workflow-slug>/` | present | The help of `UxWorkflow.psm1` states the layout. It names `handoff.md`; the spec of this child replaces it with the folder `handoff/` |
| Approval record | present | V-3, `UxApprovalRecordShape.psm1` |
| Approval receipt store and capture | present | TC-1, TC-2, TC-3 |
| Write-boundary hook | present | TC-4, TC-8 |
| Evidence capture | present | V-5 |
| Penpot adapter | present | V-5 |
| Skills and agents | present | TC-9, TC-10, TC-12 |

## Contract Changes of the Upstream Specs

| Upstream | Change | Name this plan uses |
| --- | --- | --- |
| #1326 | The gate-state query has the names `Get-UxGateState` and `Read-UxGateState`; `Read-UxStateDocument` is exported by `UxGateState.psm1` | The same names |
| #1326 | `.codex/lib/ux-workflow` and `.codex/lib/ux-workflow/profiles` are published as virtual directories | `route: upstream` |
| #1326 | The record gains `schema_version`, `approved_at`, `receipt.expires_at`, `candidate_lineage`, `reuses`, `source`, and optional `fixture` | The same names |
| #1326 | `MANIFEST_STALE` also covers a malformed manifest | The manifest check reports it as `MANIFEST_HASH_MISMATCH` |
| #1326 | `evidence_viewports` is an optional profile field | Not used by the writer |
| #1327 | The Claude capture event is `UserPromptExpansion`; `ux-approve` is a command skill | The same names |
| #1327 | `receipt_sha256` is the hash of the receipt file bytes; the run's `repository` value is the repository key | The same meaning |
| #1327 | The lookup of the validator is `Get-UxApprovalReceiptLookup` | The same name, through one adapter |
| #1327 | The preimplementation gate exempts three `.dev/ux/` record forms (CD-2); `handoff-input.json` and the writer's outputs are not among them | No widening |
| #1328 | No planned name changes. Added: the folder `.dev/ux/<workflow-slug>/review/`, four optional state keys, and `enforce-ux-agent-write-scope.ps1` | Rule U4 changes in [P1-T1] |
| #1329 | Capture entries carry `kind` and `viewport` only as metadata; the manifest keeps `path` and `sha256`. The Codex copy of `ux-evidence` is left to this child | [P3-T2] |

Result: PASS
