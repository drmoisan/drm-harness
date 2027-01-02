# Code Review: Docs analyzers leave inputs unsorted (#1377)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1377-docs-analyzers-leave-inputs-unsorted`
**Base Branch:** `main` (merge base `9d5094026173c950e95c466cda154b52f3f3aa17`)
**Head Branch:** `bug/docs-analyzers-leave-inputs-unsorted-1377` (`018dbcf1a0831eff95049b6e1a048acc3d629b1a`)
**Review Type:** Initial review

---

## Executive Summary

**What changed:**
Seven sorts ordered their keys but left the items unsorted. Six docs modules now call the new stable helper `Get-DocsOrdinalSortedItem`, and the UX handoff module casts the arguments of its sort. Nine copies, eight test files, and the changelog follow.

**Top 3 risks:**
1. A rerun over an older UX handoff can end with `TARGET_EXISTS_DIFFERENT`. The spec accepts this, and the changelog explains it.
2. CI was still running at the time of this review, so the CI times (AC8, AC9) and the integration lane are not verified.
3. The same uncast sort could be written again. The spec decides against a static check; the help text of the helper and the UX comment warn about it.

**PR readiness recommendation:** **Go**, when CI is green. No finding stops the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/docs/DocsSurface.psm1` | `Get-DocsOrdinalSortedItem`, count check | CR-1: `[AllowNull()]` is necessary for null items, but it also lets `-Item $null` through. Strict mode then fails with "The property 'Count' cannot be found on this object" instead of a `DOCS_IDENTITY_INPUT_INVALID` message. | Optional: read both counts through `@(...)` or refuse null with the specific message. Do this in a later change of the module. | The policy asks for specific errors. No caller is affected: all six pass an array built with `@(...)`. | Reviewer call of the helper with `-Item $null -Key @()` |
| Info | `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | whole file | CR-2: the file has 496 lines, four below the limit of 500 that AC8 sets for this item. | Split the file when more cases are needed. | 500 is the guidance tier, so no gate applies. | Reviewer line count |
| Info | `extensions/drm-harness/CHANGELOG.md` | `### Fixed`, entry for #1377 | CR-3: the entry does not name the order of the shared-foundation lines, which the spec lists as a further change of the potential entry. | Optional: add the words in the release note. | The recovery steps are correct without them, because the refusal names the file. | `spec.md`, section Compatibility |
| Info | `tests/scripts/claude-lib/docs/DocsAnalyzer*.Tests.ps1` | cases "output is byte-identical under permuted input order" | CR-4: these existing cases still sort the elements before they compare, so they cannot detect an order defect. | No action. The new raw-order cases cover the order. | The spec records this; no existing test had to change. | `spec.md`, section Test Strategy |

No file-size Warning: the largest changed covered file has 496 logical lines.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The helper is a pure function with one guard and one loop. It uses the key, a line feed, and a nine-digit index in an ordinal `SortedDictionary`, as `Get-DocsScannerSortedItem` does.
- `Get-DocsOrdinalSortedRecord` keeps its signature and delegates, so its callers do not change.
- All six modules already imported `DocsSurface.psm1`. No dependency was added.

#### API and safety notes

- The reviewer compared the helper with the LINQ `OrderBy` stable sort over 300 generated inputs with up to 11 items, duplicate keys, and printable ASCII keys. There was no difference. A key that is a prefix of another key sorts first, as in an ordinal sort.
- Keys with control characters are outside the documented contract. Paths and identifiers do not contain them.
- The return form `, [object[]]@(...)` keeps the array type for empty and one-item results, and the registry function wraps the call again for its own callers.
- At the UX site, `[array] $sorted` keeps the reference to the original array, so the sort reaches the object that `citations` and `Row` use. The new test shows this on both outputs.

#### Error handling and logging

- Unequal counts throw a message with both counts. CR-1 is the only gap.

### Parity

The SHA-256 of the eight canonical modules equals that of the eight bundle copies and of `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1`.

### Python, TypeScript, and C# implementation audit

Not applicable. No such file changed.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/regression-testing/fail-before.2027-01-02T18-02.md`: 14 expected failures, with one message per site that shows the wrong order.
- `evidence/regression-testing/pass-after.2027-01-02T18-14.md`: the same 14 tests pass.
- `evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md` and the JUnit file: 46440 tests, 0 failures, 13 skipped.

### Quality assessment prompts

- **Determinism:** fixed inputs. The registry case reverses its records by comparing their identifiers, so it does not depend on the hash values.
- **Isolation:** in-memory inputs only.
- **Speed:** each changed file took less than 5 s locally.
- **Diagnostics:** the cases join the path and the declaration, or the hash and the approval, so a failure shows an item that lost its key.

The CLI and HTTP cases check content as well as order: the first caller in path order is bound, and the first module path is mounted.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection; leak scan with 0 failures |
| No unsafe command construction | N/A | The diff starts no process |
| Input validation at boundaries | ✅ PASS | Count check in the helper; see CR-1 |
| Error handling remains explicit | ✅ PASS | No catch-all was added |
| No remaining uncast two-array sort | ✅ PASS | Reviewer search of the customization, script, and resource folders |

---

## Research Log

No external research was required.

---

## Verdict

The fix matches the spec, each site has a test that failed before the change, and all copies are identical. Verdict: PASS. The merge still needs green CI on this head.
