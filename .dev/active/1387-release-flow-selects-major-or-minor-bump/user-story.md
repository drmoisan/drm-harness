# `release-flow-selects-major-or-minor-bump` — User Story

- Issue: #1387
- Owner: drmoisan
- Status: Draft
- Last Updated: 2027-01-02T08-44

## Story Statement

- As a ..., I want ..., so that ...
- As a ..., I want ..., so that ...

## Problem / Why

The sanctioned release flow can only make a patch release. `scripts/dev-tools/Invoke-FullRelease.ps1` passes the literal `patch` to `npm version` for both manifests (lines 284 and 289), and neither it nor `Invoke-FullReleaseFlow.ps1` has a parameter for the bump level. The owner has asked for a major release and then a minor release, so the flow needs a selectable level.


## Personas & Scenarios

- Persona: ...
  - who the user is
  - what they care about
  - their constraints
  - their goals and frustrations
  - their context and motivations
- Scenario: ...
  - A concrete, step-by-step narrative that describes how a user accomplishes a goal in a real-world context using the system.
  - who is acting?
  - what triggered the action?
  - what steps do they take?
  - what obstacles or decisions occur?
  - what outcome do they expect?


## Acceptance Criteria

- [ ] `-BumpLevel major` and `-BumpLevel minor` pass that level to `npm version` for the extension and for the MCP server package; without the parameter, `patch` is passed.
- [ ] A value outside the three levels is refused before any git, gh, or npm call.
- [ ] `Invoke-FullReleaseFlow.ps1` passes the level unchanged to `Invoke-FullRelease.ps1`.
- [ ] The confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged.
- [ ] Every later step (version pins, release branch name, pull request title, tag push, publish workflows, verification, release hooks) is checked for an assumption that only the patch number changes, and any such assumption is corrected with a test.
- [ ] The tasks and the release documentation describe the level.


## Non-Goals

Call out what is explicitly excluded from this feature.
