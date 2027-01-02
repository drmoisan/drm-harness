# `release-flow-selects-major-or-minor-bump` — User Story

- Issue: #1387
- Owner: drmoisan
- Status: Draft
- Last Updated: 2027-01-02

## Story Statement

- As the repository owner, I want to select a patch, minor, or major bump when I start the release flow, so that the published version number matches the kind of change.
- As the repository owner, I want `patch` to stay the default, so that a routine release cannot publish a wrong major or minor version by omission.

## Problem / Why

The sanctioned release flow can only make a patch release. `scripts/dev-tools/Invoke-FullRelease.ps1` passes the literal `patch` to `npm version` for the extension and the MCP server package, and neither it nor `Invoke-FullReleaseFlow.ps1` has a parameter for the bump level. The owner has asked for a major release and then a minor release.

## Personas & Scenarios

- Persona: the repository owner, who releases the extension and the MCP server package together from a terminal or a VS Code task. A published npm version cannot be withdrawn, so the level must be explicit and checked before anything runs.
- Scenario, major release: from 2.0.6, the owner runs the flow with `-BumpLevel major`, or selects `major` in the "Release: Automate Full Release Flow" task. The release PR sets both packages to 3.0.0, and the flow continues with its usual checks, merge, and tag push.
- Scenario, routine release: the owner gives no level. The flow makes a patch release as it does today.
- Scenario, wrong value: the owner types `Major`. The script stops with a parameter error, and no branch, bump, or pull request is created.
- Scenario, interrupted release: the flow stops after the release PR has merged. The documentation directs the owner to `Invoke-ReleaseTagPush.ps1`, because a second major run would give 4.0.0. If the flow stops before the merge, the owner closes the open release PR before starting again.

## Acceptance Criteria

- [x] `-BumpLevel major` and `-BumpLevel minor` pass that level to `npm version` for the extension and for the MCP server package; without the parameter, `patch` is passed.
- [x] A value other than `patch`, `minor`, or `major`, including `Major` and an empty string, is refused before any git, gh, or npm call.
- [x] `Invoke-FullReleaseFlow.ps1` passes the level unchanged to `Invoke-FullRelease.ps1`.
- [x] The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.
- [ ] The research step table records a verdict for every later step (version pins, release branch name, pull request title, tag push, publish workflows, verification, release hooks) on whether it assumes that only the patch number changes; any assumption found in code is corrected with a test, and a test with mocks proves the version pin, commit message, and pull request text for 2.0.6 -> 3.0.0.
- [x] The tasks "Release: Open Full Version-Bump PR" and "Release: Automate Full Release Flow" offer the level with `patch` as the default, and the task details, script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` describe the level.
- [x] The script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` state the recovery rule: after the release PR has merged, recover with `Invoke-ReleaseTagPush.ps1` and do not repeat the flow; if the run stopped before the merge, close the open release PR first.

## Non-Goals

- A bump level for `Invoke-MarketplacePublish.ps1`, which bumps only the extension.
- The "removed in the next release" wording for the deprecated command aliases.
- `CHANGELOG.md` release headings.
- Running a real release as part of this item.
