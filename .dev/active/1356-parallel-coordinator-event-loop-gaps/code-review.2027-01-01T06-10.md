# Code Review: Parallel coordinator event loop gaps (#1356)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1356-parallel-coordinator-event-loop-gaps`
**Base Branch:** `origin/main` (merge base `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`)
**Head Branch:** `bug/parallel-coordinator-event-loop-gaps-1356` (`4a461a6fef19c9fca7d09fb2f1f97fb7ac4e1a92`, no pull request yet)
**Review Type:** Initial review

---

## Executive Summary

The branch changes 39 files. Nine are outside the feature folder: the skill, the agent, their two bundle copies, four test files, and the promotion record. No production code changes.

**What changed:**
The coordinator loop now has one table of 24 events with one reaction each, one background `sleep 1200` for the whole run, a lookup of each item's newest pull request by branch, an outside-merge procedure, a stopped-item rule, and an exit rule. The agent points to the skill.

The reviewer read the loop, kickoff, merge, conflict, slot, checkpoint, and completion sections and the agent in full, and compared the skill's table with the spec's by script: the 24 events are equal and in the same order, the recorded values are equal, and no backticked token is missing.

**Top 3 risks:**
1. The tests check text, not coordinator behavior. The first run with several items in flight is the real test. The spec states this.
2. Some events overlap for an item whose pull request was merged or closed outside the run (first finding).
3. A child that never returns keeps the run open. The timer makes this visible after 3 hours. The spec accepts this.

**PR readiness recommendation:** **Go** — no Blocker or Major finding. CI must pass at the pull request head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/skills/parallel-orchestrate/SKILL.md` | event table, CI rows (lines 308 to 311) and outside-merge and closed rows (lines 317 to 319); turn gap, lines 549 to 553 | The CI rows do not say that they apply only to an open pull request. An item whose pull request was merged outside, with green CI and a child that returned before its own gate passed, matches both "CI green or failed, child returned, its own CI gate ... not met" (re-delegate) and "Merged by someone else, child returned" (record, or list the work). A closed pull request with green CI also matches two rows. | State once that the CI rows apply to an open pull request, for example in the reaction of the first row. The skill has 8 bytes left in its budget of AC13, so shorten other text by the same amount. A follow-up is acceptable. | If the re-delegation row is chosen and no work is left over, a needless child run follows and the item could be stopped as `no_progress` instead of being recorded as merged. No work is lost, the report names the item, and a resume corrects it. The more specific row is the natural reading, and the table equals the approved spec. | Table read row by row against the observed case of PR #1353 |
| Info | `.claude/skills/parallel-orchestrate/SKILL.md` | merge step 3, lines 572 to 574 | The step still states the reaction to an expired merge confirmation, which the table also states. | None now. | The two statements agree, and existing tests pin the sentence. | T13 and the plan's disposition table |
| Info | `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` | T17 | `Get-EventTableProblem` also reports an unexpected event, but no negative case covers that branch. | Add a fourth case when the file is next edited. | The branch is used by T15 on the real table; only its failing path is untested. AC1 and the spec do not require it. | Lines 101 to 104 and 347 to 351 |

No Blocker or Major findings. No changed covered file reaches the 700-line tier.

---

## Implementation Audit

### Skill and agent text audit

#### What changed well

- The reactions moved into one table. Merge step 2, the `closed` outcome of step 3, and the checkpoint sentence now point to it or agree with it.
- A stopped item keeps `state: in_flight`. This keeps `/parallel-remove` with a disposition available and keeps conflicting neighbours held, which `decide_removal` and the per-edge barrier confirm.
- The left-over check starts at the merged `headRefOid`, so it is also correct after a squash merge, and a failed command is not read as an empty result.
- The merge conditions of step 2, the barrier, the remediation limits, and the background-only launch rule are unchanged in the diff.
- Removal of "Steps 2 to 5 apply to every item ..." loses no rule; the sweep bullet states it, and the task record discloses the edit.

#### API and safety notes

- The `sleep` grant adds one entry to a persona that already holds `git` and `gh`. `.claude/settings.json` and `validate-bash.ps1` contain no rule on `sleep`.

### Python implementation audit

#### What changed well

- Two parametrized tests, annotated and with docstrings, built on the existing in-memory state builder. No `Any`, suppression, or production change.

### TypeScript implementation audit

#### What changed well

- The cases mirror the Python values one for one and assert an empty error list.

### PowerShell implementation audit

#### What changed well

- The stop-hook cases run the real dispatch and mock only the two read seams, so they verify that the hook lets the coordinator end its turn.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- The contract suite, read in full. Most checks are limited to one section or text span.
- `evidence/regression-testing/fail-before.2027-01-01T04-39.md`: 17 failures on the unchanged text, equal to the plan's list.
- `evidence/regression-testing/pass-after.2027-01-01T05-13.md`: 28 passed.
- `artifacts/pester/pester-junit.xml` of the final run: all 28 contract results and the 3 stop-hook results passed.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process.
- **Isolation:** one rule per test; in-memory checkpoints.
- **Speed:** text matching over four files.
- **Diagnostics:** each failure names the missing text and the copy.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the leak scan reports 0 failures |
| No unsafe subprocess or command construction | PASS | No executable code changed |
| Input validation at boundaries | N/A | No executable code changed |
| Error handling remains explicit | PASS | Every stop has a named reason in `completed_steps` and in the report |
| Configuration / path handling is safe | PASS | No configuration file changed |
| Merge authority unchanged | PASS | The coordinator merges only under the step 2 conditions and never while the child runs |

---

## Research Log

No external research was required.

---

## Verdict

The text implements the spec, both copies are identical, and the tests fail before and pass after the change. The Minor finding can be fixed on this branch or in a follow-up. The change is ready for a pull request.
