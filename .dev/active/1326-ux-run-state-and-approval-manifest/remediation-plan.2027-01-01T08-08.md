# Remediation Plan, Cycle 2 - Issue #1326

- Canonical issue: #1326
- Branch: `feature/ux-run-state-and-approval-manifest-1326`
- Base: `origin/epic/ux-gated-workflow-integration`; the branch diff starts at the merge base of that ref and `HEAD`.
- Work Mode: full-feature
- Requirements source: `remediation-inputs.2027-01-01T08-08.md` (Remediation-Mode: proportionate; finding F9)
- Runtime tiers: pester=CURRENT, pytest=CURRENT, jest=CURRENT, jest-extension=CURRENT
- FEATURE is `.dev/active/1326-ux-run-state-and-approval-manifest`.
- SCRATCH is the session scratchpad subdirectory `issue-1326/`; evidence records the token SCRATCH.

## Objective

`Test-UxApprovalRecord` returns `REUSE_INVALID` for a `reuses[]` entry whose record was approved at or after the receipt expiry, or whose record file name does not carry the gate of the record and a positive integer sequence. Every existing accept and reject result, its check order, and its message stay the same. Exported names, parameters, and reason codes do not change.

## Design

The change is confined to `Get-UxReuseBindingDefect`. Both new checks go directly after the existing receipt-reference check and before the manifest check, in this order:

1. **File name.** The last segment of `approval_record_path`, split on `/` and `\`, must match the record gate, a hyphen, a positive integer without leading zeros, and `.json`, case-sensitively and to the end of the string. The gate is already known to be valid and equal to the entry gate. The defect text contains `file name`.
2. **Expiry.** `ConvertTo-UxInstant` of `approved_at` must be earlier than that of `receipt.expires_at`. Both values are already known to be valid instants. The clock is not read. The defect text contains `approved_at is not earlier than receipt.expires_at`.

At this position every existing comparison runs first, and the receipt object exists when its expiry is read. The function help names both new checks.

### Checks a reused record gets

`Get-UxReuseBindingDefect` was compared with `Resolve-UxApprovalRecordRejection` and with each S3 field rule of `spec.md`.

| S3 rule or code | Reused record |
|---|---|
| Field shape (`RECORD_MALFORMED`), including `approved_at` not earlier than `receipt.recorded_at` | Applied through `Get-UxApprovalRecordDefect` |
| `FIXTURE_NOT_ALLOWED`, `SOURCE_NOT_OWNER_RECEIPT`, `RECEIPT_REFERENCE_MISSING` | Applied |
| `scope.workflow_slug`, `gate`, and `manifest_sha256` against the expected value | Applied against the entry fields |
| `gate` against the file name | Added by this plan |
| `approved_at` earlier than `receipt.expires_at` | Added by this plan |
| `MANIFEST_MISSING`, `MANIFEST_HASH_MISMATCH`, `MANIFEST_STALE` | Applied through `Test-UxApprovalManifestCurrent`, reported as `REUSE_INVALID` |
| `RECEIPT_NOT_FOUND`, `RECEIPT_MISMATCH` (receipt lookup) | Excluded by the inputs (F10) |
| `REUSE_INVALID` for the reused record's own `reuses[]` (recursion) | Excluded by the inputs (F10); the list shape is checked |
| `scope.repository` against the expected repository | Excluded by the inputs (F10); the field shape is checked |
| `OPTION_MISMATCH` | Not applicable: an entry names no expected option |
| `RECEIPT_EXPIRED` with `-AtRecordTime` | Not applicable: it tests the record being written, and the inputs prohibit a clock read |
| Record folder of S2 | Excluded: part of F10, which needs a spec decision |

No further S3 rule on the reused record's own fields is left unenforced without a spec decision.

### Existing tests and fixtures

All dispositions are "unchanged". No existing row is edited or removed.

| Tests | Reason the result is unaffected |
|---|---|
| `Get-UxFixtureRecord`, `Get-UxFixtureRun` | `approved_at` is earlier than `receipt.expires_at`, and the record name is the gate with sequence 1. |
| `reuse` rows `valid`, `reused-fixture-with-allow-fixture-valid`, `reused-record-without-fixture-marker-valid` | The G3 record is at `G3-1.json` with the fixture times, so both new checks pass. |
| `reuse` rows `entry-hash-differs-from-record`, `record-absent`, `record-unparseable`, `gate-differs`, `workflow-slug-differs`, `reused-record-malformed`, `reused-fixture-without-allow-fixture`, `reused-source-recommendation`, `reused-source-case-variant`, `reused-receipt-absent`, `reused-receipt-null` | Each is rejected by a check that precedes the new ones. |
| `reuse` rows `manifest-bytes-changed`, `manifest-unreadable`, `reused-evidence-changed`, `reused-evidence-deleted` | The record passes both new checks and reaches the manifest check. |
| `does-not-satisfy-own-gate` | Each assertion is decided before the reuse loop. |
| `order` row `MANIFEST_STALE-before-REUSE_INVALID` | Its entry path `fixture-absent.json` breaks the name rule, but `MANIFEST_STALE` is returned before the reuse loop. |
| `UxApprovalRecord.Tests.ps1`, rows with `reuses` or `reuse` | `RECORD_MALFORMED` is returned before the reuse loop. |
| `UxResumption.Tests.ps1`, `UxGateState` suites, `UxWorkflow.Tests.ps1` | No fixture holds a `reuses[]` entry, and the exported surface is unchanged. |

## Test Selections

- **Pester selection (S-PES):** `tests/scripts/claude-lib/ux-workflow/`, `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1`, `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, through the launcher `pester` suite with `-TestPath`. Each run is one `Invoke-PoshQCParallelTest` over the selection.
- **pytest selection (S-PY):** `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and `test_push_down_codex_ux_workflow_virtual_directory.py` under `tests/scripts/dev_tools/`, through the launcher `pytest` suite. The third file is added to the command in the inputs because it alone compares the `resources/lib` copy with its source.
- **Jest:** no selected tests. No Jest test reads the changed module's content.

Tool routes and restrictions follow the `execution-environment` skill. A launcher exit 75 is recorded as a queue timeout and the same command is run again.

### Phase 0 — Static Baseline

- [x] [P0-T1] Capture the PowerShell static baseline in `FEATURE/evidence/remediation-baseline/static-powershell.<timestamp>.md`.
  - Steps: read-only PoshQC format check, PSScriptAnalyzer with the repository settings, and `Invoke-PoshQCLeakScan`, each repository-wide, before any edit.
  - Acceptance: the artifact holds `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the file count and finding count of each step.
- [x] [P0-T2] Record the cited test baselines in `FEATURE/evidence/remediation-baseline/test-baseline-citation.<timestamp>.md`, without running a suite.
  - Cited artifacts: `FEATURE/evidence/baseline/pester-baseline.2027-01-01T04-33.md`, `FEATURE/evidence/baseline/pytest-baseline.2027-01-01T04-35.md`, and `FEATURE/evidence/baseline/jest-extension-baseline.2027-01-01T04-38.md`.
  - Pre-cycle coverage of the changed module: the figure in `FEATURE/evidence/regression-testing/pass-after.remediation-F1.2027-01-01T08-02.md`, because the module did not exist at the Phase 0 baseline.
  - Acceptance: the artifact lists each path with its pass and fail counts, its repo-wide coverage, and the pre-cycle coverage of `.claude/lib/ux-workflow/UxApprovalRecord.psm1`.

### Phase 1 — Reuse Record Checks

This phase has no `[phase-gate]` task: a remediation cycle ends with one remediation gate, which is P2-T1.

- [x] [P1-T1] [expect-fail] Add the F9 tests to the `reuse` context of `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` and record the fail-before run.
  - Rejection rows in the existing table, each asserting `REUSE_INVALID` and a `Match` on its defect text. These nine fail before the fix:
    - `reused-approved-at-expiry`: `approved_at` equals `receipt.expires_at`.
    - `reused-approved-after-expiry`: `approved_at` is one second later than `receipt.expires_at`.
    - `reused-file-name-other-gate`: the G3 record and its manifest are in files named for G1, sequence 1.
    - `reused-file-name-sequence-zero`: the names carry G3 and sequence 0.
    - `reused-file-name-without-sequence`: the names carry G3 and no sequence.
    - `reused-file-name-case-variant`: the names carry `g3` and sequence 1.
    - `reused-file-name-leading-zero`: the names carry G3 and the sequence `01`.
    - `reused-file-name-with-prefix`: the names carry a text before G3, sequence 1.
    - `reused-file-name-with-suffix`: the record name has a second `.json` after G3, sequence 1.
  - Order row in the same table, which passes before and after the fix: `reused-receipt-absent-before-file-name` has the G1 file name and no receipt, and matches `no receipt reference`.
  - Separate test, which passes before and after the fix: `reused-approved-one-second-before-expiry-valid` approves one second before `receipt.expires_at`, passes a `Clock` override that throws, and asserts `Valid` true.
  - Two further tests, which pass before and after the fix and assert `Valid` true: `reused-file-name-two-digit-sequence-valid` uses G3 and sequence 10, and `reused-file-name-backslash-path-valid` uses the original names in a path separated by `\`.
  - Each file-name row adds the same record and manifest content under the new paths and points the entry at the new record path. It does not remove the original paths, because the in-memory table ignores key case. The entry and manifest are otherwise valid, so the file name is the only defect.
  - Evidence: `FEATURE/evidence/regression-testing/fail-before.remediation-F9.<timestamp>.md` with `ExpectedExitCode: 1`, and `FEATURE/evidence/other/task-check.remediation-F9.P1-T1.<timestamp>.md`.
  - Acceptance: format and analyzer checks of the test file report 0 findings; the S-PES run fails for exactly the nine named rows, each because the record was reported valid; every other test passes, including all existing rows.
- [x] [P1-T2] Add the two checks of `## Design` to `Get-UxReuseBindingDefect` in `.claude/lib/ux-workflow/UxApprovalRecord.psm1`, copy the module to both stored locations, and record the pass-after run.
  - Byte copies: `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` and `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1`.
  - The help of `Get-UxReuseBindingDefect` states both checks and keeps the statement that the referenced receipt is not looked up.
  - Existing tests: unchanged, as listed in `### Existing tests and fixtures`.
  - Evidence: `FEATURE/evidence/regression-testing/pass-after.remediation-F9.<timestamp>.md` and `FEATURE/evidence/other/task-check.remediation-F9.P1-T2.<timestamp>.md`. One S-PES run supplies both.
  - Acceptance: format and analyzer checks of the three module copies report 0 findings; the S-PES run has 0 failures and includes the thirteen tests of P1-T1; the S-PY run has 0 failures, which includes `test_ux_workflow_resources_match_claude_lib_sources`.

### Phase 2 — Remediation Gate and Self-Review

The orchestrator runs the full Pester suite after execution, so this phase has no full run.

- [x] [P2-T1] Run the remediation gate in phase-gate form and record it in `FEATURE/evidence/qa-gates/remediation-gate.F9.<timestamp>.md`.
  - Static stages, repository-wide: Python (Black check, Ruff, Pyright), TypeScript (Prettier check, ESLint, type check), and PowerShell (read-only PoshQC format check, PSScriptAnalyzer).
  - Contract checks: the Codex generator check, the quality-tier check, and `Invoke-PoshQCLeakScan`. The repository defines no dependency-boundary tool for these paths.
  - Unit stage: the union of the task selections, which is S-PES in coverage mode and S-PY. Jest records "no selected tests".
  - Coverage is read from `artifacts/pester/powershell-coverage.xml` only after a green S-PES run of this gate.
  - Any failure or file rewrite is fixed and the gate restarts from formatting.
  - Acceptance: in one clean pass every static and contract step reports 0 findings with no file rewritten, as shown by equal `git status --porcelain` output before and after the static stages; both unit runs have 0 failures; line coverage of `.claude/lib/ux-workflow/UxApprovalRecord.psm1` is at least 85% and not below the pre-cycle percentage recorded by P0-T2. The artifact lists the union, its selection rule, and each command with its exit code.
- [ ] [P2-T2] Check the UX-15 criterion in `FEATURE/user-story.md`, without a text change, after P2-T1 has passed.
  - Acceptance: the only change of this task to the file is the UX-15 checkbox from unchecked to checked; `spec.md` is unchanged.
- [ ] [P2-T3] Complete the self-review in `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`.
  - Templates are resolved only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. The artifact records the selectors, not the returned paths.
  - The checklists are walked against the branch diff from the merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`, including uncommitted files.
  - Required additional rows: `Superseded statements`, which covers the help of `UxApprovalRecord.psm1` and `UxApprovalRecordShape.psm1`, and `Multi-runtime edge values`.
  - The full Pester suite is recorded as orchestrator-owned and pending, not as passed.
  - Acceptance: each checklist item has one PASS, FAIL, or N/A row and no row is FAIL. A FAIL row is fixed and P2-T1 is run again before the file is rewritten.

## Requirement Test Inventory

- R-001 | Approval at the expiry instant is rejected | P1-T1, P1-T2 | TEST: `reused-approved-at-expiry`
- R-002 | Approval after the expiry is rejected | P1-T1, P1-T2 | TEST: `reused-approved-after-expiry`
- R-003 | Approval one second before the expiry is valid, and the clock is not read | P1-T1, P1-T2 | TEST: `reused-approved-one-second-before-expiry-valid`
- R-004 | A file name with another gate is rejected | P1-T1, P1-T2 | TEST: `reused-file-name-other-gate`
- R-005 | The sequence in the file name is a positive integer | P1-T1, P1-T2 | TEST: `reused-file-name-sequence-zero`
- R-006 | The file name has a sequence | P1-T1, P1-T2 | TEST: `reused-file-name-without-sequence`
- R-007 | The file name comparison is case-sensitive | P1-T1, P1-T2 | TEST: `reused-file-name-case-variant`
- R-008 | Existing comparisons run before the new checks and keep their messages | P1-T1, P1-T2 | TEST: `reused-receipt-absent-before-file-name` and the existing `reuse` rows
- R-009 | A conforming reuse entry stays valid | P1-T2 | TEST: `UxApprovalRecord.Binding.Tests.ps1`, `reuse` context, `valid`
- R-010 | The Claude bundle copy is byte-identical | P1-T2 | TEST: `UxWorkflow.Manifest.Tests.ps1`, `bundle` context, row of `UxApprovalRecord.psm1`
- R-011 | The `resources/lib` copy is byte-identical | P1-T2 | TEST: `test_ux_workflow_resources_match_claude_lib_sources`
- R-012 | Exported names and parameters are unchanged | P1-T2 | TEST: `UxWorkflow.Tests.ps1`, rows of `UxApprovalRecord` and `Test-UxApprovalRecord`
- R-013 | UX-15 is checked again without a text change | P2-T2 | NO-TEST: a checklist state in a Markdown record; the diff of `user-story.md` is the evidence
- PF-001 | The sequence has no leading zero | P1-T1, P1-T2 | TEST: `reused-file-name-leading-zero`
- PF-002 | The name rule applies from the start of the file name | P1-T1, P1-T2 | TEST: `reused-file-name-with-prefix`
- PF-003 | The name rule applies to the end of the file name | P1-T1, P1-T2 | TEST: `reused-file-name-with-suffix`
- PF-004 | A sequence of more than one digit is valid | P1-T1, P1-T2 | TEST: `reused-file-name-two-digit-sequence-valid`
- PF-005 | The file name is the last segment after `/` or `\` | P1-T1, P1-T2 | TEST: `reused-file-name-backslash-path-valid`

## Write Set

- `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` (modify)
- `.claude/lib/ux-workflow/UxApprovalRecord.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxApprovalRecord.psm1` (modify)
- `extensions/drm-harness/resources/lib/ux-workflow/UxApprovalRecord.psm1` (modify)
- `.dev/active/1326-ux-run-state-and-approval-manifest/user-story.md` (modify)
- `.dev/active/1326-ux-run-state-and-approval-manifest/remediation-plan.2027-01-01T08-08.md` (modify)
- `.dev/active/1326-ux-run-state-and-approval-manifest/evidence/**` (create)

## Pre-Mortem

- Review checklists: P2-T3 walks the three templates, and the table in `## Design` states which S3 checks a reused record gets, so a reviewer can compare it with the code.
- Coverage: each new branch has at least one rejection test, and P2-T1 reads the per-file figure from the green gate run and compares it with the pre-cycle percentage.
- Mirror parity: P1-T2 updates both byte copies in the same task; `UxWorkflow.Manifest.Tests.ps1` and `test_ux_workflow_resources_match_claude_lib_sources` compare them. No fact of the execution-environment brief changes, so no brief update is needed.
- File size: the module has about 200 lines and the test file about 260, and each grows by fewer than 50, so both stay below the guidance tier.
- Test isolation: tests use in-memory files and fixed times. Each gate pass has one `Invoke-PoshQCParallelTest` run over S-PES and one `pytest -n auto` run over S-PY, each run again only after a fix; Jest has no selected tests, and its normal parallel workers are not started.
- CI-only behavior: the file-name rule splits on both separators and is case-sensitive by operator, so it does not depend on the file system. Tests use forward-slash relative paths and no drive letters.
- Evidence: all artifacts are under the `evidence/` directories of FEATURE with a clock-read UTC stamp. The fail-before artifact declares `ExpectedExitCode: 1`, and no artifact records an absolute path.
