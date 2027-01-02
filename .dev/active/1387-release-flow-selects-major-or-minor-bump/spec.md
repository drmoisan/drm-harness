# release-flow-selects-major-or-minor-bump — Spec

- **Issue:** #1387
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 1.0
- **Research:** `research/2027-01-02-release-bump-level-research.md`

## Overview

The sanctioned release flow can only make a patch release. `scripts/dev-tools/Invoke-FullRelease.ps1` passes the literal `patch` to `npm version` for the extension manifest and the MCP server manifest (lines 284 and 289), and neither it nor `Invoke-FullReleaseFlow.ps1` has a parameter for the bump level. The owner has asked for a major release and then a minor release, so the flow needs a selectable level.

## Behavior

- `Invoke-FullRelease.ps1` and `Invoke-FullReleaseFlow.ps1` accept an optional `-BumpLevel` with the values `patch`, `minor`, and `major`. The default is `patch`, so an existing call behaves as today.
- `Invoke-FullRelease.ps1` passes the same level to `npm version` for the extension and for the MCP server package.
- The flow passes the level unchanged to `Invoke-FullRelease.ps1` only. `Invoke-ReleaseTagPush.ps1` takes no level and is called as today.
- The branch name, commit message, PR title, and PR body formats are unchanged. They show the new versions, not the level.
- The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.

## API / CLI Surface

Both scripts and both guarded functions (`Invoke-FullReleaseGuarded`, `Invoke-FullReleaseFlowGuarded`) declare:

```powershell
[Parameter()]
[ValidateSet('patch', 'minor', 'major', IgnoreCase = $false)]
[string]$BumpLevel = 'patch'
```

Example: `pwsh ./scripts/dev-tools/Invoke-FullReleaseFlow.ps1 -ConfirmToken yes -BumpLevel major`

Validation rules:

- The match is case-sensitive. Another value, including `Major` or an empty string, is a parameter binding error. It is refused, not normalized.
- Binding fails before any git, gh, npm, or child-script call.
- Through `pwsh -File`, the exit code of a binding error is non-zero and is not 2, which stays reserved for a refused confirmation.

## VS Code Tasks

`.vscode/tasks.json` gets one `pickString` input, `ReleaseBumpLevel`, with the options `patch`, `minor`, and `major` and the default `patch`. The tasks "Release: Open Full Version-Bump PR" and "Release: Automate Full Release Flow" pass it as `-BumpLevel`, and their details describe the level instead of a fixed patch bump.

## Later Steps

The research step table records a verdict for each step after the bump: version pins, release branch name, PR title, tag push, publish workflows, verification, and release hooks. No code after the bump assumes that only the patch number changes, so no later-step code is corrected. A regression test with mocks proves the version pin and the PR and commit text for 2.0.6 -> 3.0.0.

One assumption is procedural (research A2): repeating the flow used to cost only a patch number. After a merged major bump, a second run with `-BumpLevel major` gives 4.0.0. The documentation states this recovery rule:

- After the release PR has merged, recover with `Invoke-ReleaseTagPush.ps1`. Never repeat the flow to recover.
- If the run stopped before the merge, close the open release PR before starting the flow again.

## Documentation Changes

- Comment-based help of both scripts: the level, its default, and the recovery rule. The flow script must not contain the text `--required` or "required check", because an existing pytest test rejects both.
- Root `README.md`, `## CI and release workflows`: the level, an example, and the recovery rule.
- `extensions/drm-harness/PUBLISHING.md`: the level and the recovery rule for the routine flow. Remove the version-bump, publish, and tag options that `Publish-DrmHarnessExtension.ps1` no longer has, with the example and notes that depend on them.

## Data & State

None. No new file format, stored state, or migration. The scripts still write the same manifests, lockfiles, and version pins.

## Constraints & Risks

- No release, bump of the real manifests, tag push, or publish is run as part of this item. Tests use the existing wrapper seams and start no npm, git, or gh process. No test runs a script entry point with the token `yes` and a valid level.
- A published npm version cannot be withdrawn, so a wrong level must not be the default.
- New level cases go in a new test file, because the existing suites are near the 500-line guidance.
- No dependency is added.

## Out of Scope

- `Invoke-MarketplacePublish.ps1`. It bumps only the extension, and always by patch. A level there would misalign the extension and MCP server versions.
- The "removed in the next release" wording for the deprecated command aliases (research A4).
- `CHANGELOG.md` release headings.
- Any real release.

## Acceptance Criteria

- [ ] `-BumpLevel major` and `-BumpLevel minor` pass that level to `npm version` for the extension and for the MCP server package; without the parameter, `patch` is passed.
- [ ] A value other than `patch`, `minor`, or `major`, including `Major` and an empty string, is refused before any git, gh, or npm call.
- [ ] `Invoke-FullReleaseFlow.ps1` passes the level unchanged to `Invoke-FullRelease.ps1`.
- [ ] The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.
- [ ] The research step table records a verdict for every later step (version pins, release branch name, pull request title, tag push, publish workflows, verification, release hooks) on whether it assumes that only the patch number changes; any assumption found in code is corrected with a test, and a test with mocks proves the version pin, commit message, and pull request text for 2.0.6 -> 3.0.0.
- [ ] The tasks "Release: Open Full Version-Bump PR" and "Release: Automate Full Release Flow" offer the level with `patch` as the default, and the task details, script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` describe the level.
- [ ] The script help, root `README.md`, and `extensions/drm-harness/PUBLISHING.md` state the recovery rule: after the release PR has merged, recover with `Invoke-ReleaseTagPush.ps1` and do not repeat the flow; if the run stopped before the merge, close the open release PR first.
