# preflight-reports-test-gaps-incrementally (Spec)

- **Issue:** #1332
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-26
- **Status:** Draft
- **Version:** 0.1

## Context
The atomic-executor single-pass preflight does not report every test-coverage gap in a plan at once. Each preflight round returns a different subset of missing named tests (spec rules, fields, or error codes with no failing test row), so a plan that receives its one permitted planner revision fails the next round on new gaps, and preparation halts with `validator_failed`. Preflight must find all test gaps in one pass, so that one planner revision is sufficient.

Environment:
- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: preparation-mode and standalone orchestrations with `DIRECTIVE: PREFLIGHT VALIDATION ONLY`; epic `ux-gated-workflow` (#1325), parallel run `open-bugs-20261230`, and standalone #1294
- Data source or fixture: plans for #1294, #1298, #1326, #1327, #1328, #1330

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. Prepare a C3 feature whose spec states many rules, fields, and error codes.
2. Run preflight round one; it returns `PREFLIGHT: REVISIONS REQUIRED` with a set of missing-test defects.
3. Apply one planner revision that fixes exactly those defects, then run preflight again.
4. Observe that the next round reports a new, previously unreported set of missing tests.

Expected:
Preflight round one enumerates every spec rule, field, and error code, maps each to a named test row, and reports every unmapped item as a `PREFLIGHT-DEFECT:` line in that single round. After one revision that fixes the full list, round two returns `PREFLIGHT: ALL CLEAR` unless the revision itself introduced a defect.

Actual:
Observed on 2026-12-30 and 2026-12-31:

- #1294: four consecutive rounds each reported different missing tests (scheduling_mode pass-through, `-Mode` wording, AC-13 path scope, test-file size and working-tree read). Each round needed a new owner `extra_planner_revision` directive.
- #1298: three rounds. Round two found GIT_FAILED and detached-HEAD rows. Round three found the `Resolve-StandaloneWorktreeRunRecord` call rows and the parallel-checkpoint-root row. Round four, after a planner revision that was instructed to map every spec rule to a test first, found a detached-record planner-root row and missing `deferral` and `DONE` tokens for AC-23.
- #1326, #1327, #1328, #1330: two rounds plus an owner revision each, with new missing-test sets found every round (for #1328, six skill rules in P1-T10 after earlier rounds).

Every defect was a missing test for a stated requirement, not a design defect. The pattern repeated even when the planner was told to build a full spec-to-test map before returning.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `PREFLIGHT: REVISIONS REQUIRED` after each revision, with a new `PREFLIGHT-DEFECT:` set each time; preparation then halts with `blocked_reason: validator_failed`.


## Scope & Non-Goals
- In scope:
- Out of scope / non-goals:
- Explicitly excluded systems, integrations, or datasets:

## Root Cause Analysis
- Preflight appears to sample coverage rather than enumerate it: the executor reviews tasks and reports the first gaps it notices, so the gaps reported depend on the reading order and attention in that pass.
- The planner and the preflight executor do not share a deterministic definition of "requirement that needs a test". Neither produces an artifact listing every spec rule, field, and error code, so neither side can check completeness against the other.
- The at-most-one-return rule of `### Single-Pass Preflight` in the `atomic-plan-contract` skill assumes round one is complete; incremental reporting breaks that assumption.
- Files to inspect: `.claude/skills/atomic-plan-contract/SKILL.md` (Single-Pass Preflight), `.claude/agents/atomic-executor.md` and `.claude/agents/atomic-planner.md` (preflight and planning duties), their generator sources under `scripts/harness-generation/sources/`, and the Codex mirrors.


## Proposed Fix

### Design summary (what changes where):

### Boundaries and invariants to preserve:

### Dependencies or blocked work:

### Implementation strategy (what changes, not sequencing):
	
#### Files/modules to change:

#### Functions/classes/CLI commands impacted:

#### Data flow and validation changes:

#### Error handling and logging updates:

#### Rollback/feature-flag considerations (if applicable):

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

#### Required configuration keys and defaults:

#### Backward-compatibility expectations:

#### Performance constraints (latency/throughput/memory):

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
- Constraints (budget, performance, compatibility):
- External dependencies (services, libraries, releases):

## Data / API / Config Impact
- User-facing or API changes:
- Data or migration considerations:
- Logging/telemetry updates (if any):
- Compatibility notes (CLI flags, config schemas, versioning):

## Test Strategy
Seeded from issue:

- [ ] Add a requirement inventory as a plan artifact. The planner writes a machine-readable list of every spec rule, field, and error code (with spec line anchors), and maps each to the named test rows that cover it.
- [ ] Make preflight coverage exhaustive. Preflight first derives its own inventory from the spec independently, diffs it against the plan's inventory and test rows, and reports every unmapped or uncovered item in round one. It does not stop at the first gaps found.
- [ ] Add a deterministic validator check that every inventory entry maps to at least one test row present in the plan, so missing mappings are caught mechanically before the model preflight runs.
- [ ] Unit coverage areas: the inventory validator (complete, missing entry, entry without a test row, test row naming an unknown entry).
- [ ] Integration scenario to retest: re-run preparation of #1298 or #1328 from their recorded plans and confirm that one revision reaches `PREFLIGHT: ALL CLEAR`.
- [ ] Manual verification notes: compare round-one defect counts before and after the change on the same plan.

- Regression tests to add or update:
- Unit tests (pytest) for the fixed behavior and boundaries:
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
- Error handling and logging verification:
- Coverage impact and targets for changed lines/modules:
- Toolchain commands to run (format → lint → type-check → test):
- Manual validation steps (if required):


## Acceptance Criteria
- [ ] Repro steps now produce the expected behavior in all documented environments.
- [ ] Regression test(s) added and passing (list file path and test name).
- [ ] Edge cases and invalid inputs are handled with correct errors or fallbacks.
- [ ] No unintended behavior changes outside the defined scope.
- [ ] Required logs/telemetry updated and validated (if applicable).
- [ ] Performance constraints met or explicitly waived with rationale.
- [ ] Full toolchain pass completed (format → lint → type-check → test).
- [ ] Docs/config references updated to match the new behavior.

## Risks & Mitigations
- Technical or operational risks:
- Mitigations and rollbacks:

## Rollout & Follow-up
- Release/rollout steps:
- Post-fix monitoring or clean-up tasks:
- Links: issue, PRs, related docs
