# Feature Audit: docs FINDINGS_LIMIT marker severity (#1230)

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1230-docs-findings-limit-envelope-schema`
**Base Branch:** `main`
**Head Branch:** `bug/docs-findings-limit-envelope-schema-1230`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `9aec8aca0c049a696bccdf256633b5d6cb268453`)
- **Head branch/commit:** `bug/docs-findings-limit-envelope-schema-1230` (commit `67e25c48b54a4a2193847880eadeccbdf01078b9`)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated at the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `evidence/` in the feature folder
  - Additional evidence: `artifacts/pester/pester-junit.xml`, `artifacts/pester/powershell-coverage.xml`
- **Feature folder used:** `.dev/active/1230-docs-findings-limit-envelope-schema`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** the full branch diff was reviewed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

1. `Get-DocsOrderedFinding` in `.claude/lib/docs/DocsFinding.psm1` appends a `FINDINGS_LIMIT` marker with severity `error` when any dropped finding has severity `error`, and severity `warning` otherwise, verified by new Pester tests in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` that cover a warning-and-info-only dropped set (including a kept `error`) and a set whose only `error` is dropped.
2. A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` asserts `Test-DocsFindingHasError(output) == Test-DocsFindingHasError(input)` across the bound for an input with no error, an input whose errors are all kept, and an input whose only error is dropped.
3. A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` asserts that `New-DocsCommandResult -ExitCode 0` with 101 distinct warning findings returns 101 findings, the last being a `warning` `FINDINGS_LIMIT` marker, and `ExitCode` 0.
4. A Pester test in `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` asserts that the envelope text of the exit-0, 101-warning result passed to `Test-DocsArtifactText -ArtifactKind 'docs-command-envelope'` returns no finding, and a second test asserts that an exit-1 result built from 150 findings with a dropped `error` has at most 101 findings, an `error` marker, and a schema-valid envelope.
5. Fail-before regression evidence is recorded under `.dev/active/1230-docs-findings-limit-envelope-schema/evidence/regression-testing/` with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`, showing that the new schema-level test fails on the unfixed tree with `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity` and passes after the fix.
6. A Pester test in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` pins the double-bound edge: `Get-DocsOrderedFinding` over an already bounded warning-only set that carries a `warning` `FINDINGS_LIMIT` marker yields no `error` finding; marker merging is not redesigned.
7. The existing test `bounds the findings at Limit and appends one FINDINGS_LIMIT error finding` in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` and the existing `Envelope schema mutations` case `exit_code 0 with an error finding` in `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` pass without modification.
8. The `.DESCRIPTION` of `Get-DocsOrderedFinding` states the conditional marker severity (`error` when a dropped finding is `error`, otherwise `warning`) and no longer states that an error finding is always appended.
9. `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1` is byte-identical to `.claude/lib/docs/DocsFinding.psm1`, verified by `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passing.
10. `docs-command-envelope.schema.json` and its bundle copy are unchanged, and `New-DocsCommandResult` passes the caller-supplied `ExitCode` through unchanged, verified by the branch diff.
11. Line coverage of `.claude/lib/docs/DocsFinding.psm1` is at or above 85% in `artifacts/pester/powershell-coverage.xml`, with both the `error` and the `warning` marker branches executed.
12. The Pester gate completes with no new failures relative to the Phase 0 baseline, and formatting and PSScriptAnalyzer stages pass in the same clean toolchain pass.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | Conditional marker severity | PASS | Diff lines 173 to 180 of `.claude/lib/docs/DocsFinding.psm1`; three marker tests in `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` | `git diff` | Includes the kept-error case. |
| 2 | Error preservation across the bound | PASS | `preserves Test-DocsFindingHasError across the bound`, 3 cases, passed | `parse of pester-junit.xml` | All three placements covered. |
| 3 | Exit-0 result of 101 warnings | PASS | `bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker`, passed | `parse of pester-junit.xml` | Asserts count, code, severity, exit code. |
| 4 | Schema-level envelope tests | PASS | Two tests in `Bounded command envelopes`, passed | `parse of pester-junit.xml` | The exit-1 test asserts all four conditions. |
| 5 | Fail-before and pass-after evidence | PASS | `evidence/regression-testing/fail-before.2026-12-31T21-33.md` and `evidence/regression-testing/pass-after.2026-12-31T22-12.md` | `file inspection` | All four required fields are present in both. |
| 6 | Double-bound edge pinned | PASS | `yields no error finding when an already bounded warning-only set is bounded again`, passed | `parse of pester-junit.xml` | No merging redesign in the diff. |
| 7 | Named existing tests unmodified and passing | PASS | Both named tests passed; the test diff removes no line | `git diff; parse of pester-junit.xml` | None. |
| 8 | Help text updated | PASS | `.DESCRIPTION` in the diff | `git diff` | None. |
| 9 | Bundle mirror byte-identical | PASS | `evidence/qa-gates/final-qc-push-down-contracts.2026-12-31T22-35.md`: 34 passed | `cmp (this review): identical` | None. |
| 10 | Schema and exit-code pass-through unchanged | PASS | Neither schema copy is in the diff; no hunk touches `New-DocsCommandResult`; `evidence/qa-gates/scope-check.2026-12-31T22-35.md` | `git diff --stat` | None. |
| 11 | Coverage with both severity branches | PASS | 91 of 91 lines; lines 175, 176, and 177 executed | `parse of powershell-coverage.xml` | `evidence/qa-gates/coverage-comparison.2026-12-31T22-35.md` |
| 12 | Clean gate, format, and analysis | PASS | `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md`: 0 failures against 1 in the baseline; `evidence/qa-gates/final-qc-pwsh-static.2026-12-31T22-12.md`: 0 differences, 0 findings | `parse of pester-junit.xml` | The baseline failure was environmental. |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 12 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm the CI green gate at the reviewed head, including the integration-lane file `DocsCompleteIntegration.Tests.ps1`.

---

## Acceptance Criteria Check-off

All 12 criteria were already checked in `spec.md`. The review confirmed each one, so no source-file change was made.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 12
- Checked off (delivered): 12
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 12 | 12 | 0 | Checkbox-backed |
