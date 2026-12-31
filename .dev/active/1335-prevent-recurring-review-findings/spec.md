# prevent-recurring-review-findings — Spec

- **Issue:** #1335
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-49
- **Status:** Draft
- **Version:** 0.1

## Overview

Rework after feature review is the largest avoidable cost found so far. 41 of 72 past features with recorded stage timing had remediation, at a median of 1.9 hours of wall-clock time. The repository holds 509 remediation-input files across 265 feature folders, and their causes have not been analyzed.


## Behavior

1. Classify the recorded review findings by cause with a reproducible script and a stated sampling check.
2. For the most frequent causes that are preventable, add the cheapest effective prevention: a deterministic check where possible, otherwise an item in the existing executor self-review.
3. Leave independent feature review unchanged.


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

Older findings may already be fixed by later tooling, so recent findings carry more weight. Adding many checks would create new overhead; choose few. False positives in a blocking check cost more time than they save.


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
- [ ] Classifier on blocking, non-blocking, malformed, and older-format files
- [ ] Each new check against recorded true examples and clean examples
