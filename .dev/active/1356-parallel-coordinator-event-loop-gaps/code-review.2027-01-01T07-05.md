# Code Review: Parallel coordinator event loop gaps (#1356)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1356-parallel-coordinator-event-loop-gaps`
**Base Branch:** `origin/main` (merge base `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`)
**Head Branch:** `bug/parallel-coordinator-event-loop-gaps-1356` (`752eb301667fee431408b467706295b43c64c47e`, no pull request yet)
**Review Type:** Second full review, after the head changed from `4a461a6fe`

---

## Executive Summary

The branch changes 45 files. Nine are outside the feature folder: the skill, the agent, their two bundle copies, four test files, and the promotion record. No production code changes.

**What changed:**
The coordinator loop has one table of 24 events with one reaction each, one background `sleep 1200` for the whole run, a lookup of each item's newest pull request by branch, an outside-merge procedure, a stopped-item rule, and an exit rule. The agent points to the skill.

**What changed since the review of `4a461a6fe`:**
The first table row now reads "The CI rows apply while it is open." The turn-gap re-delegation now applies only to an open pull request. The matching row of `spec.md` has the same wording, and T16 and T26 check both texts. This resolves the Minor finding of that review: a merged or closed pull request with green CI now matches one row only.

The reviewer read the loop, kickoff, merge, slot, and checkpoint text and the agent at the head. A script compared the table of the skill with the table of the spec: 24 events each, equal and in the same order, equal recorded values, and no missing backticked token.

**Top 3 risks:**
1. The tests check text, not coordinator behavior. The first run with several items in flight is the real test. The spec states this.
2. The full suites ran before the last commit (first finding). CI on the pull request head is the first full run on this tree.
3. A child that never returns keeps the run open. The timer makes this visible after 3 hours. The spec accepts this.

**PR readiness recommendation:** **Go** — no Blocker or Major finding. CI must pass at the pull request head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `evidence/other/task-check.review-followup.2027-01-01T06-46.md` | whole record | The last commit changes the skill, its bundle copy, and the contract suite after the final QA loop. Only a task check followed. Task [P3-T5] of the plan states that a fix outside `evidence/` restarts at [P3-T1]. | No local rerun is needed before the pull request. Treat the CI run on the pull request head as the full run, and do not merge without it. | The change is two sentences of Markdown, one table cell of the spec, and two test assertions. The cadence contract ends a light remediation cycle with task checks only, which is the closest matching case. The selection covers the suites that read the skill, and the reviewer repeated the static checks and a wider Pester selection at the head. | `git show 752eb3016`; reviewer runs in the policy audit, section 6 |
| Minor | `evidence/qa-gates/size-and-scope.2027-01-01T06-05.md` | size and line tables | The record describes head `30a5e796e`: skill +3492 bytes, contract suite 498 lines, 38 paths. At the head the values are +3499 bytes, 499 lines, and 45 paths. The newer size is recorded only in `evidence/other/`. | Add a newly stamped size record under `evidence/qa-gates/`. A follow-up commit of records is sufficient. | AC13 names `evidence/qa-gates/` as the location. The limit of 3500 bytes still holds, with 1 byte left. | `git cat-file -s` at the merge base and at the head: 112691 and 116190; 30850 and 30436 |
| Info | `.claude/skills/parallel-orchestrate/SKILL.md` | event table, lines 317 and 322 | A re-delegated child can return with the same head and gate result while its pull request was merged by someone else and no work is left over. The row for "without progress" and the row for the outside merge both match. | None now. State the order of the two rows when the text is next edited. | The precedence statement of the "without progress" row covers only a second re-delegation, so recording the merge is the natural reading. A wrong choice stops the item with a report, loses no work, and a resume corrects it. | Table read row by row |
| Info | `.claude/skills/parallel-orchestrate/SKILL.md` | merge step 3, lines 572 to 574 | The step still states the reaction to an expired merge confirmation, which the table also states. | None now. | The two statements agree, and existing tests pin the sentence. | T13 and the plan's disposition table |
| Info | `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` | T17 | `Get-EventTableProblem` also reports an unexpected event, but no negative case covers that branch. | Add a fourth case when the file is next edited. | T15 uses the branch on the real table; only its failing path is untested. AC1 and the spec do not require it. | Helper `Get-EventTableProblem` and the three T17 cases |

No Blocker or Major findings. No changed covered file reaches the 700-line tier.

---

## Implementation Audit

### Skill and agent text audit

#### What changed well

- The reactions are in one table. Merge step 2, the `closed` outcome of step 3, and the checkpoint sentence point to it or agree with it.
- The follow-up correction limits the CI rows at one place and the turn gap at the other place that starts a re-delegation, so the two sections agree.
- A stopped item keeps `state: in_flight`. `/parallel-remove` accepts that state with a disposition, and conflicting neighbours stay held by the per-edge barrier.
- No hook and no validator counts in-flight items against `max_concurrency`, so the released slot of a stopped item is not contradicted by a mechanical check.
- The left-over check starts at the merged `headRefOid`, and a failed command is not read as an empty result.
- The merge conditions of step 2, the barrier, the remediation limits, and the background-only launch rule are unchanged in the diff.

#### API and safety notes

- The `sleep` grant adds one entry to the tools list of the agent. `.claude/settings.json` is unchanged.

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

- The contract suite, read in full at the head.
- `evidence/regression-testing/fail-before.2027-01-01T04-39.md` and `pass-after.2027-01-01T05-13.md`: 17 of 28 failed on the unchanged text; 28 passed after the change.
- `evidence/regression-testing/fail-before.review-followup.2027-01-01T06-46.md` and `pass-after.review-followup.2027-01-01T06-46.md`: T16 and T26 failed on the earlier text; 28 passed after the correction.
- The reviewer's own Pester run at the head; see section 6 of the policy audit.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or process.
- **Isolation:** one rule per test; in-memory checkpoints.
- **Speed:** text matching over four files.
- **Diagnostics:** each failure names the missing text and the copy.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the reviewer's leak scan at the head reports 0 failures |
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

The text implements the spec, both copies are identical, and the tests fail before and pass after each change. Both Minor findings concern records and run timing, not the delivered text. The change is ready for a pull request.
