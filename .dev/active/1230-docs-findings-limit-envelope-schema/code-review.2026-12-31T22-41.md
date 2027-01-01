# Code Review: docs FINDINGS_LIMIT marker severity (#1230)

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1230-docs-findings-limit-envelope-schema`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `bug/docs-findings-limit-envelope-schema-1230` (`67e25c48b54a4a2193847880eadeccbdf01078b9`)
**Review Type:** Initial review

---

## Executive Summary

The change corrects a defect in which a docs command with more than 100 non-error findings returned exit code 0 together with an `error` marker, which its envelope schema prohibits. The correction is confined to `Get-DocsOrderedFinding`, is small, and reuses the existing error test.

**What changed:** the `FINDINGS_LIMIT` marker severity is derived from the dropped slice; the function help matches; the bundle mirror is identical; 13 test cases were added across two existing test files. Exit-code handling and the schema are unchanged.

**Top 3 risks:**
1. `surface-delta` and `validate-profile` exit codes change from failing to passing for warning-only sets above the limit. This is intended and is stated in `spec.md` and the PR body.
2. The two command-level corrections are verified through the shared function and not by a test of each command.
3. PowerShell CI jobs, including the integration-lane file, had not finished when this review was written.

**PR readiness recommendation:** **Go** — no blocking finding; the merge remains subject to the CI green gate.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.claude/lib/docs/DocsSurfaceDeltaCommands.psm1`, `.claude/lib/docs/DocsProfile.psm1` | lines 216; 179 and 183 | The corrected results of `surface-delta` and `validate-profile` above 100 warnings have no command-level test. | Optional: add one case per command in a later change. | Both callers apply `Test-DocsFindingHasError` to the bounded set, and the added invariant test covers that relation for all three error placements, so the risk is low. The spec does not require these tests. | Caller inspection; `tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1` |
| Info | `.dev/active/1230-docs-findings-limit-envelope-schema/spec.md` | header | The status still reads `Draft` although all criteria are delivered. | Optional: update when the item is closed. | Record accuracy only. | File inspection |

No Blocker, Major, Minor, or file-size Warning findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The dropped slice is evaluated before the list is reassigned, so `GetRange` reads the full ordered set. The start index and count, `$Limit` and `$total - $Limit`, are correct and non-empty inside the `Count -gt $Limit` branch.
- The result satisfies the invariant that bounding neither creates nor removes an error: a kept error stays in the output, and a dropped error is represented by the marker.
- For a set that already carries a marker, an inner `error` marker is either kept or counted as dropped, so the invariant also holds across repeated bounding.

#### API and safety notes

- Signature, `ValidateRange`, output type, exports, marker message, and next action are unchanged.
- The review listed the call sites under `.claude/lib/docs` with a text search and read the ones that derive a pass or fail result. Those that derive a pass or fail result from a bounded set gain the correct result; those that pass a limit equal to the finding count do not truncate practical sets.

#### Error handling and logging

- No new failure path. No suppression was added.

---

## Test Quality Audit

The tests fail for the stated reason on the unfixed tree and pass after the fix. Assertions cover position, code, severity, message, and next action of the marker.

### Reviewed test and QA artifacts

- `evidence/regression-testing/fail-before.2026-12-31T21-33.md` — 6 expected failures, including `DOCS_SCHEMA_VALUE_NOT_ALLOWED` at `/findings/100/severity`.
- `evidence/regression-testing/pass-after.2026-12-31T22-12.md` — the 6 tests pass; 3025 passed in the 111-file selection.
- `evidence/qa-gates/final-qc-pester.2026-12-31T22-34.md` — 34479 passed, 0 failed; reproduced from the JUnit report by this review.
- `evidence/qa-gates/coverage-comparison.2026-12-31T22-35.md` — 100.00% line coverage of the changed file; reproduced from the coverage report by this review.

### Quality assessment

- **Determinism:** in-memory inputs only.
- **Isolation:** one behavior per test.
- **Speed:** at most 0.620 s for a new test.
- **Diagnostics:** the schema test lists each returned code and pointer.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection |
| No unsafe subprocess or command construction | PASS | None present |
| Input validation at boundaries | PASS | `ValidateRange` retained and tested |
| Error handling remains explicit | PASS | A dropped error still produces an `error` marker |
| Configuration / path handling is safe | N/A | No path or configuration change |
| Bundle mirror identical | PASS | `cmp` and push-down contract tests |

---

## Research Log

No external research was required.

---

## Verdict

The change is correct, minimal, and adequately tested. It is ready for the normal PR flow. The two Info rows need no action before merge.
