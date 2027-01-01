# Feature Audit: parallel coordinator blocks on one child (#1287)

- Reviewer: feature-review agent
- Audit date: 2027-01-01 (UTC)
- Work mode: `full-bug` (from `issue.md`); the acceptance-criteria source is `spec.md`

## Scope and Baseline

- Base branch: `main`, merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`.
- Head: `f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6`, branch `bug/parallel-coordinator-blocks-on-one-child-1287`, pull request #1352.
- Scope: the full branch diff against the merge base.
- Baseline behavior: no parallel surface defines an event loop, and the turn-gap and step 3 text prescribe inline waits on one item. The new suite fails 13 of 14 tests on that tree (evidence/regression-testing/fail-before.2026-12-31T23-26.md).

## Acceptance Criteria Inventory

### Acceptance criteria

- spec.md `## Acceptance Criteria`, AC1 to AC16 (16 items). None depends on a CI result. All were marked as delivered at the head; each was evaluated again here.

## Acceptance Criteria Evaluation

Test names refer to `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`; its passing run is evidence/regression-testing/pass-after.2027-01-01T00-01.md. The reviewer also read the cited text in the diff.

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC1 | Every spawn and re-delegation names `run_in_background: true`; no foreground `Agent` call | PASS | R1, turn gap, step 3, and the merge-conflict section carry it; T1, T3 |
| AC2 | Loop runs until every non-withdrawn item is terminal; terminal states named | PASS | R2 names all five values; T4 |
| AC3 | The four event sources are named | PASS | R3 items 1 to 4; T5 |
| AC4 | Every event re-reads every `pr_open` or `ci_green` item and merges each that qualifies; procedure runs inside the loop | PASS | R4 and the handler paragraph of the merge section; T6 |
| AC5 | Slot refill is triggered by the per-event sweep | PASS | Slot-filling text; T7 |
| AC6 | Short foreground commands; messages handled before the next wait | PASS | R5; T8 |
| AC7 | No foreground wait on one item; waits are bounded background commands; per-event re-reads | PASS | R6, turn gap, step 3; the removed phrases are absent; T9. Observation CR-2 notes that the bound has no stated value |
| AC8 | No finish while an item is non-terminal; a wake source stays armed | PASS | R7 in skill and agent; T2, T10. Observation CR-1 notes the undefined outcome for items that cannot progress |
| AC9 | `next_step: event_loop`; no `await_item_` | PASS | R8 in skill and agent; reviewer search found no match; T11 |
| AC10 | Resume re-derives durable state, re-arms watchers, re-enters the loop | PASS | R9 and agent startup step 4; T12 |
| AC11 | 90-minute bound measured from the recorded enqueue time at each re-read | PASS | Step 3 text; T13 |
| AC12 | Source and bundle copies byte-identical | PASS | Reviewer `cmp` of both pairs; T14; `test_push_down_claude_resource_contracts.py` passed in evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md |
| AC13 | Recorded failing and passing runs | PASS | evidence/regression-testing/fail-before.2026-12-31T23-26.md (13 failed) and pass-after.2027-01-01T00-01.md (14 passed) |
| AC14 | Only `###` headings added; named suites pass unmodified | PASS | Diff adds two `###` headings and no other heading; no existing test file is in the diff; evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md |
| AC15 | No hook, script, validator, schema, rule, settings, or `tools:` change; excluded files untouched; no generator drift | PASS | Reviewer `git diff --stat`; evidence/qa-gates/scope-and-mirror.2027-01-01T00-19.md |
| AC16 | PowerShell toolchain passes in one clean pass; file under 500 lines | PASS | evidence/qa-gates/final-qc-static-powershell.2027-01-01T00-06.md (258 lines, 0 findings), evidence/qa-gates/pester-final.2027-01-01T00-18.md |

## Scope Boundary Check

- Changed files outside the feature folder: the two skill copies, the two agent copies, and the new suite, as listed in `spec.md`.
- Issue #1293 (adopting an externally launched child) stays out of scope, and the skill text says so.

## Summary

- PASS: 16
- PARTIAL: 0
- FAIL: 0
- UNVERIFIED: 0
- Recommendation: ready for merge once the item's orchestrator run joins this review with a successful CI green gate at the head. Open a follow-up issue for CR-1.

## Acceptance Criteria Check-off

- Newly marked by this review: none.
- Confirmed PASS and already marked in spec.md: AC1 to AC16.
- Not met: none.

### Acceptance Criteria Status

- Source: `.dev/active/1287-parallel-coordinator-blocks-on-one-child/spec.md`
- Total AC items: 16
- Checked off (delivered): 16
- Remaining (unchecked): 0
- Items remaining: none
