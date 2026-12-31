# ci-baselines-and-concurrent-phase-gates — Spec

- **Issue:** #1334
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-49
- **Status:** Draft
- **Version:** 0.1

## Overview

Orchestrated features spend substantial time on test runs that repeat work already done. In the #1294 run on 2026-12-31, the full-suite Phase 0 baseline took about 20 minutes although CI had already run the suites on the same base commit, and the first phase gate took about 19 minutes while mostly repeating tests that had passed in the task checks. Together they used about 40 of 75 working minutes. These figures come from one feature.


## Behavior

1. For every suite, read the Phase 0 baseline from the green CI run on the merge base. Today this applies only to suites at the T4 and T6 cadences. Keep one local run as the fallback when no usable CI run or artifact exists.
2. Let the next phase start while the previous phase gate runs. A gate failure is fixed before any later phase gate can close, and every gate must be clean before review.
3. Record baseline and gate durations so the effect can be measured.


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

A gate must test a fixed commit, not a working tree that is changing under it; an isolated checkout or equivalent is needed. Two test runs at once can overload the machine or collide on shared output paths such as artifacts/pester. Issue #1332 edits another section of the same contract skill.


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
- [ ] CI baseline usable, missing, failed, and lacking coverage
- [ ] Gate passes, fails, and times out while the next phase is in progress
- [ ] Concurrent runs do not share output paths
