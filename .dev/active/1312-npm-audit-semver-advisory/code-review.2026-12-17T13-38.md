# Code Review: npm audit semver advisory (#1312)

**Review Date:** 2026-12-17
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1312-npm-audit-semver-advisory`
**Base Branch:** `main`
**Head Branch:** `bug/npm-audit-semver-advisory-1312` (`d0dc18aab9d8413f63ea9aa3263e6ad371df9725`)
**Review Type:** Initial review

---

## Executive Summary

The branch refreshes `semver` to 6.3.2 and 7.8.6 in `package-lock.json` and `extensions/drm-harness/package-lock.json`, empties the exception list in `config/npm-audit-exceptions.json`, and updates the pinning test `NAG-EXC-COMMITTED-FILE`. The remaining diff is feature-folder documentation and evidence. The reviewer inspected the full lockfile and config diffs and parsed both lockfiles.

**What changed:**
Five `semver` lockfile entries in the extension lockfile (the sixth was already 7.8.6) and three in the root lockfile change only in `version`, `resolved`, and `integrity`. The exception file keeps `version` 1 with an empty array. The test asserts a valid file with zero entries.

**Top 3 risks:**
1. The `npm ci` and gate results are recorded evidence, not reviewer re-runs; CI on the pull request confirms them.
2. The integrity hashes were not independently re-fetched; they were produced by npm 11 per the evidence.
3. Removing the exception relies on GHSA-fc5q-39xc-vjpf being withdrawn; the gate passing with an empty list at all three manifests supports this.

**PR readiness recommendation:** **Go** — no defect found; the change is minimal and matches the acceptance criteria.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `package-lock.json`, `extensions/drm-harness/package-lock.json` | semver entries | Only `version`, `resolved`, `integrity` lines change; no other package entry changes | None | Satisfies the scope limit of the first criterion | `git diff` filter of changed lines excluding those three keys returned nothing |
| Info | `tests/scripts/ci/NpmAuditGate.Tests.ps1` | `NAG-EXC-COMMITTED-FILE` | Test narrowed to zero entries; keeps `-Because` diagnostics | None | Matches the empty exception file | Diff lines 78-88 |

No Blockers or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The test change is a deletion of entry-specific assertions plus one count assertion; no new branch is introduced.

#### API and safety notes

- No production PowerShell changed; `NpmAuditGate.psm1` remains free of clock and file cmdlets as the neighboring test requires.

#### Error handling and logging

- Validation failures still surface through `$result.ErrorDetail`.

---

## Test Quality Audit

The full Pester run (34447 tests, 0 failed) and the three gate runs are recorded with EXIT_CODE 0.

### Reviewed test and QA artifacts

- `tests/scripts/ci/NpmAuditGate.Tests.ps1` — verifies the committed exception file.
- `evidence/regression-testing/fail-before-root.2026-12-17T18-19.md` and `fail-before-extension.2026-12-17T18-19.md` — fail-before on GHSA-rfgr-cjwv-66j6.
- `evidence/qa-gates/coverage-delta.2026-12-17T18-36.md` — 0.00 coverage delta.

### Quality assessment prompts

- **Determinism:** The test reads a committed file; no clock or network.
- **Isolation:** One behavior per test.
- **Speed:** Negligible.
- **Diagnostics:** `-Because` carries the validator detail.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff contains registry URLs and integrity hashes only |
| No unsafe subprocess or command construction | N/A | No executable code changed |
| Input validation at boundaries | ✅ PASS | Exception file validated by `ConvertFrom-NpmAuditException` |
| Error handling remains explicit | ✅ PASS | Unchanged |
| Configuration / path handling is safe | ✅ PASS | Test uses `$PSScriptRoot`-relative path as before |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for normal PR flow, subject to the orchestrator's CI green gate. The verdict is consistent with the Findings Table.
