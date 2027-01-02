# Upstream Contracts: #1328

Timestamp: 2027-01-02T06-54
Command: `git fetch origin epic/ux-gated-workflow-integration`, `git rev-list --count HEAD..origin/epic/ux-gated-workflow-integration`, `sh SCRATCH/contracts.sh` (module exports, parameters, store root, registry), `sh SCRATCH/tol.sh` (`validate_ux_state_text` on the accept fixtures with the four added keys), `sh SCRATCH/probe.sh` (`Invoke-UxWriteBoundaryDecision` on synthetic payloads), and a read of the `## Contract Changes` sections
EXIT_CODE: 0
Output Summary: the integration branch is fully contained in this branch (0 commits missing). Every merged contract and every bullet U1 to U10 is present. One planned name differs (the Claude capture event) and changes no design. No contract is absent.

## Merge state

Merge commit 3c73b9a14 brought `origin/epic/ux-gated-workflow-integration` into this branch. After a new fetch, HEAD lacks 0 commits of that branch, so no further merge was needed.

## Merged contracts

| Contract | Planned name | Resolved name | Source |
| --- | --- | --- | --- |
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json`, `scripts/dev_tools/validate_ux_state.py`, TypeScript port | same; CLI subcommand `ux-state`; port `extensions/drm-harness/src/lib/validate/ux-state-core.ts` | #1326 spec |
| `ux-state` tolerates the four added top-level keys | `complexity_assessments`, `model_routing_receipts`, `gate_opened_at`, `uncovered_write_boundary_events` | tolerated: the five accept fixtures of `tests/fixtures/ux_state/` give no error with and without the four keys | #1326 spec S1 |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1` with ten named exports | all ten exported; `Get-UxBlockerClassification` and `Get-UxReceiptHash` are exported too; the copy under `extensions/drm-harness/resources/lib/ux-workflow/` is identical | #1326 spec |
| Resumption and readiness parameters | `-ReceiptLookup` of `Get-UxResumptionReport`; `-Profile` of `Test-UxGateReadiness`; `-AtRecordTime` and `-ReceiptLookup` of `Test-UxApprovalRecord` | present | #1326 spec |
| Application profiles | `electron-react-sidecar.json`, `web-react.json` | present under `.claude/lib/ux-workflow/profiles/`, each with `production_paths` and `preview_paths`; selection file `.dev/ux/application-profile.json` | #1326 spec S5, S6 |
| Durable layout and approval record | `.dev/ux/<workflow-slug>/`, `approvals/<gate>-<sequence>.json` and `.manifest.json` | same; fields as in the reconciliation record | #1326 spec S2, S3 |
| Evidence capture | headless-Chrome PNG capture | `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1`; output fields `entries`, `failures`, `no_sandbox_used`, `warnings` | #1329 spec |
| Penpot adapter and runbook | fixture-tested adapter, runbook | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | #1329 spec; #1369 (`minor-audit`, requirements in its `issue.md`) |
| Preview templates | Storybook story, MSW handler, mock adapters | `.claude/lib/ux-evidence/templates/` with four templates and `preview-guidance.md` | #1329 spec |
| Receipt capture | `/ux-approve <gate> <option>`; Claude UserPromptSubmit hook; Codex hook | same command form; the Claude event is `UserPromptExpansion`, `.claude/hooks/record-ux-approval.ps1`; Codex stays on `UserPromptSubmit`, `.codex/hooks/record-ux-approval.ps1`. No text of this plan names the event. | #1327 spec, Contract Changes |
| Write-boundary hook | one PreToolUse hook for Claude and Codex | `enforce-ux-write-boundary.ps1` | #1327 spec |

## Contracts of #1327

| Ref | Planned name | Resolved name on the merged tree | Source |
| --- | --- | --- | --- |
| U1 | receipt library names | `UxApprovalReceipt.psm1` and `UxApprovalReceiptLookup.psm1` under `.claude/lib/ux-approval/`; stored copy under `extensions/drm-harness/resources/lib/ux-approval/` identical; both publishers map `.codex/lib/ux-approval` to it; no physical `.codex/lib/` | #1327 spec |
| U2 | `Find-UxApprovalReceipt` | exported with `-NotBefore`, `-UsedReceiptSha256`, `-DirectoryLister`; statuses `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed` | #1327 spec |
| U3 | `Get-UxApprovalReceiptByHash`, `Get-UxApprovalReceiptLookup` | exported | #1327 spec |
| U4 | `Get-UxApprovalRepositoryKey` | exported, parameter `-RepositoryRoot` | #1327 spec |
| U5 | `Get-UxApprovalReceiptStoreRoot` | exported with `-RepositoryRoot` and `-ProfileResolver`; for a synthetic profile it returns a path that ends in `.drm-harness/ux-approval`; no environment variable is read in the library; lifetime 60 minutes | #1327 spec |
| U6 | skill `ux-approve`, `## Uncovered Paths` | four copies (`.agents`, `.claude`, both bundles), `disable-model-invocation: true` on Claude. Class names: `variables`; `substitutions`; `globs outside modelled commands`; `script files`; `interpreters with inline programs`; `xargs`; `find -exec`; `git checkout and git apply`; `package scripts`; `formatters with a write option`; `MCP tools`; `subprocesses`; `a human edit`; `Copilot` | #1327 spec |
| U7 | boundary hook last in its group, `Skill` group last | true in both registry copies, which are identical: eight PreToolUse groups; the group `Write\|Edit\|MultiEdit\|NotebookEdit\|Bash` holds `enforce-docs-role-write-scope.ps1`, then `enforce-ux-write-boundary.ps1`; the `Skill` group is last; context prefix `UX_WRITE_BOUNDARY_UNCOVERED:` | #1327 spec |
| U8 | `docs-authoring-roles.Registration.Tests.ps1` | `registers exactly one PreToolUse write-scope group in <Path>` requires one group and one occurrence of its own hook; the file is under `tests/scripts/claude-runtime/` | #1327 spec |
| U9 | `ux-hooks.Registration.Tests.ps1` and the brief item | `registers enforce-ux-write-boundary last in the <Runtime> group` and `registers the typed-invocation hook as the one hook of the Skill group`; brief item `UX write boundary (#1327)` present. Of the twelve test files that name the hook, only this suite asserts its position | #1327 spec |
| U10 | CD-2 | `enforce-orchestration-preimplementation-gate-ux-records.ps1` exempts `application-profile.json` and the record and manifest files under `approvals/` only; `git add` and `git commit` are not exempted | #1327 spec |

## Write-boundary behavior that the plan relies on

With a synthetic active run, every `pwsh` form of the capture command, the adapter, and the library call gets `UX_WRITE_BOUNDARY_UNCOVERED:` context and no denial. One case is denied as not derivable: a nested single-quote escape together with an output operator. Payloads and run state are fixtures.

## Contract Changes sections read

#1326, #1327, and #1329. #1369 has no `spec.md` (`minor-audit`). None of them withdraws a name that the plan uses.

## Spec status text

`spec.md` said that #1327 was not merged, in the status list, five contract rows, and one constraint line. Those statements now say that it is merged. No acceptance criterion, rule, or heading changed.

RESULT: RESOLVED
