# Research: removal of the old command aliases (Issue #1389)

- Issue: #1389
- Date: 2027-01-02
- Method: file reads and searches in the item worktree. No test, build, or guard was run.
- Paths starting with `src/`, `test/`, `README.md`, `CHANGELOG.md`, or `package.json` are relative to `extensions/drm-harness/`.

## Main findings

1. The aliases were released. Versions 2.0.5 and 2.0.6 both contain them, so the removal is a real breaking change. See section 5.
2. The settings migration needs only the settings half of `legacy-identity-map.ts`. All command data there can go.
3. Two gaps need new tests: the registered command list is never compared exactly with the manifest, and no push-down test uses an old command id.
4. The README can name the old prefix only on lines that contain the word "deprecated". This includes lines inside code blocks.

## 1. Files outside `.dev/` that hold the old name

Search: `drmCopilot`, case-insensitive, hidden folders included, gitignored files excluded. A second search for a quoted `drmCopilot` or `CopilotExtension` fragment found no id assembled from separate strings.

Files that contain `drmCopilotExtension`:

| File | Decision | Reason |
| --- | --- | --- |
| `src/legacy-identity/command-aliases.ts` | Delete | Alias registrar |
| `src/legacy-identity/legacy-identity-map.ts` | Keep the prefix, trim the rest | Migration data |
| `README.md` | Rewrite the section | User instructions need the old prefix once or more |
| `CHANGELOG.md` | Keep, correct one entry, add one | History |
| `src/lib/push-down/legacy-name-mapping.ts` | Keep | Migration data; pinned to the rename table by a parity test |
| `test/legacy-identity/legacy-identity-map.test.ts` | Keep the literal, update the tests | Pins the old prefix |
| `test/legacy-identity/settings-migration.test.ts` | Keep | Proves the migration never writes an old key |
| `scripts/product-rename/rename-mapping.json` | Keep | Rename-tool data |
| `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` | Keep | Rename-tool test |
| `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` | Keep | Rename-tool test |
| `tests/scripts/product-rename/ProductRename.SpecTables.ps1` | Keep | Rename-tool test data |
| `docs/drm-harness-rename-runbook.md` | Keep | Old-to-new table in `## Background` |

Files that contain only the shorter `drmCopilot` stem. All stay:

- `scripts/product-rename/ProductRename.Mapping.psm1` (base spellings of the rename tool)
- `tests/scripts/product-rename/`: `Invoke-ProductRename.Tests.ps1`, `Invoke-ProductRename.Apply.Tests.ps1`, `ProductRename.Report.Tests.ps1`, `ProductRename.Surface.Tests.ps1`
- `test/legacy-identity/readme-deprecation-note.test.ts` (forbidden-token list)

No other file uses the old command name, so no further text has to be renamed.

## 2. Production code

`src/legacy-identity/legacy-identity-map.ts`:

| Export | After the change |
| --- | --- |
| `LEGACY_COMMAND_SUFFIXES`, `LEGACY_COMMAND_IDS` | Unused. Delete. |
| `LEGACY_EXTENSION_ID` | Unused in `src/`; only tests need it. Move the literal to `test/legacy-identity/activation-test-doubles.ts`. |
| `LEGACY_COMMAND_PREFIX`, `CURRENT_COMMAND_PREFIX`, `buildLegacyIdentityPairs`, `LEGACY_SETTINGS_SUFFIXES`, `LEGACY_SETTINGS_KEYS`, `LegacyIdentityPair`, `SETTINGS_MIGRATION_MARKER_KEY` | Needed by the settings migration. Keep the names; update the comments that mention aliases and command ids. |

The marker key value must not change. A new value would run the migration a second time.

`src/legacy-identity/legacy-identity-activation.ts`:

- Unused: the import of `registerLegacyCommandAliases`; the `LegacyIdentityHost` members `extensions`, `commands`, and `window`; the field `disposables`; the type parameter `TDisposable`.
- Still needed: the host members `workspace` and `ConfigurationTarget`, `LegacyIdentityConfiguration`, `globalState`, `workspaceState`, and `output`.
- Recommendation: return the migration `Promise<void>` directly and remove the interface `LegacyIdentityActivation`. Do not make the function `async`, so a synchronous failure behaves as it does today.

`src/extension.ts`, in `activate`:

- Remove the spread `...legacyIdentity.disposables` from `context.subscriptions.push`.
- Replace the `legacyIdentity` constant and its `void legacyIdentity.migration` line with one `void activateLegacyIdentity({...})` call.
- Update the comment above the call. The import stays.
- `vscode.extensions.getExtension` stays in use by `getInstalledCodexExtensionCandidateRoots`.

`jest.legacy-identity-coverage.json`: delete the `command-aliases.ts` entry in the same change as the file. `legacy-identity-coverage.test.ts` fails if the two differ. `noUnusedLocals` does not report unused exports, so the type check will not find leftovers.

## 3. Tests

| Test file | Disposition |
| --- | --- |
| `test/legacy-identity/command-aliases.test.ts` | Delete |
| `test/legacy-identity/legacy-identity-activation.test.ts` | Update. Delete the alias-disposable test, drop the removed host members, and keep the two migration tests. The installed/absent split no longer has an effect here. |
| `test/legacy-identity/legacy-identity-map.test.ts` | Update. Delete "alias suffix set equals..."; restrict "every pair maps the same suffix" to settings; drop the extension id from "legacy identifiers equal...". Keep the other four tests. |
| `test/legacy-identity/readme-deprecation-note.test.ts` | Update. See section 4. |
| `test/extension.legacy-identity-wiring.test.ts` | Update. Delete the disposable test and change the mock to the new return value. The pending-promise and call-once tests stay. The order test can stay but no longer guards alias registration. |
| `test/extension.test.ts` | Update. Replace the two "activates with the legacy extension..." tests with the new test below, and remove the unused imports. |
| `test/extension-test-harness.ts` | Update the import of `LEGACY_EXTENSION_ID`. Keep `setLegacyExtensionInstalled`; the new test needs it. |
| `test/legacy-identity/activation-test-doubles.ts` | Add the old extension id constant. Keep `createGetExtension`. |
| `settings-migration.test.ts`, `settings-migration-plan.test.ts`, `guard-marker.test.ts`, `legacy-identity-coverage.test.ts` | Unaffected |
| `extension.integration`, `extension.collect-commit-context.integration`, `extension.collect-pr-context`, `extension.collect-pr-context-gh-resolution`, `extension.new-active-feature-folder`, `extension.new-active-feature-folder-inprocess`, `extension.potential-to-issue`, `extension.resolve-atomic-plan-prompt`, `extension.resolve-hard-lock-prompt` | Unaffected. They use the doubles only to activate the extension. |

An exact comparison of registered ids with the manifest does not exist today:

- `legacy-identity-map.test.ts` compares the alias list with `contributes.commands`.
- `extension.test.ts` checks that each listed new id is registered. It does not detect an extra id.
- Both checks depend on `LEGACY_COMMAND_IDS`, so removing it also removes this coverage.

Recommended regression test: a new file `test/legacy-identity/registered-command-ids.test.ts`.

- Run each case twice, with `setLegacyExtensionInstalled(false)` and `(true)`.
- Assert that no key of `commandHandlers` starts with `drmCopilotExtension.`.
- Assert that the sorted keys equal the sorted `contributes.commands` ids of `package.json`.
- Use the old prefix as a literal, so the test does not depend on the production constant. The guard excludes this folder.
- Read the manifest through `jest.requireActual("node:fs")`, because the harness mocks `node:fs`.
- The first assertion fails on the current code with the old extension absent, which gives the fail-before evidence.

The source and the manifest appear to list the same ids, but the comparison has not been run. If it finds a difference, that is a separate defect.

## 4. README and the rename guard

Guard rules that apply:

- `README.md` belongs to the enforced `extension` surface, and it is not excluded.
- The protected span in `rename-mapping.json` covers only the exact text `drmCopilotExtension.`, with the final dot, on a line that contains "deprecated" in any letter case.
- The check works line by line. A JSON example line needs the word on that same line.
- `DanMoisan.drm-copilot` and any other old spelling are always findings in the README. Write "the previous extension" instead.

Recommended text rules:

- Rename the section to `Removed command ids`. The heading must not contain the old name.
- State that 3.0.0 no longer registers the deprecated ids, and that a keybinding, task, or script that uses one stops working.
- State that VS Code gives extensions no supported way to edit the user's keybindings file, and name the command `Preferences: Open Keyboard Shortcuts (JSON)`.
- Give one example in a `jsonc` block, with the word on the old line:

```jsonc
{ "key": "ctrl+alt+q", "command": "drmCopilotExtension.runPoshQCSuite" } // deprecated, no longer works
{ "key": "ctrl+alt+q", "command": "drmHarnessExtension.runPoshQCSuite" } // use this
```

- Delete the alias bullets, including both bullets about installing the previous extension. Keep the paragraph about copied settings.

Changes in `readme-deprecation-note.test.ts`:

- Keep the tests for the heading, for the prefix inside the section, for "deprecated" on each line, and for no other old token. Change `SECTION_HEADING`.
- Replace "readme states removal in the next release" with a check for `3.0.0` and both example ids.
- Delete "readme states the previous-extension conflict case".

`CHANGELOG.md` is a permanent exclusion in `rename-surfaces.json`, so the guard sets no limits on its text. The mapping needs no change.

## 5. CHANGELOG

- `package.json` has version 2.0.6. The changelog has only two version headings, `[Unreleased]` and `[0.0.1]`. Released content therefore still stands under `[Unreleased]`, and its position there does not show that it is unreleased.
- The installed copies of `danmoisan.drm-harness` 2.0.5 and 2.0.6 on this host contain the registrar's log tag in `out/extension.js`.
- The repository has the tag `v2.0.6`, and the public source at that tag contains `command-aliases.ts`.
- Version 2.0.4 was published under the old extension id and contributes the old command ids directly.

Recommendation:

- Add the first bullet under `[Unreleased]` / `### Removed`, starting with `**Breaking change for 3.0.0** (issue #1389)`. Name the old and new prefix, say that 2.0.5 and 2.0.6 were the releases with aliases, say that settings are still copied, and point to the README section.
- In the existing entry for issue #1249, replace the statement that aliases are removed in the next release with "released in 2.0.5 and 2.0.6, removed for 3.0.0". Keep the rest.
- That entry also gives the old settings prefix as `drmCopilot`. The code uses `drmCopilotExtension.`. Correct it in the same edit.
- Do not add a `[3.0.0]` heading or change a version. The release step owns both.

## 6. Push-down check

The mechanism works for the old command prefix by construction: `LEGACY_NAME_TOKENS` holds the pair, and `scanLegacyNames` reports `old_token` and `new_token` for each match. The tests do not show it directly:

- `legacy-name-mapping.test.ts`, "equals the mapping table pair for pair and in order", proves that the pair exists.
- `integration-legacy-names.test.ts`, "builds one legacy-name item per path and old token", proves the report, but only for the MCP tool prefix and the product name.

Gap: no test reports an old command id. Add one to `integration-legacy-names.test.ts` that scans `.claude/settings.local.json` with `toLegacyName("drmHarnessExtension.runPoshQCSuite")` and expects the new token `drmHarnessExtension`. Do not write the old literal there, because that file is in the enforced `push-down` surface.

Limit to state in the spec: the scan covers the paths in `LEGACY_SCAN_CONFIGURATION_PATHS`, hook files, and files in the destination manifest. It does not scan `.vscode/tasks.json`, `.vscode/settings.json`, or the user's keybindings.

## 7. Other documents that say the aliases exist

None outside `.dev/` besides the README and the changelog. `docs/`, the skills, the bundle resources, `PUBLISHING.md`, and the release runbook of issue #1254 do not mention them. Records under `.dev/` for issue #1256 and the rename epic are history and stay.

## Recommended approach

Delete the registrar and the command data, and keep the settings migration in its current folder.

Rejected alternatives:

- Keep the aliases behind a setting. This contradicts the owner decision of 2027-01-02.
- Keep `LEGACY_COMMAND_IDS` for tests only. This leaves unused production data, and a literal prefix check is stronger.

## Testing Implications

- Task checks: the `jest-extension` suite with the files in section 3, the two push-down test files, and the type check including `typecheck:test`.
- Run `scripts/product-rename/Invoke-ProductRenameGuard.ps1` after the README edit.
- No integration test needs to be added. The push-down case is an in-memory unit test.

## Automation Feasibility

- Every delivery step can be done by an agent: code, tests, README, changelog, and guard run. No step needs a human.
- Updating keybindings, tasks, and scripts is an action for each user after the upgrade. The README describes it. It is not a delivery step.
- The VS Code page on keyboard shortcuts describes editing `keybindings.json` by hand and names no extension API for it. A request for an API that only reads the keybinding list (microsoft/vscode issue 162433) was closed as not planned.

## Pre-Mortem

- Review checklists: a reviewer could find leftover alias wording in comments of `extension.ts`, `legacy-identity-map.ts`, and `legacy-identity-activation.ts`. The plan needs a final search for "alias" in these files.
- Coverage: `legacy-identity-coverage.test.ts` fails if the threshold entry and the deleted file are not removed together. Put both in one task.
- Mirror parity: not applicable, because no file with a bundle copy changes.
- File size: `extension-test-harness.ts` is already above 500 lines. Put the new test in its own file.
- Test isolation: the harness keeps module state between tests. Call `resetExtensionHarnessState` in `beforeEach`, and read the manifest through the real `node:fs`.
- CI-only behavior: the `Product Rename Guard` job fails on a README line with the old prefix but without "deprecated". Run the guard locally before the push.
- Evidence: the new test must be run against the unchanged code first, and its failure stored under `evidence/regression-testing/`.
