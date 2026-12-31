# `ci-baselines-and-concurrent-phase-gates` — User Story

- Issue: #1334
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31T11-49

## Story Statement

- As a ..., I want ..., so that ...
- As a ..., I want ..., so that ...

## Problem / Why

Orchestrated features spend substantial time on test runs that repeat work already done. In the #1294 run on 2026-12-31, the full-suite Phase 0 baseline took about 20 minutes although CI had already run the suites on the same base commit, and the first phase gate took about 19 minutes while mostly repeating tests that had passed in the task checks. Together they used about 40 of 75 working minutes. These figures come from one feature.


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

- [ ] A suite at the CURRENT cadence takes its baseline from the CI run on the merge base when that run and its artifacts are usable.
- [ ] A missing, failed, or incomplete CI baseline falls back to one local run and records the reason.
- [ ] A phase gate can run while the next phase proceeds, against an identified commit.
- [ ] A failed gate blocks closing any later gate, the pre-review commit, and the pull request.
- [ ] No test, coverage threshold, or CI check is removed.


## Non-Goals

Call out what is explicitly excluded from this feature.
