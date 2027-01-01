# Upstream Contract Verification (P0-T1, P0-T2)

Timestamp: 2027-01-01T09-30
Command: git fetch origin epic/ux-gated-workflow-integration; git ls-tree origin/epic/ux-gated-workflow-integration .claude/lib/ux-workflow/; git diff --quiet origin/epic/ux-gated-workflow-integration HEAD -- .claude/lib/ux-workflow extensions quality-tiers.yml; file reads of the modules and profiles
EXIT_CODE: 0
Output Summary: All wave-0 contracts are present on this branch and on the integration branch, with no difference between the two for the library, the extension tree, and quality-tiers.yml.

Status: VERIFIED

## Contracts

- `UxWorkflow.psm1` exists on `origin/epic/ux-gated-workflow-integration`: yes.
- Exported by `UxWorkflow.psm1`: `Get-UxApprovalManifestHash`, `Get-UxReceiptHash`, `New-UxApprovalManifest`, `Test-UxApprovalManifestCurrent`, `Test-UxApprovalRecord`, `Get-UxApplicationProfile`, `Get-UxGateState`, `Read-UxGateState`, `Get-UxInvalidatedGates`, `Test-UxGateReadiness`, `Get-UxBlockerClassification`, `Get-UxResumptionReport`.
- Manifest `entries` item fields: `path`, `sha256`.
- Manifest `penpot` item fields: `file_id`, `page_id`, `board_id`, `export_path`, `export_sha256` (computed by the builder; the caller supplies the first four).
- `New-UxApprovalManifest` parameters: `Gate`, `WorkflowSlug`, `EvidencePaths`, `Penpot` (optional), `ByteReader`. It returns `Text` and `Sha256`.
- `Get-UxApplicationProfile` parameters: `SelectionPath`, `ProfileRoot`, `ByteReader`. Result fields: `Found`, `Profile`, `ReasonCode`, `NextAction`.
- Refusal codes: `PROFILE_NOT_SELECTED`, `SELECTION_MALFORMED`, `PROFILE_UNKNOWN`, `PROFILE_MALFORMED`.
- `Get-UxByteSha256` (parameter `Byte`), `Test-UxPattern` (`Value`, `Form`), and `Test-UxRepositoryPath` (`Value`) are exported by `UxCommon.psm1` and not by `UxWorkflow.psm1`.
- `evidence_viewports` key set: `name`, `width`, `height` (no other key); null when a profile does not declare it.
- `capture_window_sizes`, `electron-react-sidecar`: `desktop` 1440x900, `narrow` 390x844.
- `capture_window_sizes`, `web-react`: `desktop` 1440x900, `narrow` 390x844.
- `core.json` lists all eleven `.claude/lib/ux-workflow/` files (nine modules, two profiles), as one contiguous block.
- `evidence/` folder of S2: `.dev/ux/<workflow-slug>/evidence/`, "evidence files listed in manifests".

## Reconciliation

Reconciliation: no difference
