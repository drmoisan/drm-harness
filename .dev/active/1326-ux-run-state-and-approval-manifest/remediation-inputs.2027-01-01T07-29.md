# Remediation Inputs - Issue #1326

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light

- Reviewed head: `a02d02695c593205ff24afc79d3bb122ac21cb8c`
- Base: `origin/epic/ux-gated-workflow-integration`, merge base `c5d355656f32fceb72e2393beec6489a30059f7c`
- Source audits, in `.dev/active/1326-ux-run-state-and-approval-manifest/`: `policy-audit.2027-01-01T07-29.md`, `code-review.2027-01-01T07-29.md`, `feature-audit.2027-01-01T07-29.md`

## Finding F1: reuse verification accepts an unapproved, fixture, or changed foundation

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one private function, its caller argument, two byte copies, and one existing test file; it needs no external dependency or owner decision.
Finding-Scope: contained

- Location: `.claude/lib/ux-workflow/UxApprovalRecord.psm1`, `Get-UxReuseBindingDefect` (lines 51 to 75), called at line 117.
- Observed: `Test-UxApprovalRecord` returns `Valid` true for a `reuses[]` entry whose record has `source: recommendation` and no receipt; whose record is `fixture: true` while `-AllowFixture` is not passed; or whose manifest lists an evidence file that was changed or deleted.
- Expected: each case returns `REUSE_INVALID`. Basis: `spec.md` Behavior ("The reuse entry is verified like any manifest binding", and a changed listed file makes the approval stale), `spec.md` Constraints (fixture records are rejected unless `-AllowFixture` is passed), S3 (`source` must be `owner_receipt`), and user-story UX-15 ("approved shared visual foundation").
- Correction: keep the existing comparisons and their messages first. Then reject a record for which `Get-UxApprovalRecordDefect` returns a defect, a fixture without `AllowFixture`, a source other than `owner_receipt`, and an absent receipt reference. Replace the hash-only manifest comparison with `Test-UxApprovalManifestCurrent` and keep the text "unreadable or changed" in the message. No exported name, parameter, reason code, or result shape changes.

## Light Fix Tasks

- [ ] [P0-T1] Fix F1 in `.claude/lib/ux-workflow/UxApprovalRecord.psm1`: make `Get-UxReuseBindingDefect` reject a reused record that is malformed, a disallowed fixture, not from `owner_receipt`, or without a receipt reference, and a reused manifest that `Test-UxApprovalManifestCurrent` does not report as current; copy the file byte for byte to `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` and `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1`.
- [ ] [P0-T2] Cover F1 in `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1`: add `reuse` rows for a source of `recommendation`, an absent receipt reference, a fixture record without `-AllowFixture`, a malformed record, a changed evidence file, and a deleted evidence file, each expecting `REUSE_INVALID`; keep the existing rows passing.
- [ ] [P0-T3] Close F1 in `.dev/active/1326-ux-run-state-and-approval-manifest/user-story.md`: change the UX-15 checkbox back to checked, without a text change, after the verification commands below pass.

## Verification

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- PoshQC format and analyzer on the changed PowerShell files.

## Do Not Do

- Do not change a spec criterion text, an exported name or parameter, a reason code, or a hook.
- Do not weaken or remove an existing test row.
- Do not add receipt lookup for the reused record; that would change the contract and needs a spec decision.
- Do not include the non-blocking findings F2 to F8 in this cycle.
