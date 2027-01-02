# remove-old-command-aliases (Issue #1389)

- Date captured: 2027-01-02
- Author: repository owner
- Status: Promoted -> .dev/active/1389-remove-old-command-aliases/ (Issue #1389)

- Issue: #1389
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1389
- Last Updated: 2027-01-02
- Work Mode: full-feature

## Problem / Why

The extension still registers every old `drmCopilotExtension.` command id as a deprecated alias of its `drmHarnessExtension.` command. The changelog, the extension README, and the warning text say that the aliases are removed in the next release. The owner decided on 2027-01-02 that release 3.0.0 does not keep them and that every use of the old name moves to the new one.

## Proposed Behavior

The extension registers only `drmHarnessExtension.` command ids. Every remaining use of `drmCopilotExtension` in the repository moves to the new name, except where the old name must be written so that an old installation can be recognized and migrated.

What stays, because it performs the migration:
- The settings migration that copies values from the old settings prefix to the new one on activation.
- The push-down name table that recognizes destinations set up under the old name and reports old names in them.
- The rename tool's mapping table and its tests, and historical records.

## Acceptance Criteria (early draft)

- [x] No `drmCopilotExtension.` command id is registered, also when the old extension is not installed; the alias registrar, its wiring, and its tests are removed, and a test fails when an old command id is registered again.
- [x] The settings migration still copies each old setting once per scope and does not overwrite a value set under the new key.
- [x] Every remaining `drmCopilotExtension` text outside `.dev/` is listed in the plan with its reason; any use that is neither migration data nor history is changed to the new name.
- [x] The push-down integration check still reports the old name in a destination's files together with the new name to use.
- [x] The changelog states the removal as a breaking change for 3.0.0, and the README tells users how to update keybindings, tasks, and scripts, with an old and a new example.

## Constraints & Risks

- Breaking change: a keybinding, task, or script that names an old command id stops working. VS Code gives an extension no supported way to edit the user's keybindings file, so the README must describe that step.
- The change must be on main before release 3.0.0.

## Test Conditions to Consider

- [ ] Unit coverage areas: activation with and without the old extension installed, settings migration, and the registered command list
- [ ] Integration scenarios: the push-down check against a fixture that names an old command id
- [ ] CLI/API examples: none

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/remove-old-command-aliases/` folder from the template
