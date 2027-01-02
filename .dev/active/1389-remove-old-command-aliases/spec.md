# remove-old-command-aliases — Spec

- **Issue:** #1389
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.2
- **Research:** [2027-01-02-old-name-removal-research.md](research/2027-01-02-old-name-removal-research.md)

Paths starting with `src/`, `test/`, `README.md`, `CHANGELOG.md`, or `package.json` are relative to `extensions/drm-harness/`.

## Overview

The extension still registers every old `drmCopilotExtension.` command id as a deprecated alias of its `drmHarnessExtension.` command. Releases 2.0.5 and 2.0.6 contain these aliases. The owner decided on 2027-01-02 that release 3.0.0 does not keep them and that remaining uses of the old name move to the new one.

## Behavior

- On activation, the extension registers only the command ids that `package.json` contributes, all with the `drmHarnessExtension.` prefix. This does not depend on whether the previous extension is installed.
- A keybinding, task, or script that names an old command id no longer works. The extension shows no replacement warning.
- The settings migration is unchanged: on activation it copies each old setting to the new key once per scope and does not overwrite a value set under the new key.
- The push-down integration check is unchanged: it reports the old name found in a destination's scanned files together with the new name.

## Changes

### Production code

| File | Change |
| --- | --- |
| `src/legacy-identity/command-aliases.ts` | Delete. |
| `src/legacy-identity/legacy-identity-map.ts` | Delete `LEGACY_COMMAND_SUFFIXES`, `LEGACY_COMMAND_IDS`, and `LEGACY_EXTENSION_ID`. Keep the other exports, which the settings migration needs, with their current names. Update comments that mention aliases or command ids. |
| `src/legacy-identity/legacy-identity-activation.ts` | Remove the `registerLegacyCommandAliases` import, the `LegacyIdentityHost` members `extensions`, `commands`, and `window`, the `disposables` field, the `TDisposable` type parameter, and the `LegacyIdentityActivation` interface. Return the migration `Promise<void>` directly. Do not make the function `async`, so that a synchronous failure behaves as it does today. |
| `src/extension.ts` | In `activate`, remove the `legacyIdentity.disposables` spread and use one `void activateLegacyIdentity({...})` call. Update the comment above it. |
| `jest.legacy-identity-coverage.json` | Delete the `command-aliases.ts` entry in the same change as the file, because `legacy-identity-coverage.test.ts` compares the two. |

### Tests

- Add `test/legacy-identity/registered-command-ids.test.ts`. It compares the registered ids with the `contributes.commands` ids of `package.json`, with the previous extension absent and installed, and uses the old prefix as a literal. It reads the manifest through the real `node:fs` and resets the harness state before each case.
- Add a case to `integration-legacy-names.test.ts` that scans a `.claude/settings.local.json` fixture containing an old command id. Build the id with `toLegacyName`, because the rename guard covers that test file.
- Delete `test/legacy-identity/command-aliases.test.ts`, and move the old extension id literal to `test/legacy-identity/activation-test-doubles.ts`.
- Update the other affected tests as listed in research section 3.

If the new registered-id test finds a difference between source and manifest other than the aliases, that difference is a separate defect.

### README

Replace the alias section with a section named `Removed command ids`:

- State that 3.0.0 no longer registers the deprecated ids, and that a keybinding, task, or script that uses one stops working.
- State that VS Code gives extensions no supported way to edit the user's keybindings file, and name the command `Preferences: Open Keyboard Shortcuts (JSON)`.
- Give one old and one new example line.
- Keep the paragraph about copied settings. Delete the alias bullets and the bullets about installing the previous extension.
- The rename guard accepts the old name only as the exact text `drmCopilotExtension.` on a line that also contains "deprecated". This applies to lines in code blocks. The heading must not contain the old name; write "the previous extension" instead of its id.

### Changelog

- Add an entry under `[Unreleased]` / `### Removed` that starts with `**Breaking change for 3.0.0** (issue #1389)`. It names both prefixes and the releases that had aliases, says that settings are still copied, and points to the README section.
- In the existing entry for issue #1249, state that the aliases were released in 2.0.5 and 2.0.6 and are removed for 3.0.0, and correct the old settings prefix from `drmCopilot` to `drmCopilotExtension.`.

## Remaining Uses of the Old Name

Research section 1 lists each file outside `.dev/` that holds the old name, with a decision and a reason. The files that keep it fall into these groups:

| Group | Location | Reason |
| --- | --- | --- |
| Settings migration and its tests | `src/legacy-identity/`, `test/legacy-identity/` | Reads the old settings keys |
| Push-down name table | `src/lib/push-down/legacy-name-mapping.ts` | Recognizes old destinations |
| Rename tool and its tests | `scripts/product-rename/`, `tests/scripts/product-rename/` | Mapping data |
| User instructions and history | `README.md`, `CHANGELOG.md`, `docs/drm-harness-rename-runbook.md` | Tells users what changed |

The new registered-id test adds the old prefix to one more file, for regression detection.

## Data & State

The value of `SETTINGS_MIGRATION_MARKER_KEY` must not change. A new value would run the migration a second time for users who already have the copied settings.

## Constraints, Risks, and Limits

- This is a breaking change. Users must update their own keybindings, tasks, and scripts.
- The change must be on main before release 3.0.0.
- Limit: the push-down scan covers the paths in `LEGACY_SCAN_CONFIGURATION_PATHS`, hook files, and files in the destination manifest. It does not read `.vscode/tasks.json`, `.vscode/settings.json`, or the user's keybindings, so it does not report old command ids there. This change does not extend the scan.

## Out of Scope

- The version bump, a `[3.0.0]` changelog heading, and the release.
- Changes to the rename mapping.
- Editing user keybindings.

## Acceptance Criteria

- [x] `registered-command-ids.test.ts` passes with the previous extension absent and installed. In both cases no registered id starts with `drmCopilotExtension.`, and the sorted registered ids equal the sorted `contributes.commands` ids of `package.json`.
- [x] The same test, run against the code before the removal, fails in the case where the previous extension is absent, and the failure is recorded under `evidence/regression-testing/`.
- [x] `command-aliases.ts`, its test, its coverage entry, its wiring in `activateLegacyIdentity` and `activate`, and the exports `LEGACY_COMMAND_SUFFIXES`, `LEGACY_COMMAND_IDS`, and `LEGACY_EXTENSION_ID` no longer exist, and no comment under `src/` still describes the command aliases.
- [x] The settings migration tests pass and show that each old setting is copied once per scope and that a value under the new key is not overwritten. The value of `SETTINGS_MIGRATION_MARKER_KEY` is unchanged.
- [x] The plan lists every file outside `.dev/` that a search for `drmCopilotExtension` finds after the change, each with its reason. Any use that is not migration data, a test of the old name, a user instruction, or history has the new name.
- [x] A unit test in `integration-legacy-names.test.ts` shows that the push-down check reports an old command id in a destination file together with the new name `drmHarnessExtension`.
- [x] The README section `Removed command ids` states the removal in 3.0.0, tells users how to update keybindings, tasks, and scripts, and shows an old and a new example. `readme-deprecation-note.test.ts` checks the version and both example ids.
- [x] The changelog has the breaking-change entry for issue #1389 under `[Unreleased]`, the entry for issue #1249 is corrected as described above, and the `package.json` version is unchanged.
- [x] `Invoke-ProductRenameGuard.ps1` passes, and `rename-mapping.json` is unchanged.
- [x] Formatting, lint, type check (including `typecheck:test`), and the extension unit tests with their coverage thresholds pass in one clean run.
