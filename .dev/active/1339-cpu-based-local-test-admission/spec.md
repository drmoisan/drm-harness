# cpu-based-local-test-admission — Spec

- **Issue:** #1339
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T13-08
- **Status:** Draft
- **Version:** 0.1

## Overview

The local test launcher holds one machine-wide lock, so at most one suite runs at a time, whatever it costs. The owner stated on 2026-12-31 that the purpose of the limit was excessive CPU usage, and that suites may run together when CPU usage allows it.

With six orchestrations running on 8 cores on 2026-12-31, a full Pester suite used a steady 4.2 cores and the whole machine stood at about 60 to 75 percent, while five other test runs waited, some of them small selections. This was one sample of about one minute. A full pytest run (`-n auto`) and a full Jest run were not measured; both start enough workers to use most or all cores.

A waiting run gives up after 90 seconds with exit 75 and must be started again, so agents write retry loops and poll.


## Behavior

1. Replace the single machine-wide lock with admission by CPU budget: a run starts when its expected CPU cost fits the free budget, and otherwise waits.
2. Estimate the cost from the suite and its scope (full or selection), because load measured at the start of a run does not show the load it is about to add.
3. Keep overload protection: two runs that together exceed the budget do not overlap.
4. Admit waiting runs in a fair order so that none is starved by smaller runs.
5. Keep mutual exclusion for runs that share output, for example two runs of the same suite in one worktree.
6. Keep a configuration value that restores one suite at a time.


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

Too low an estimate overloads the machine and can cause timing-sensitive tests to fail; estimates should be conservative. Memory is a second limit on this machine (23 GB). Admission must be atomic across processes. During rollout, worktrees on older commits still use the old single lock, so old and new launchers must not both admit full suites. The launcher, hooks, and skill have Claude, Codex, and bundle copies.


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
- [ ] Admission decision for fits, does not fit, larger than the budget, and empty machine
- [ ] Order of waiting runs and starvation
- [ ] Holder crash, stale record, and concurrent acquisition
- [ ] Shared output in one worktree and separate output in two worktrees
- [ ] Old launcher and new launcher on one machine
- [ ] Invalid, missing, and single-suite configuration
