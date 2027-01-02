# release-flow-selects-major-or-minor-bump — Spec

- **Issue:** #1387
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T08-44
- **Status:** Draft
- **Version:** 0.1

## Overview

The sanctioned release flow can only make a patch release. `scripts/dev-tools/Invoke-FullRelease.ps1` passes the literal `patch` to `npm version` for both manifests (lines 284 and 289), and neither it nor `Invoke-FullReleaseFlow.ps1` has a parameter for the bump level. The owner has asked for a major release and then a minor release, so the flow needs a selectable level.


## Behavior

`Invoke-FullRelease.ps1` and `Invoke-FullReleaseFlow.ps1` accept an optional parameter `-BumpLevel` with the values `patch`, `minor`, and `major`. The default is `patch`, so every existing call behaves as today. The flow script passes the level to the child script, and both manifests get the same level. The VS Code tasks that call the two scripts offer the level as a choice with `patch` as the default.


## Inputs / Outputs

- Inputs (CLI flags, files, env vars)
- Outputs (artifacts, logs, telemetry)
- Config keys and defaults:
- Versioning or backward-compatibility constraints:

## API / CLI Surface

List commands, flags, request/response shapes, and examples.
- Example invocations with expected outputs (concise):
- Contracts and validation rules:

## Data & State

Data flow, storage, or state changes introduced by this feature.
- Data transformations and invariants:
- Caching or persistence details:
- Migration or backfill requirements (if any):

## Constraints & Risks

- No release is run as part of this item. Tests use the existing wrapper seams and start no npm, git, or gh process.
- A version that was published cannot be withdrawn from npm, so a wrong level must not be the default.


## Implementation Strategy

- Implementation scope (what changes, not sequencing):
- New classes/functions/commands to add or update:
- Dependency changes (new/removed packages) and rationale:
- Logging/telemetry additions and locations:
- Rollout plan (feature flags, staged deploys, fallback path):

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)
- [ ] Unit coverage areas: each level, the default, an invalid value, and the argument passed from the flow to the child script
- [ ] Integration scenarios: none; the first real use is the next major release
- [ ] CLI/API examples: `pwsh ./scripts/dev-tools/Invoke-FullReleaseFlow.ps1 -ConfirmToken yes -BumpLevel major`
