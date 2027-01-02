# Contract Reconciliation: #1328

Timestamp: 2027-01-02T01-37
Command: read of the delivered files on `origin/epic/ux-gated-workflow-integration` and `git show origin/feature/ux-approval-capture-and-write-boundaries-1327:<path>`
EXIT_CODE: 0
Output Summary: every contract of the merged children #1326, #1329, and #1369 has a resolved name. The
#1327 names are read from its unmerged branch and need confirmation after it merges. Six statements of
the spec or plan no longer match and are corrected. No acceptance criterion changes.

## Merged contracts (final names)

| Planned contract | Resolved name | Source |
| --- | --- | --- |
| Run state | `artifacts/orchestration/ux-state.json`, `artifact_type` `ux-state`; Python CLI `validate_orchestration_artifacts.py ux-state <path>`, `scripts/dev_tools/validate_ux_state.py` (`validate_ux_state_text`), `extensions/drm-harness/src/lib/validate/ux-state-core.ts` | #1326 spec S1 |
| Library | `.claude/lib/ux-workflow/UxWorkflow.psm1`; on Codex published at `.codex/lib/ux-workflow/`, stored once under `extensions/drm-harness/resources/lib/ux-workflow/` (no physical `.codex/lib/` directory exists or may be created) | #1326 spec, Contract Changes |
| Manifest build and recompute | `New-UxApprovalManifest` (returns Text and Sha256, writes nothing), `Get-UxApprovalManifestHash` | #1326 |
| Staleness check | `Test-UxApprovalManifestCurrent` | #1326 |
| Dependency-tag invalidation | `Get-UxInvalidatedGates` (returns ReopenedGates, StaleApprovals, Corrections; a correction has materiality `pending_review` and is recorded in `corrections.md`) | #1326 |
| Gate-state query | `Get-UxGateState`, `Read-UxGateState` | #1326 |
| Readiness | `Test-UxGateReadiness` (Ready, ReasonCodes, NextAction) | #1326 |
| Resumption | `Get-UxResumptionReport` (decisions, blockers classified `waiting_for_human`, `external_dependency`, `technical_failure`, `not_blocked`; missing and changed paths; stale gates; next action) | #1326 |
| Approval record check | `Test-UxApprovalRecord`, with `-ReceiptLookup` and `-AtRecordTime` | #1326 spec S3 |
| Profile read | `Get-UxApplicationProfile`; selection file `.dev/ux/application-profile.json`; refusal `PROFILE_NOT_SELECTED`, no default profile | #1326 spec S5, S6 |
| Record files | `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json` and `<gate>-<sequence>.manifest.json`; a new approval takes the next sequence | #1326 spec S2 |
| Approval-record fields | `schema_version`, `gate`, `scope.repository`, `scope.workflow_slug`, `option`, `candidate_lineage`, `manifest_sha256`, `receipt.receipt_sha256`, `receipt.session`, `receipt.recorded_at`, `receipt.expires_at`, `approved_at`, `accepted_uncertainties`, `next_permitted_scope` (`none` for G1 and G2, `preview` for G3, `production` for G4), `depends_on`, `reuses`, `source` (`owner_receipt`), `fixture` | #1326 spec S3 |
| Shared foundation reference | a `reuses` entry `{workflow_slug, gate, approval_record_path, manifest_sha256}` of the new record | #1326 spec S3 |
| Routing keys in `ux-state.json` | the schema defines none, and unknown top-level keys are tolerated; the coordinator records `complexity_assessments` and `model_routing_receipts` in the shape of the orchestrator checkpoint | #1326 spec S1 |
| Capture command | `pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug <slug> -AlternativeId <id> -SourcePath <html>[;<html>] [-Viewport ...]`; JSON output with `entries` and `failures`, exit 1 on a failure; a manifest is built only when `failures` is empty | #1329 |
| Penpot adapter | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -Action capability, verify-scope, next, record, resume, export, or live-status`; the calling agent makes the Penpot tool call itself; runbook `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | #1329, #1369 |
| Preview templates | `.claude/lib/ux-evidence/templates/` (`storybook-story.tsx.template`, `msw-handlers.ts.template`, `ipc-mock-adapter.ts.template`, `sidecar-mock-adapter.ts.template`, `preview-guidance.md`) | #1329 |
| Evidence library on Codex | not published; Codex copies belong to ux-engineering-handoff-and-distribution (#1330) | #1329 spec, scope note |

No library function has a default reader or clock, and there is no command-line entry for
`UxWorkflow.psm1`. The coordinator imports the module in a PowerShell 7 call and passes
`-ByteReader` (path to raw bytes, or null when unreadable), `-Clock`, and, for #1327, `-DirectoryLister`.

## Unmerged contracts (branch of #1327, confirm after merge)

| Ref | Fact |
| --- | --- |
| U1 | Receipt library `.claude/lib/ux-approval/UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1`; Codex path `.codex/lib/ux-approval/`, stored under `extensions/drm-harness/resources/lib/ux-approval/` |
| U2 | `Find-UxApprovalReceipt` with `-Gate -Option -RepositoryRoot -Workflow -Now -NotBefore -UsedReceiptSha256 -ByteReader -DirectoryLister -StoreRoot -ProfileResolver`; `Status` is `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, or `Replayed` |
| U3 | `Get-UxApprovalReceiptByHash` and `Get-UxApprovalReceiptLookup` (CD-1); the scriptblock of the second is passed as `-ReceiptLookup` |
| U4 | `Get-UxApprovalRepositoryKey` gives the one accepted value for `repository` in `ux-state.json` and `scope.repository` in a record |
| U5 | Store root from `Get-UxApprovalReceiptStoreRoot -RepositoryRoot -ProfileResolver -StoreRoot`, normally `<user profile>/.drm-harness/ux-approval`, outside the repository, with no environment override; receipt lifetime 60 minutes |
| U6 | The skill `ux-approve` exists in `.agents/skills/`, `.claude/skills/`, and both bundles, with `disable-model-invocation: true` on Claude; a model call is denied with `UX_APPROVE_MODEL_INVOCATION_BLOCKED:`; Codex also accepts `$ux-approve`; its `## Uncovered Paths` section is the text that `ux-orchestrate` carries |
| U7 | `enforce-ux-write-boundary.ps1` is the last hook of the one `Write\|Edit\|MultiEdit\|NotebookEdit\|Bash` group of `.claude/hooks/pretooluse-dispatch.json`; a `Skill` group is the last group; context prefix `UX_WRITE_BOUNDARY_UNCOVERED:` |
| U8 | `docs-authoring-roles.Registration.Tests.ps1` then allows several hooks in that group and requires exactly one group with that matcher |
| U9 | `ux-hooks.Registration.Tests.ps1` (`registers enforce-ux-write-boundary last in the <Runtime> group`, `registers the typed-invocation hook as the one hook of the Skill group`) and the brief item `UX write boundary (#1327)` state that the boundary hook is last in its group |
| U10 | CD-2: the preimplementation gate exempts only `.dev/ux/application-profile.json` and the record and manifest files under `approvals/`; `git add` and `git commit` are not exempt |

## Mismatches and their correction

1. Plan: registration of the new hook as a new last group with the matcher of the docs-role group. After U7 to U9 a second group with that matcher fails the docs-role test and the last-group test. The acceptance criterion already says "in the `Write|Edit|MultiEdit|NotebookEdit|Bash` group". Correction: append the hook as the last hook of that group, after the boundary hook. No existing `source_pointer` shifts. Update the Claude row of the boundary order test (U9) and the brief sentence.
2. Plan: the case `defines no ux-approve skill on any surface` cannot pass after U6. Correction: assert that the command is the owner's typed form only, that no UX agent preloads `ux-approve`, and that the four skills contain no instruction to call it with the Skill tool.
3. Plan P2-T1 has an injectable repository-root seam only. The store root lies outside the repository, so the relative-path rule cannot place it. Correction: derive the store root through `Get-UxApprovalReceiptStoreRoot` with an injectable profile resolver, compare an absolute target with it before the repository-relative step, and, for a Bash command, search for the absolute root and for its last two segments, which covers the `~/` spelling.
4. Spec and plan: approval recording names five conditions. `Find-UxApprovalReceipt` also rejects a replayed receipt and needs the instant at which the gate was last opened and the hashes already used. Correction: one more labeled item after the five; the coordinator keeps the instant in the tolerated top-level key `gate_opened_at` of `ux-state.json`.
5. Spec and plan: uncovered paths are recorded per run. The state schema has no field for them. Correction: tolerated top-level key `uncovered_write_boundary_events`.
6. Spec and plan: Penpot and Codex. `ux-designer` has no Penpot tool and no adapter entry, so the coordinator performs an optional Penpot step. `.codex/lib/...` paths resolve through `extensions/drm-harness/resources/lib/...` in the path test, and the capture command is not available on Codex destinations until #1330.

The findings folder `.dev/ux/<workflow-slug>/review/` is an addition to the record layout of #1326 spec S2 and changes no path of it.

Checked and unchanged: 16 generated families, so 116 routed role files per set after the addition; the `write-scopes.ts` coverage entry; every test name that the plan cites for existing suites; the local baseline rule for a fast-mode child; the evidence fields that the direct merge gate reads.

## Open question (not decided here)

D13 states that the durable records are committed in the consuming repository. The spec of this child defines no commit step, and CD-2 leaves `git add` and `git commit` of those records to the preimplementation gate: they need a ready orchestrator checkpoint or a declared bookkeeping root. The skill states this limit and reports uncommitted records. Whether the coordinator gets a commit operation, or the epic ships a default, is a scope decision for the epic.
