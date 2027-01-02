# release-flow-selects-major-or-minor-bump (Issue #1387)

- Date captured: 2027-01-02
- Author: repository owner
- Status: Promoted -> .dev/active/1387-release-flow-selects-major-or-minor-bump/ (Issue #1387)

- Issue: #1387
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1387
- Last Updated: 2027-01-02
- Work Mode: full-feature

## Problem / Why

The sanctioned release flow can only make a patch release. `scripts/dev-tools/Invoke-FullRelease.ps1` passes the literal `patch` to `npm version` for both manifests (lines 284 and 289), and neither it nor `Invoke-FullReleaseFlow.ps1` has a parameter for the bump level. The owner has asked for a major release and then a minor release, so the flow needs a selectable level.

## Proposed Behavior

`Invoke-FullRelease.ps1` and `Invoke-FullReleaseFlow.ps1` accept an optional parameter `-BumpLevel` with the values `patch`, `minor`, and `major`. The default is `patch`, so every existing call behaves as today. The flow script passes the level to the child script, and both manifests get the same level. The VS Code tasks that call the two scripts offer the level as a choice with `patch` as the default.

## Acceptance Criteria (early draft)

- [ ] `-BumpLevel major` and `-BumpLevel minor` pass that level to `npm version` for the extension and for the MCP server package; without the parameter, `patch` is passed.
- [ ] A value outside the three levels is refused before any git, gh, or npm call.
- [ ] `Invoke-FullReleaseFlow.ps1` passes the level unchanged to `Invoke-FullRelease.ps1`.
- [ ] The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.
- [ ] Every later step (version pins, release branch name, pull request title, tag push, publish workflows, verification, release hooks) is checked for an assumption that only the patch number changes, and any such assumption is corrected with a test.
- [ ] The tasks and the release documentation describe the level.

## Constraints & Risks

- No release is run as part of this item. Tests use the existing wrapper seams and start no npm, git, or gh process.
- A version that was published cannot be withdrawn from npm, so a wrong level must not be the default.

## Test Conditions to Consider

- [ ] Unit coverage areas: each level, the default, an invalid value, and the argument passed from the flow to the child script
- [ ] Integration scenarios: none; the first real use is the next major release
- [ ] CLI/API examples: `pwsh ./scripts/dev-tools/Invoke-FullReleaseFlow.ps1 -ConfirmToken yes -BumpLevel major`

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/release-flow-selects-major-or-minor-bump/` folder from the template
