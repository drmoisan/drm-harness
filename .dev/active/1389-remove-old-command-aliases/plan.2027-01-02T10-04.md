# remove-old-command-aliases - Plan

- **Issue:** #1389
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Requirements:** [spec.md](spec.md), [user-story.md](user-story.md); background: [research](research/2027-01-02-old-name-removal-research.md)
- **Runtime tiers:** jest-extension=CURRENT

`EXT` means `extensions/drm-harness`. `<FEATURE>` means `.dev/active/1389-remove-old-command-aliases`. Tool routes follow the `execution-environment` skill. Every command evidence file carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

Both phase gates run inline, because concurrent gates bring no benefit at this size. The extension has no architecture-boundary tool and no separate contract tool. Each gate records this for stages 4 and 6.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline

- [x] [P0-T1] Record the static baseline of `extensions/drm-harness`: Prettier in check mode over the globs of the `format` script, the `lint` script, and the `typecheck` script, which also runs `typecheck:test`.
  - Acceptance: `<FEATURE>/evidence/baseline/static-typescript.<timestamp>.md` holds each command with its exit code and finding count.
- [x] [P0-T2] Run the `jest-extension` suite of `extensions/drm-harness` once locally with coverage, before any source change. A local run is required because `Invoke-TestCadence.ps1 baseline` reported `local-fallback` with reasons `CI_BASELINE_UNAVAILABLE` and `BASELINE_ARTIFACT_MISSING`.
  - Acceptance: `<FEATURE>/evidence/baseline/jest-extension.<timestamp>.md` holds the reason codes, pass and fail counts, `Duration seconds:`, and the line and branch coverage for the whole suite and for `EXT/src/extension.ts`, `EXT/src/legacy-identity/legacy-identity-map.ts`, and `EXT/src/legacy-identity/legacy-identity-activation.ts`. It also holds the uncovered line and branch counts of the suite and of these files.

### Phase 1 — Remove the aliases

- [x] [P1-T1] [expect-fail] Create `EXT/test/legacy-identity/registered-command-ids.test.ts` and run it against the unchanged production code.
  - Context:
    - Edit: `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` | `registers exactly the contributed command ids with the previous extension absent`
    - Match: `extensions/drm-harness/test/extension-test-harness.ts` | `setLegacyExtensionInstalled`
    - Match: `extensions/drm-harness/test/extension-test-harness.ts` | `activateExtension`
    - Match: `extensions/drm-harness/test/extension-test-harness.ts` | `commandHandlers`
    - Match: `extensions/drm-harness/package.json` | `contributes.commands`
    - Test: `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` | `registers exactly the contributed command ids with the previous extension installed`
  - Two tests: `registers exactly the contributed command ids with the previous extension absent` and the same name ending in `installed`. Each sets `setLegacyExtensionInstalled`, activates through `activateExtension`, and reads the keys of `commandHandlers`.
  - Each test asserts first that no id starts with the literal `drmCopilotExtension.`, and then that the sorted ids equal the sorted `contributes.commands` ids of `EXT/package.json`. The manifest list must not be empty.
  - `resetExtensionHarnessState` runs in `beforeEach`. The manifest is read through `jest.requireActual("node:fs")`, because the harness mocks `node:fs`.
  - Acceptance: the `absent` test fails on the prefix assertion and the `installed` test passes. `<FEATURE>/evidence/regression-testing/registered-command-ids-fail-before.<timestamp>.md` records this with `ExpectedExitCode: 1`. If the `installed` test fails on the id comparison, stop and report a separate defect.
- [x] [P1-T2] Remove the command aliases from `EXT/src/`, the coverage entry, and `EXT/test/` in one change, so that the tree compiles.
  - Context:
    - Edit: `extensions/drm-harness/src/legacy-identity/command-aliases.ts` | `registerLegacyCommandAliases`
    - Edit: `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | `LEGACY_COMMAND_IDS`
    - Edit: `extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts` | `activateLegacyIdentity`
    - Edit: `extensions/drm-harness/src/extension.ts` | `activate`
    - Match: `extensions/drm-harness/src/legacy-identity/settings-migration.ts` | `runSettingsMigration`
    - Test: `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` | `registers exactly the contributed command ids with the previous extension absent`
  - `EXT/src/legacy-identity/command-aliases.ts` and `EXT/test/legacy-identity/command-aliases.test.ts`: delete.
  - `EXT/jest.legacy-identity-coverage.json`: delete the `command-aliases.ts` entry.
  - `EXT/src/legacy-identity/legacy-identity-map.ts`: delete `LEGACY_COMMAND_SUFFIXES`, `LEGACY_COMMAND_IDS`, and `LEGACY_EXTENSION_ID`. Keep the other exports with their names and values. Update the comments.
  - `EXT/src/legacy-identity/legacy-identity-activation.ts`: remove the registrar import and call, the host members `extensions`, `commands`, and `window`, the type parameter `TDisposable`, and the interface `LegacyIdentityActivation`. `activateLegacyIdentity` returns the migration `Promise<void>` and is not `async`. Update the comments.
  - `EXT/src/extension.ts`: in `activate`, use one `void activateLegacyIdentity({...})` call, remove the disposables spread, and update the comment.
  - `EXT/test/legacy-identity/activation-test-doubles.ts`: add the constant `PREVIOUS_EXTENSION_ID` with the old extension id. `EXT/test/extension-test-harness.ts` imports it instead of the deleted export.
  - `EXT/test/legacy-identity/legacy-identity-activation.test.ts`: delete the alias-disposable test and the removed host members. Keep the two migration tests, renamed for the marker each one checks, because the installed and absent split has no effect here now. Add `throws synchronously when getConfiguration throws`.
  - `EXT/test/legacy-identity/legacy-identity-map.test.ts`: delete `alias suffix set equals the contributes.commands suffix set`, limit `every pair maps the same suffix` to settings, and remove the extension id from `legacy identifiers equal the pre-rename values`. The other four tests stay.
  - `EXT/test/extension.legacy-identity-wiring.test.ts`: delete the disposables test and let the mock return the pending promise. The other three tests stay.
  - `EXT/test/extension.test.ts`: delete the two `activates with the legacy extension` tests, which P1-T1 replaces, and the imports this leaves unused. `appendLineMock` stays in use.
  - Unaffected: `settings-migration.test.ts`, `settings-migration-plan.test.ts`, `guard-marker.test.ts`, `legacy-identity-coverage.test.ts`, and the other tests that import the doubles or the harness.
  - Acceptance: both tests of P1-T1 pass, and so do the unaffected tests outside the integration lane. The type check, including `typecheck:test`, passes. A search of `EXT/src` and `EXT/test` finds none of the three deleted export names and no `command-aliases`. A case-insensitive search for "alias" in `EXT/src/legacy-identity/` and `EXT/src/extension.ts` finds nothing.
- [x] [P1-T3] Add the test `reports an old command id with the new command prefix token` to the describe block `scanLegacyNames items` in `EXT/test/lib/push-down-integration/integration-legacy-names.test.ts`.
  - Context:
    - Edit: `extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts` | `scanLegacyNames items`
    - Match: `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts` | `scanLegacyNames`
    - Match: `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` | `toLegacyName`
    - Test: `extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts` | `reports an old command id with the new command prefix token`
  - It scans a `.claude/settings.local.json` fixture that holds `toLegacyName("drmHarnessExtension.runPoshQCSuite")`. It expects one item whose `old_token` is `toLegacyName("drmHarnessExtension")` and whose `new_token` is `drmHarnessExtension`. The file holds no old-name literal. No production change is needed.
  - Acceptance: the test passes.
- [x] [P1-T4] [phase-gate] Run the Phase 1 gate for `extensions/drm-harness` inline per `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill.
  - Unit stage: the changed test files of this phase, plus every `EXT/test` file that imports or names a changed module, the harness, or the doubles. Files of the integration lane, such as `*.integration.test.ts`, are left out because they run in CI only.
  - Acceptance: one clean pass with no failing test, recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.

### Phase 2 — README, changelog, and remaining names

- [ ] [P2-T1] Replace the README section `Deprecated command ids` with `Removed command ids` in `EXT/README.md`, and update `EXT/test/legacy-identity/readme-deprecation-note.test.ts` with it.
  - Context:
    - Edit: `extensions/drm-harness/README.md` | `Removed command ids`
    - Edit: `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` | `SECTION_HEADING`
    - Match: `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | `LEGACY_COMMAND_PREFIX`
    - Test: `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` | `readme states the removal in 3.0.0 and shows the old and new example ids`
  - The section has the content that `### README` of the spec requires, with `runPoshQCSuite` as the old and new example. Each line with the old prefix also contains "deprecated", including the line in the code block.
  - Tests: change `SECTION_HEADING` and the test and header text that names the old heading. Replace `readme states removal in the next release` with `readme states the removal in 3.0.0 and shows the old and new example ids`. Build both example ids from `LEGACY_COMMAND_PREFIX` and `CURRENT_COMMAND_PREFIX`. Add `readme tells users how to update keybindings, tasks, and scripts`, which checks those three words and `Preferences: Open Keyboard Shortcuts (JSON)`. Add `readme states the keybindings limit and the settings copy`, which checks that the section contains `keybindings file` and `copied once`. Delete `readme states the previous-extension conflict case`. The other tests stay.
  - Acceptance: all tests of the file pass.
- [ ] [P2-T2] Update `EXT/CHANGELOG.md` under `[Unreleased]`.
  - Add the first bullet of `### Removed` as `### Changelog` of the spec states. It starts with `**Breaking change for 3.0.0** (issue #1389)`.
  - In the `### Added` entry for issue #1249, state that the aliases were released in 2.0.5 and 2.0.6 and are removed for 3.0.0. Correct its settings prefixes to `drmCopilotExtension.` and `drmHarnessExtension.`. The `### Changed` entry for the same issue has the same prefix error; correct it in the same way.
  - Acceptance: both entries read as stated, there is no `[3.0.0]` heading, and the version in `EXT/package.json` is still 2.0.6. `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1`, which reads the changelog, passes through the launcher `pester` suite.
- [ ] [P2-T3] Run `scripts/product-rename/Invoke-ProductRenameGuard.ps1` after staging the changes, and list the remaining files with the old name.
  - Acceptance: the guard exits 0 with zero findings, and `scripts/product-rename/rename-mapping.json` is unchanged from the merge base. A search for `drmCopilotExtension` outside `.dev/` returns exactly the files of `## Remaining Files With the Old Name`. Results are in `<FEATURE>/evidence/qa-gates/rename-guard.<timestamp>.md` and `<FEATURE>/evidence/other/remaining-old-names.<timestamp>.md`.
- [ ] [P2-T4] [phase-gate] Run the Phase 2 gate inline. Unit stage: `EXT/test/legacy-identity/readme-deprecation-note.test.ts` through `jest-extension` and `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1` through `pester`.
  - Acceptance: one clean pass, recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.

### Phase 3 — Final QA

- [ ] [P3-T1] Run format, lint, and type check of `extensions/drm-harness`, including `typecheck:test`. Run Prettier in check mode last, so that the result shows that no file needs a rewrite.
  - Acceptance: all steps exit 0 with zero findings, recorded in `<FEATURE>/evidence/qa-gates/final-static-typescript.<timestamp>.md`. A failure or a rewrite restarts this phase.
- [ ] [P3-T2] Run the full `jest-extension` suite of `extensions/drm-harness` with coverage and compare it with the P0-T2 baseline.
  - Acceptance: zero failing tests and every `coverageThreshold` entry met. `<FEATURE>/evidence/qa-gates/final-jest-extension.<timestamp>.md` holds baseline, post-change, and changed-code coverage for the suite and for the three files of P0-T2, each at 85% line and 75% branch coverage or more. It also holds `Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, and `Duration seconds:`.
  - Comparison rule: no uncovered line or branch count is higher than in the baseline. Deleting covered code can lower a percentage without any loss of coverage. Record such a case with both counts; it is not a regression.
- [ ] [P3-T3] Check off each met acceptance criterion in `.dev/active/1389-remove-old-command-aliases/spec.md`, and in `user-story.md` and the acceptance criteria section of `issue.md` in the same folder.
  - Acceptance: every checked item has an evidence path in `<FEATURE>/evidence/other/acceptance-criteria.<timestamp>.md`, and no criterion is unchecked.
- [ ] [P3-T4] Write the self-review under `<FEATURE>/evidence/qa-gates/` as the `atomic-plan-contract` skill requires: resolve the templates with the selectors `template`, `code-review-template`, and `feature-audit-template`, and check them against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has one PASS, FAIL, or N/A row per item, including `Superseded statements` and `Multi-runtime edge values`, and no FAIL row.

## Requirement Test Inventory

- R-001 | No old command id is registered and the ids equal the manifest, previous extension absent | P1-T1, P1-T2 | TEST: registers exactly the contributed command ids with the previous extension absent
- R-002 | The same with the previous extension installed | P1-T1, P1-T2 | TEST: registers exactly the contributed command ids with the previous extension installed
- R-003 | Each old setting is copied once per scope | P1-T2 | TEST: US-AC-1, US-AC-2, and US-AC-5 in settings-migration.test.ts
- R-004 | A value under the new key is not overwritten | P1-T2 | TEST: US-AC-3 in settings-migration.test.ts
- R-005 | The marker key value is unchanged | P1-T2 | TEST: AC-25 in settings-migration.test.ts
- R-006 | A synchronous failure stays synchronous | P1-T2 | TEST: throws synchronously when getConfiguration throws
- R-007 | `activate` starts the migration once and does not wait for it | P1-T2 | TEST: activate returns while the migration promise is pending
- R-008 | Coverage entries match the files | P1-T2 | TEST: legacy-identity-coverage.test.ts
- R-009 | Deleted exports, wiring, and alias comments are gone | P1-T2 | NO-TEST: absence of source text; the P1-T2 searches show it
- R-010 | The push-down check reports an old command id with the new name | P1-T3 | TEST: reports an old command id with the new command prefix token
- R-011 | The README states the removal in 3.0.0 and shows both example ids | P2-T1 | TEST: readme states the removal in 3.0.0 and shows the old and new example ids
- R-012 | The README tells users how to update | P2-T1 | TEST: readme tells users how to update keybindings, tasks, and scripts
- R-013 | Each README line with the old prefix contains "deprecated" | P2-T1 | TEST: every readme line naming the legacy prefix contains deprecated
- R-014 | Changelog entries and unchanged version | P2-T2 | NO-TEST: release prose; P2-T2 acceptance checks the text and the version
- R-015 | Remaining old names are listed, guard passes, mapping unchanged | P2-T3 | NO-TEST: repository-wide scan; the evidence of P2-T3 shows the result
- PF-001 | The README states that an extension cannot edit the keybindings file and that settings are still copied | P2-T1 | TEST: readme states the keybindings limit and the settings copy

## Remaining Files With the Old Name

These are all files outside `.dev/` that contain `drmCopilotExtension` after the change. No other use remains, so no further text needs the new name.

| File | Reason |
| --- | --- |
| `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | Migration data: reads the old settings keys |
| `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` | Migration data: recognizes old destinations |
| `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts` | Test of the old prefix value |
| `extensions/drm-harness/test/legacy-identity/settings-migration.test.ts` | Test that the migration never writes an old key |
| `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` | New test: no old command id is registered |
| `extensions/drm-harness/README.md` | User instruction |
| `extensions/drm-harness/CHANGELOG.md` | History and user instruction |
| `docs/drm-harness-rename-runbook.md` | History: table of old and new names |
| `scripts/product-rename/rename-mapping.json` | Migration data of the rename tool |
| `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` | Test of the rename guard |
| `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` | Test of the rename mapping |
| `tests/scripts/product-rename/ProductRename.SpecTables.ps1` | Test data of the rename tool |

## Pre-Mortem

- Review checklists: leftover alias wording in comments is the likely finding. The searches in P1-T2 cover it.
- Coverage: the coverage entry and the deleted file change in one task. P3-T2 compares uncovered counts, because deleting covered code can lower a percentage.
- Mirror parity: not applicable. No `README.md` or `CHANGELOG.md` under `EXT/resources/` is a copy of the two edited files, no other changed file has a bundle copy, and no fact of the execution-environment brief changes.
- File size: the new test has its own file. Every other changed code file gets shorter or grows by a few lines, and none is listed in `config/file-size-baseline.json`.
- Test isolation: the new test resets the harness before each case and creates no temporary file. The gate is one Jest run with its normal parallel workers, plus one launcher `pester` selection (`Invoke-PoshQCParallelTest`); `pytest -n auto` is not used because no Python file changes. Each is re-run only after a fix.
- CI-only behavior: the `Product Rename Guard` job rejects an old prefix on a README line without "deprecated". P2-T3 runs the guard locally first.
- Evidence: the fail-before run must come before the removal, so P1-T1 precedes P1-T2. All evidence is under `<FEATURE>/evidence/`.

## Write Set

- `extensions/drm-harness/src/legacy-identity/command-aliases.ts` (delete)
- `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` (modify)
- `extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts` (modify)
- `extensions/drm-harness/src/extension.ts` (modify)
- `extensions/drm-harness/jest.legacy-identity-coverage.json` (modify)
- `extensions/drm-harness/test/legacy-identity/command-aliases.test.ts` (delete)
- `extensions/drm-harness/test/legacy-identity/registered-command-ids.test.ts` (create)
- `extensions/drm-harness/test/legacy-identity/activation-test-doubles.ts` (modify)
- `extensions/drm-harness/test/legacy-identity/legacy-identity-activation.test.ts` (modify)
- `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts` (modify)
- `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (modify)
- `extensions/drm-harness/test/extension.legacy-identity-wiring.test.ts` (modify)
- `extensions/drm-harness/test/extension.test.ts` (modify)
- `extensions/drm-harness/test/extension-test-harness.ts` (modify)
- `extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts` (modify)
- `extensions/drm-harness/README.md` (modify)
- `extensions/drm-harness/CHANGELOG.md` (modify)
- `.dev/active/1389-remove-old-command-aliases/**` (modify)
