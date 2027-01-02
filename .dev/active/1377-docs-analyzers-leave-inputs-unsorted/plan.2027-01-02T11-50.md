# docs-analyzers-leave-inputs-unsorted (Plan)

- **Issue:** #1377
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T11-50
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements:** `spec.md` (acceptance criteria AC1 to AC9)
- **Research:** `research/2027-01-02T16-56-unsorted-inputs-research.md`
- **Runtime tiers:** pester=CURRENT

## Approach

Seven two-array sorts order their keys but leave the items unsorted. The fix adds one exported stable helper, `Get-DocsOrdinalSortedItem`, for the six docs sites and a local cast for the UX site. Regression tests are written first and must fail. Only PowerShell files change, so PowerShell is the only language with a toolchain baseline and a coverage gate. The pytest and Jest files named below are mirror contract checks.

Terms and conventions:

- `<FEATURE>` is `.dev/active/1377-docs-analyzers-leave-inputs-unsorted`. Evidence names use the write-time `<timestamp>`.
- SCRATCH is `<session scratchpad>/issue-1377/`.
- "Bundle copy" means the same path under `extensions/drm-harness/resources/claude-customizations/`.
- Tool routes and launchers follow the `execution-environment` skill. Each task is followed by its task check.
- **Mirror contract set:** `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_ux_workflow_virtual_directory.py`, `test_ux_epic_pack_manifest_placement.py`, and `test_push_down_pack_manifest_dependency_closure.py` under `tests/scripts/dev_tools/`; `codex-agents-ux-workflow-directory.test.ts` and `codex-only-ux-install.test.ts` under `extensions/drm-harness/test/lib/push-down/`.
- **Regression set:** under `tests/scripts/claude-lib/docs/`, `Docs.Manifest`, `DocsInventory*`, `DocsScannerContract`, and `DocsAnalyzerPythonNative*`; under `tests/scripts/claude-lib/ux-workflow/`, `UxImplementationHandoff.*` and `Invoke-UxImplementationHandoff`; and every `UxAcceptance.*` file under `tests/scripts/ux-workflow/acceptance/` (all `.Tests.ps1`).
- **Interim parity:** from P2-T1 to P2-T4 the copies are older than the changed modules. The byte-identity cases of `Docs.Manifest.Tests.ps1` and `UxImplementationHandoff.Parity.Tests.ps1` therefore fail in those task checks. Record each such failure as expected; P2-T5 and P2-T6 require these cases to pass.

Existing tests and their disposition: no existing test changes. The five `property: ... output is byte-identical under permuted input order` cases, the `Invoke-DocsAnalyzer` cases, the `DocsInventory*` order cases, `citations sort ordinally by gate then target (fixture)`, and `UX-14 handoff output equals the golden fixture entry` are unaffected, because they sort before comparing, have at most one element, or receive sorted input. The regression set confirms this by execution.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the static PowerShell baseline (format check and PSScriptAnalyzer) before any edit. Acceptance: `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md` records each command, its exit code, the finding count, and whether the formatter changed a file, as observed from `git status --porcelain` before and after.
- [x] [P0-T2] Capture the `Phase 0 baseline` of `pester` with `Invoke-TestCadence.ps1 baseline`. The `ci-merge-base` result is the baseline; only a `local-fallback` result leads to one local full run, with the reason code recorded. Acceptance: `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md` records pass and fail counts, repo-wide line coverage, line coverage of the eight canonical production files in the Write Set, and `Duration seconds:`.

### Phase 1 — Regression Tests (fail first)

- [x] [P1-T1] [expect-fail] Add `Describe 'Get-DocsOrdinalSortedItem'` to `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` with the four cases in the context block. They cover ordinal case order with unchanged inputs; equal keys in input order; an empty collection, one item, a null item, and an empty key, each returned as an array; and unequal counts. The count case asserts the message prefix `DOCS_IDENTITY_INPUT_INVALID: Key`, so that a missing command cannot satisfy it. Acceptance: every new case fails because the function does not exist, and the file has at most 500 lines.
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `Describe 'Get-DocsOrdinalSortedItem'`
    - Test: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `keeps each item with its key in ordinal case order without changing its inputs`
    - Test: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `keeps the input order of items with equal keys`
    - Test: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `returns an array for <Case>`
    - Test: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `throws when the item and key counts differ`
- [ ] [P1-T2] [expect-fail] Add the case `returns elements in ordinal path order for inputs in reverse path order` to `tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1`, and `tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1`. Each case passes two small in-memory inputs in reverse path order and checks the path and declaration of each element in the raw `Elements` array, without sorting it. Acceptance: each case fails because the elements follow the input order.
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1` | `Describe 'Invoke-DocsAnalyzerPythonArchitecture'`
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1` | `Describe 'Invoke-DocsAnalyzerConfigFiles'`
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1` | `Describe 'Invoke-DocsAnalyzerPythonApi'`
    - Match: `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | `New-DocsCapturedInput`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1` | `returns elements in ordinal path order for inputs in reverse path order`
- [ ] [P1-T3] [expect-fail] Add one content case each to `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1` and `tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1`, with inputs in reverse path order. The CLI case has two callers that hand their subparsers to one registration function and checks that the first caller in path order is bound. The HTTP case has two paths with one dotted module (two source roots) and checks that the mount applies to the first path. Both also check the raw `Elements` order. Acceptance: both cases fail on the last-in-path-order result.
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1` | `Describe 'Invoke-DocsAnalyzerPythonCli'`
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1` | `Describe 'Invoke-DocsAnalyzerPythonHttp'`
    - Match: `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | `Set-DocsCliProvisionalBinding`
    - Match: `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | `Resolve-DocsHttpChild`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1` | `binds the first handoff in path order for inputs in reverse path order`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1` | `mounts the first path of a shared dotted module for inputs in reverse path order`
- [ ] [P1-T4] [expect-fail] Add the case `returns elements by element_id and diagnostics by id, each with its own fields` to `tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1`. Its `-AnalyzerFunction` returns two valid elements and two diagnostics in descending ordinal identifier order, and the case compares the raw `Elements` and `Diagnostics` arrays. Acceptance: the case reports no finding for the analyzer output and fails on the order.
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1` | `Describe 'Invoke-DocsAnalyzer'`
    - Match: `.claude/lib/docs/DocsSurface.psm1` | `New-DocsSurfaceElement`
    - Match: `.claude/lib/docs/DocsSurface.psm1` | `New-DocsDiagnostic`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1` | `returns elements by element_id and diagnostics by id, each with its own fields`
- [ ] [P1-T5] [expect-fail] Add `Context 'New-UxHandoffCitationList'` to `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1`. One gate has two Penpot boards in descending order and one reused foundation under `.dev/`. The case checks the raw `Row` order (foundation first, then the boards ascending), the hash and approval record path of each row, and the same target order in `Text`. Acceptance: the case fails on the row order.
  - Context:
    - Edit: `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` | `Context 'New-UxHandoffCitationList'`
    - Match: `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `New-UxHandoffCitationList`
    - Test: `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` | `sorts boards and a shared foundation with their own hash and approval`
- [ ] [P1-T6] [phase-gate] Run the phase gate (stages 1 to 6, unit stage over the union of the phase's test selections). The only accepted failures are the cases added in P1-T1 to P1-T5, each confirmed failing for the reason its task states. Acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` lists those failures by name, and `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md` records the same run with its non-zero exit code, `ExpectedExitCode:`, and one failing test name and failure message per site of the spec scope table.

### Phase 2 — Fix and Mirror

- [ ] [P2-T1] Add and export `Get-DocsOrdinalSortedItem -Item <object[]> -Key <string[]>` in `.claude/lib/docs/DocsSurface.psm1`, following the `SortedDictionary` pattern of `Get-DocsScannerSortedItem`. It accepts empty collections for both parameters, null items, and empty keys; throws `DOCS_IDENTITY_INPUT_INVALID: Key` with both counts when they differ; always returns an array; and leaves its inputs unchanged. The help text states that keys with control characters are outside the contract. Acceptance: the P1-T1 cases pass, and the module has at most 500 lines.
  - Context:
    - Edit: `.claude/lib/docs/DocsSurface.psm1` | `Get-DocsOrdinalSortedItem`
    - Edit: `.claude/lib/docs/DocsSurface.psm1` | `Export-ModuleMember`
    - Match: `.claude/lib/docs/DocsScannerCommon.psm1` | `Get-DocsScannerSortedItem`
    - Test: `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` | `Describe 'Get-DocsOrdinalSortedItem'`
- [ ] [P2-T2] Replace the two-array sort of the captured inputs with a call of `Get-DocsOrdinalSortedItem`, keyed by `path`, in `.claude/lib/docs/DocsAnalyzerArchitecture.psm1`, `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1`, `.claude/lib/docs/DocsAnalyzerPythonApi.psm1`, `.claude/lib/docs/DocsAnalyzerPythonCli.psm1`, and `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1`. Acceptance: the P1-T2 and P1-T3 cases and every existing case of the five test files pass.
  - Context:
    - Edit: `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` | `Invoke-DocsAnalyzerPythonArchitecture`
    - Edit: `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` | `Invoke-DocsAnalyzerConfigFiles`
    - Edit: `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` | `Invoke-DocsAnalyzerPythonApi`
    - Edit: `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | `Invoke-DocsAnalyzerPythonCli`
    - Edit: `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | `Invoke-DocsAnalyzerPythonHttp`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1` | `binds the first handoff in path order for inputs in reverse path order`
- [ ] [P2-T3] Make `Get-DocsOrdinalSortedRecord` in `.claude/lib/docs/DocsAnalyzerRegistry.psm1` delegate to `Get-DocsOrdinalSortedItem`; its parameters and its two call sites stay unchanged. Acceptance: the P1-T4 case and every existing case of `DocsAnalyzerRegistry.Tests.ps1` pass.
  - Context:
    - Edit: `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | `Get-DocsOrdinalSortedRecord`
    - Match: `.claude/lib/docs/DocsSurface.psm1` | `Get-DocsOrdinalSortedItem`
    - Test: `tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1` | `returns elements by element_id and diagnostics by id, each with its own fields`
- [ ] [P2-T4] Cast both arrays to `[array]` and the comparer to `[System.Collections.IComparer]` in the sort of `New-UxHandoffCitationList` in `.claude/lib/ux-workflow/UxHandoffDocument.psm1`, as the spec section "UX site" states, with a comment that without the casts PowerShell leaves the items unsorted. Acceptance: the P1-T5 case and the golden case `UX-14 handoff output equals the golden fixture entry` pass.
  - Context:
    - Edit: `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `New-UxHandoffCitationList`
    - Test: `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` | `sorts boards and a shared foundation with their own hash and approval`
    - Test: `tests/scripts/ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1` | `UX-14 handoff output equals the golden fixture entry`
- [ ] [P2-T5] Copy the eight formatted canonical modules to their nine copies: the eight bundle copies and `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1`. Acceptance: the SHA-256 of each copy equals that of its source, and `Docs.Manifest.Tests.ps1`, `UxImplementationHandoff.Parity.Tests.ps1`, and the mirror contract set pass.
  - Context:
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSurface.psm1` | `Get-DocsOrdinalSortedItem`
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1` | `Get-DocsOrdinalSortedRecord`
    - Edit: `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1` | `New-UxHandoffCitationList`
    - Test: `tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1` | `ships byte-identical bundled counterparts`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py` | `test_ux_workflow_resources_match_claude_lib_sources`
- [ ] [P2-T6] [phase-gate] Run the phase gate (stages 1 to 6, unit stage over the union of the phase's test selections plus the eight changed test files, the regression set, and the mirror contract set). If the formatter changes a canonical module, copy it again and restart the gate. Acceptance: zero failures; `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md` records the union; and `<FEATURE>/evidence/regression-testing/pass-after.<timestamp>.md` shows each test named in the fail-before artifact passing.

### Phase 3 — Final QA and Handoff

- [ ] [P3-T1] Run the PowerShell format and lint stages over the repository. Any failure or rewrite restarts the loop at this task, after the nine copies are refreshed. Acceptance: `<FEATURE>/evidence/qa-gates/final-qc-static.powershell.<timestamp>.md` records each command, its exit code, zero analyzer findings, and no file change in `git status --porcelain` across the format run.
- [ ] [P3-T2] Run the full Pester suite once with coverage through the launcher. Acceptance: `<FEATURE>/evidence/qa-gates/final-qc-pester.<timestamp>.md` records zero failures, pass count, repo-wide and per-file line coverage, and the fields `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, and `Duration seconds:`.
- [ ] [P3-T3] Compare coverage of the eight canonical modules with the thresholds and, for a local baseline only, with the `Phase 0 baseline`; for a CI baseline, state that S9 compares CI with CI. Acceptance: `<FEATURE>/evidence/qa-gates/coverage-delta.<timestamp>.md` records baseline, post-change, and changed-line coverage per file; each file has line coverage of at least 85%, and every changed executable line is covered.
- [ ] [P3-T4] Verify parity, scope, and size on the final tree. Acceptance: `<FEATURE>/evidence/qa-gates/scope-and-parity.<timestamp>.md` shows that:
  - the mirror contract set passes;
  - a case-insensitive search of `.claude/lib` with the regular expression `Sort\(\$\w+, *\$` finds no match, and each of the six docs modules calls `Get-DocsOrdinalSortedItem`;
  - `git diff --name-status origin/main...HEAD` together with `git status --porcelain` lists only Write Set and `<FEATURE>` paths, so no golden file, fixture, pack manifest, `DocsLedgerCommands*`, or `DocsPythonTokens*` file changes;
  - the diff of the eight test files against the merge base removes no existing case or assertion and adds no skip;
  - each changed test file has at most 500 lines and a local JUnit time below 60 seconds.
- [ ] [P3-T5] Update `.dev/active/1377-docs-analyzers-leave-inputs-unsorted/spec.md`: check AC1 to AC7, each only when its evidence exists. AC8 and AC9 stay unchecked until S9, because they need the CI results of the pull request head. Acceptance: the state of each checkbox agrees with the evidence on disk.
- [ ] [P3-T6] Write the self-review. Resolve the `template`, `code-review-template`, and `feature-audit-template` selectors through `resolve_policy_audit_template_asset`, and walk them against the branch diff from the merge base. Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has one PASS, FAIL, or N/A row per checklist item, including "Superseded statements" and "Multi-runtime edge values", and no FAIL row remains. It states the `TARGET_EXISTS_DIFFERENT` effect on older UX handoffs for the pull request text and release note.

## Requirement Test Inventory

- R-001 | Architecture site returns elements in path order, each with its own fields | P1-T2, P2-T2 | TEST: `DocsAnalyzerArchitecture.Tests.ps1` returns elements in ordinal path order for inputs in reverse path order
- R-002 | Config files site returns elements in path order, each with its own fields | P1-T2, P2-T2 | TEST: `DocsAnalyzerConfigFiles.Tests.ps1` returns elements in ordinal path order for inputs in reverse path order
- R-003 | Python API site returns elements in path order, each with its own fields | P1-T2, P2-T2 | TEST: `DocsAnalyzerPythonApi.Tests.ps1` returns elements in ordinal path order for inputs in reverse path order
- R-004 | CLI site binds the first handoff in path order | P1-T3, P2-T2 | TEST: binds the first handoff in path order for inputs in reverse path order
- R-005 | HTTP site uses the first path of a shared dotted module | P1-T3, P2-T2 | TEST: mounts the first path of a shared dotted module for inputs in reverse path order
- R-006 | Registry returns elements by element_id and diagnostics by id | P1-T4, P2-T3 | TEST: returns elements by element_id and diagnostics by id, each with its own fields
- R-007 | UX citation rows are in gate and target order with their own hash and approval | P1-T5, P2-T4 | TEST: sorts boards and a shared foundation with their own hash and approval
- R-008 | Helper uses ordinal case order, keeps items with keys, and does not change its inputs | P1-T1, P2-T1 | TEST: keeps each item with its key in ordinal case order without changing its inputs
- R-009 | Helper keeps the input order of equal keys | P1-T1, P2-T1 | TEST: keeps the input order of items with equal keys
- R-010 | Helper returns an array for empty input, one item, a null item, and an empty key | P1-T1, P2-T1 | TEST: returns an array for <Case>, one row per input
- R-011 | Helper throws a specific error for unequal counts | P1-T1, P2-T1 | TEST: throws when the item and key counts differ
- R-012 | Inventory command output does not change | P2-T6 | TEST: `DocsInventorySnapshot.Tests.ps1` byte-identical under permuted inputs and analyzer outputs
- R-013 | UX golden file does not change | P2-T4, P2-T6 | TEST: UX-14 handoff output equals the golden fixture entry
- R-014 | Docs bundle copies are byte-identical | P2-T5 | TEST: ships byte-identical bundled counterparts
- R-015 | UX copies are byte-identical in both resource locations | P2-T5 | TEST: writer file <Case> is byte-identical in each copy, and test_ux_workflow_resources_match_claude_lib_sources
- R-016 | UX site carries a comment that gives the reason for the casts | P2-T4, P3-T4 | NO-TEST: a comment has no run-time effect; the self-review checks it
- R-017 | Changed test files stay under 60 seconds in CI and full CI stays within 15 minutes | P3-T4 | NO-TEST: only the CI run of the pull request head shows these times; S9 verifies them
- PF-001 | Reference command output does not depend on element order | P3-T2 | TEST: `DocsReferenceIntegration.Tests.ps1` gives identical written page texts and envelope bytes across two runs and a shuffled element order
- PF-002 | Each docs site calls the helper and no uncast two-array sort remains | P2-T2, P2-T3, P3-T4 | NO-TEST: this is a property of the source text; the search in P3-T4 shows it, and R-001 to R-006 test the behavior

## Pre-Mortem

- Review checklists: a reviewer may ask why UX does not use the helper and why there is no static check. The spec section "Decisions" gives both reasons, and P3-T6 records the effect on older UX handoffs.
- Coverage: the eight canonical modules are already measured. The P1 cases execute the helper loop, its error branch, and each changed call; P3-T3 checks every changed line.
- Mirror parity: nine copies are easy to leave stale, most of all the one under `resources/lib/ux-workflow/`. P2-T5 copies after formatting, and P3-T1 refreshes the copies after any rewrite. The execution-environment brief states no fact that this change alters, so no brief task is needed.
- File size: `DocsSurface.psm1` and `DocsSurface.Tests.ps1` are near 500 lines. P1-T1 and P2-T1 set that limit, and P3-T4 checks the tests again.
- Test isolation: a stale `DocsSurface` module without the new export could stay loaded. New cases use the existing `-Force` imports and `AfterAll` removal, with in-memory inputs only. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run of the mirror files, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: shard times differ from local times, so new cases use two or three small inputs and never the shared corpus. `DocsInventoryProperties.Tests.ps1` is run but not extended. AC8 and AC9 wait for S9. Nothing depends on a version string.
- Evidence: a case that sorts its output or passes sorted input would pass before the fix. P1-T6 requires each case to fail for its stated reason, and P2-T6 shows the same names passing.

## Write Set

<!-- Feature-folder writes (evidence and the spec.md check-off) are covered by the item's feature-folder glob. -->
- `.claude/lib/docs/DocsSurface.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` (modify)
- `.claude/lib/docs/DocsAnalyzerRegistry.psm1` (modify)
- `.claude/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSurface.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerArchitecture.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonApi.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonCli.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1` (modify)
- `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` (modify)
