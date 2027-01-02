# `remove-old-command-aliases` — User Story

- Issue: #1389
- Owner: drmoisan
- Status: Draft
- Last Updated: 2027-01-02

## Story Statement

- As a user of the extension, I want release 3.0.0 to register only the `drmHarnessExtension.` command ids and to tell me how to replace the old ones, so that I can update my keybindings, tasks, and scripts.
- As the repository owner, I want the old name to remain only where it supports migration or records history, so that the extension has one current name.

## Problem / Why

The extension still registers every old `drmCopilotExtension.` command id as a deprecated alias. Releases 2.0.5 and 2.0.6 contain these aliases, and the changelog, the README, and the warning text say that they are removed in the next release. The owner decided on 2027-01-02 that release 3.0.0 does not keep them.

## Personas & Scenarios

- Persona: a developer who installed the extension under its old name and has a keybinding for an old command id.
- Scenario: updating a keybinding
  1. The developer upgrades to 3.0.0, and the keybinding stops working.
  2. The changelog entry names the breaking change and points to the README section `Removed command ids`.
  3. The developer runs `Preferences: Open Keyboard Shortcuts (JSON)` and replaces the old prefix as the README example shows.
  4. The keybinding works again. Settings need no action, because the extension still copies the old values.
- Scenario: checking a destination repository
  1. A maintainer runs the push-down integration check on a repository that was set up under the old name.
  2. The check reports the old name in the files it scans, with the new name to use.
  3. The maintainer checks `.vscode/tasks.json` by hand, because the check does not read that file.

## Acceptance Criteria

- [x] No `drmCopilotExtension.` command id is registered, also when the old extension is not installed; the alias registrar, its wiring, and its tests are removed, and a test fails when an old command id is registered again.
- [x] The settings migration still copies each old setting once per scope and does not overwrite a value set under the new key.
- [x] Every remaining `drmCopilotExtension` text outside `.dev/` is listed in the plan with its reason; any use that is not migration data, a test of the old name, a user instruction, or history is changed to the new name.
- [x] The push-down integration check still reports the old name in a destination's files together with the new name to use.
- [x] The changelog states the removal as a breaking change for 3.0.0, and the README tells users how to update keybindings, tasks, and scripts, with an old and a new example.

## Non-Goals

- The version bump and the 3.0.0 release.
- Changes to the rename mapping.
- Editing user keybindings, or extending the push-down check to `.vscode/tasks.json` or keybindings.
