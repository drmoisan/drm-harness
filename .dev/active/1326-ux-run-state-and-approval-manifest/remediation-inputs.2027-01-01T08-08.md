# Remediation Inputs - Issue #1326

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `d39c5a51ececfca6322f5be20db20021a87a8803`
- Base: `origin/epic/ux-gated-workflow-integration`, merge base `c5d355656f32fceb72e2393beec6489a30059f7c`
- Source audits, in `.dev/active/1326-ux-run-state-and-approval-manifest/`: `policy-audit.2027-01-01T08-08.md`, `code-review.2027-01-01T08-08.md`, `feature-audit.2027-01-01T08-08.md`
- Path reason: the finding is contained, but the prior cycle was light, so the light path is not available.

## Finding F9: reuse verification accepts a record that breaks two S3 rules

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one private function, two byte copies, and one existing test file; it needs no external dependency or owner decision.
Finding-Scope: contained

- Location: `.claude/lib/ux-workflow/UxApprovalRecord.psm1`, `Get-UxReuseBindingDefect`, after the receipt-reference check at line 79.
- Observed: `Test-UxApprovalRecord` returns `Valid` true for a `reuses[]` entry whose record has `approved_at` equal to or later than `receipt.expires_at`. The same record checked directly returns `RECEIPT_EXPIRED`. An entry is also accepted when a G3 record is stored in a file named `G1-1.json`.
- Expected: both cases return `REUSE_INVALID`. Basis: S3 `approved_at` ("earlier than `receipt.expires_at`"), S3 `gate` ("must equal the gate in the file name when a path is supplied"), D11, and user-story UX-15 ("approved shared visual foundation").
- Cause: `UxApprovalRecordShape.psm1` leaves the expiry comparison to its caller, and the reuse path does not perform it.
- Correction:
  1. Reject the reused record when `ConvertTo-UxInstant` of `approved_at` is not earlier than that of `receipt.expires_at`. Do not read the clock.
  2. Reject the entry when the file name of `approval_record_path` does not match `<gate>-<positive integer>.json`, case-sensitively.
  3. Keep the existing comparisons, their order, and their messages.
  4. Copy the module byte for byte to `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` and `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1`.
  5. Add `reuse` rows to `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1`: approval at the expiry instant, approval after expiry, approval one second before expiry (valid), and a file name with another gate. Record the fail-before and pass-after runs.
  6. Check the UX-15 criterion in `user-story.md` again, without a text change, after verification passes.

## Verification

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- The remediation gate of the `atomic-plan-contract` skill, with per-file coverage of the changed module.

## Do Not Do

- Do not change a spec criterion text, an exported name or parameter, a reason code, or a hook.
- Do not weaken or remove an existing test row.
- Do not add receipt lookup, recursion, or a repository comparison for the reused record (F10); those need a spec decision.
- Do not include the other non-blocking findings in this cycle.
