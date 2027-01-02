# docs-analyzers-leave-inputs-unsorted (Spec)

- **Issue:** #1377
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug
- **Research:** `research/2027-01-02T16-56-unsorted-inputs-research.md`

## Context

Six documentation analyzer modules and one UX handoff module sort a list of names but leave the list of items that belongs to it unsorted. No error is reported, so each item is paired with the wrong position and the output order depends on the input order.

- Environment: Debian, PowerShell 7; `main` at `8ae47115e`.
- Severity: Medium.

## Repro & Evidence

1. `$k = [string[]]@('c','a','b'); $i = [object[]]@('C','A','B')`
2. `[Array]::Sort($k, $i, [StringComparer]::Ordinal)`
3. Print both arrays.

- Expected: `a b c` and `A B C`.
- Actual: `a b c` and `C A B`. When both arrays have the same declared type, both are sorted.

## Scope & Non-Goals

In scope, the seven sites with the same root cause:

| Site | Sorted items |
|---|---|
| `.claude/lib/docs/DocsAnalyzerArchitecture.psm1:144` | Inputs by path |
| `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1:265` | Inputs by path |
| `.claude/lib/docs/DocsAnalyzerPythonApi.psm1:213` | Inputs by path |
| `.claude/lib/docs/DocsAnalyzerPythonCli.psm1:249` | Inputs by path |
| `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1:167` | Inputs by path |
| `.claude/lib/docs/DocsAnalyzerRegistry.psm1:373` (`Get-DocsOrdinalSortedRecord`) | Elements by `element_id`, diagnostics by `id` |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1:201` (`New-UxHandoffCitationList`) | Citation rows by gate and target |

Out of scope:

- A static check that refuses the two-array form.
- Merging the existing private stable sorts in other docs modules; they are correct.
- Migration of UX handoffs written before the fix.

## Root Cause Analysis

`[Array]::Sort` is called with `[string[]]` keys and `[object[]]` items. PowerShell probably selects a generic overload and passes a converted copy of the items, so the sort does not reach the original array. The result was confirmed by execution; the selected overload was not inspected.

Effect today, derived by reading:

- **Five input sorts:** the inventory command supplies sorted paths, so only direct callers see wrong output. For those callers the CLI and HTTP analyzers can also return different content, because they bind the first input in path order.
- **Registry:** `Invoke-DocsAnalyzer` can return elements and diagnostics out of order. The later snapshot sort hides this.
- **UX handoff:** written files can have citations out of order, for example when one gate has several boards out of ordinal order, or a board and a reused foundation.

## Decisions

| Decision | Reason |
|---|---|
| Fix seven sites, not only the six in the issue | `New-UxHandoffCitationList` has the same root cause, and its wrong order reaches written files. |
| Use one shared stable helper at the docs sites | The issue asks for a shared helper, and all six modules already import `DocsSurface.psm1`. A helper avoids repeating a non-obvious cast six times. |
| Use a local cast with a comment at the UX site | The UX library is also published to `.codex/lib/ux-workflow`, where the docs library is not installed. Equal UX keys carry equal content, so a stable sort is not needed. |
| No static check | The research found no other affected call, and each site gets a regression test. |
| Duplicate keys keep their input order at the docs sites | `Array.Sort` is not stable, so the result for equal keys would otherwise be undefined. |
| Accept `TARGET_EXISTS_DIFFERENT` for older UX handoffs | The refusal correctly reports that the existing file differs. Migration code would add complexity for a visible, recoverable case. |

## Proposed Fix

### Docs helper

Add and export `Get-DocsOrdinalSortedItem -Item <object[]> -Key <string[]>` in `.claude/lib/docs/DocsSurface.psm1`.

- It returns the items in ordinal key order. Items with equal keys keep their input order.
- It follows the `SortedDictionary` pattern of `Get-DocsScannerSortedItem` in `DocsScannerCommon.psm1` (key, LF, nine-digit index). Keys are paths and identifiers; keys with control characters are outside its contract.
- It accepts an empty collection for both parameters, null items, and empty-string keys, because the current sites accept them.
- It throws a specific error when the two counts differ.
- It returns an array for empty and one-item inputs, and does not change its inputs.

The five input sorts call the helper. `Get-DocsOrdinalSortedRecord` stays and delegates to it, so its callers do not change.

### UX site

In `New-UxHandoffCitationList`, use:

```powershell
[array]::Sort([array] $key, [array] $sorted, [System.Collections.IComparer] [System.StringComparer]::Ordinal)
```

A comment states that, without the casts, PowerShell leaves the items unsorted.

### Files to change

- Canonical: `DocsSurface.psm1`, the six docs analyzer modules, and `UxHandoffDocument.psm1`.
- Byte-identical copies: the same paths under `extensions/drm-harness/resources/claude-customizations/`, and `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1`.
- Tests: the files listed in Test Strategy.

No file is added to a pack, so no pack manifest or coverage configuration changes.

### Invariants

- Ordinal order is kept: uppercase sorts before lowercase, independent of culture.
- Inventory and reference command output does not change.
- The golden file `tests/fixtures/ux_electron_react_sidecar/expected/ux-sample-slice-1.md` does not change.

## Compatibility

For a UX manifest whose citation order was wrong, the fix changes `handoff-citations.json`, the "Approved Artifacts" lines, the order of the shared-foundation lines, and `UX Handoff Manifest SHA-256`. **A rerun over a handoff written before the fix can then end with `TARGET_EXISTS_DIFFERENT`.** This is accepted behavior. For all other manifests the output stays byte-identical.

The docs helper is a new export; no existing function signature changes.

## Constraints

- Every test file this fix changes stays under 60 seconds in a CI shard and at or under 500 lines. Full CI stays within 15 minutes.
- No test is added to the Pester files for the docs ledger commands (`DocsLedgerCommands*`) or the docs Python tokens (`DocsPythonTokens*`). `DocsInventoryProperties.Tests.ps1` is also not extended, because its recorded weight is 160439 ms.
- No existing test is weakened, removed, or skipped.
- Tests use in-memory inputs only.
- No criterion or test depends on a version string, because `main` may carry release 3.0.0 as the implementation base.

## Test Strategy

Each site gets a test that passes unsorted inputs and checks that each item stays with its key. **The test compares raw output.** The existing permutation tests sort the elements before they compare, which hides the defect.

| Test file under `tests/scripts/claude-lib/` | New cases |
|---|---|
| `docs/DocsSurface.Tests.ps1` | Items stay with keys; ordinal case order; duplicate keys keep input order; empty and one-item input; empty key; unequal counts throw. The file has 456 lines, so add at most 44. |
| `docs/DocsAnalyzerArchitecture.Tests.ps1` | Two small inputs in reverse path order |
| `docs/DocsAnalyzerConfigFiles.Tests.ps1` | Same |
| `docs/DocsAnalyzerPythonApi.Tests.ps1` | Same |
| `docs/DocsAnalyzerPythonCli.Tests.ps1` | Same, preferably with two handoffs, so that the first in path order is bound |
| `docs/DocsAnalyzerPythonHttp.Tests.ps1` | Same, preferably with two paths for one dotted module |
| `docs/DocsAnalyzerRegistry.Tests.ps1` | Two elements and two diagnostics returned in descending id order |
| `ux-workflow/UxHandoffDocument.Tests.ps1` | One gate with boards in descending order and a foundation; hash and approval stay with their target |

- Record a fail-before and a pass-after run for each site under `evidence/regression-testing/`.
- Also run `DocsInventory*`, `DocsScannerContract`, `DocsAnalyzerPythonNative*`, `UxImplementationHandoff.*`, and the UX acceptance tests.
- Run the Python and TypeScript mirror tests locally, because a PowerShell-only run does not execute them.

## Acceptance Criteria

- [ ] AC1: For each site in the scope table, a named test passes unsorted inputs and checks on raw output that the order is ordinal and each item stays with its key. `evidence/regression-testing/` shows each test failing before the fix and passing after it.
- [ ] AC2: Each docs site in the scope table calls `Get-DocsOrdinalSortedItem`. The UX site uses the `[array]` and `IComparer` casts with a comment that gives the reason. A search of `.claude/lib` finds no uncast two-array sort.
- [ ] AC3: Named tests in `DocsSurface.Tests.ps1` pass for ordinal case order, duplicate keys in input order, empty input, one-item input, an empty key, and unequal counts.
- [ ] AC4: The UX golden fixture test passes, and the branch diff changes no golden file, fixture, or pack manifest.
- [ ] AC5: The docs manifest, UX parity, and push-down resource tests pass, which shows that the mirror and bundle copies are byte-identical.
- [ ] AC6: The branch diff removes, skips, or weakens no existing test, and adds none to the `DocsLedgerCommands*` or `DocsPythonTokens*` test files.
- [ ] AC7: The final QA evidence shows one clean pass of formatting, linting, and tests, with line coverage of at least 85% and no coverage loss on changed lines.
- [ ] AC8: Every changed test file has at most 500 lines and takes less than 60 seconds in the CI shard results for the pull request head.
- [ ] AC9: The full CI run on the pull request head succeeds and takes at most 15 minutes.

## Risks & Mitigations

| Risk | Mitigation |
|---|---|
| A new test sorts its output or passes sorted inputs, and so proves nothing | The fail-before run in AC1 |
| The second UX copy under `resources/lib/ux-workflow/` is missed | Copy after the final format run, then run the parity tests |
| A test session uses an older `DocsSurface` module without the new export | Import with `-Force` and remove the modules in `AfterAll` |
| An existing test relies on the wrong order; the research found none, but by reading only | Run the regression selection above |

Rollback is a revert of the change; no stored data is migrated.

## Rollout & Follow-up

- The fix ships with the next release. Destination repositories receive it by push-down.
- The release note should state the `TARGET_EXISTS_DIFFERENT` case.
- Issue: https://github.com/drmoisan/drm-harness/issues/1377
