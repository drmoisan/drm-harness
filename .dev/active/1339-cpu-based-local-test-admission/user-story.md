# `cpu-based-local-test-admission` — User Story

- Issue: #1339
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31T13-08

## Story Statement

- As a ..., I want ..., so that ...
- As a ..., I want ..., so that ...

## Problem / Why

The local test launcher holds one machine-wide lock, so at most one suite runs at a time, whatever it costs. The owner stated on 2026-12-31 that the purpose of the limit was excessive CPU usage, and that suites may run together when CPU usage allows it.

With six orchestrations running on 8 cores on 2026-12-31, a full Pester suite used a steady 4.2 cores and the whole machine stood at about 60 to 75 percent, while five other test runs waited, some of them small selections. This was one sample of about one minute. A full pytest run (`-n auto`) and a full Jest run were not measured; both start enough workers to use most or all cores.

A waiting run gives up after 90 seconds with exit 75 and must be started again, so agents write retry loops and poll.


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

- [ ] A small selection runs while a full Pester suite is running and the budget allows it.
- [ ] Two runs whose combined estimated cost exceeds the budget never overlap.
- [ ] A run whose cost exceeds the whole budget is still admitted when nothing else runs.
- [ ] A waiting full suite is admitted in bounded order and is not overtaken indefinitely by smaller runs.
- [ ] Runs that share output paths never overlap.
- [ ] Budget held by a process that crashed or was killed is released.
- [ ] Worker counts, test selection, coverage, and excluded lanes are unchanged.
- [ ] The per-suite costs in the configuration are based on recorded measurements.
- [ ] The hooks that report a busy lock follow the same admission rule as the launcher.


## Non-Goals

Call out what is explicitly excluded from this feature.
