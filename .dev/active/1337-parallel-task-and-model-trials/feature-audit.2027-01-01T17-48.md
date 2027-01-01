# Feature Audit: Parallel task and model trials (#1337)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main`
**Head Branch:** `feature/parallel-task-and-model-trials-1337`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance re-audit after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/parallel-task-and-model-trials-1337` (commit `e2ce874726b318c0ec1c4b6db4956707402551a1`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284`, which is also the head of `origin/main` after a fetch during this review
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and reviewer checks at the head
- **Feature folder used:** `.dev/active/1337-parallel-task-and-model-trials`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Scope note:** full branch diff, 92 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (15 criteria)
- `user-story.md` (6 criteria)

### Acceptance criteria

The full text is in the source files. Cycle 2 changed no criterion text. Each line gives the first sentence.

1. AC-1: Both trials are off by default.
2. AC-2: A disabled run behaves as today.
3. AC-3: Trial A refuses tasks that share a file, a generated output, or a dependency.
4. AC-4: Trial A refuses a task that exceeds the production-file limit, counting bundle copies.
5. AC-5: When one executor fails and the other succeeds, `Settle` lists the successful branch for merging and the failed task as a fallback.
6. AC-6: A failed merge or an interruption falls back to sequential execution without losing committed work.
7. AC-7: Trial B is never used when a complexity floor signal applies.
8. AC-8: Trial B accepts a routine task only when its resolved model is faster than the normal one.
9. AC-9: The gate leg allows a Write, a `git -C` commit, and a launcher command in a listed trial worktree when every condition holds.
10. AC-10: The gate leg keeps the deny when any condition fails. Pester tests negate each condition separately, check the suffix code, and show that a reader error leaves today's deny text. They deny a command chained with a session-root segment in each order.
11. AC-11: Each trial produces a comparison report with time, queue time, usage, conflicts, fallbacks, and rework.
12. AC-12: The checkpoint validators accept a checkpoint with `task_trials`.
13. AC-13: Mirrored files match their sources, and the new hook is in the pack manifest.
14. AC-14: The pull request description states the preimplementation gate change. PR-dependent.
15. AC-15: Normal tasks before and between trials run from their own slice, and a trial starts only after every earlier task and phase gate is closed.
16. Without a kickoff line, neither trial runs and the run behaves as it does today.
17. Tasks that share a file, a generated output, or a dependency are not run in parallel.
18. After a merge conflict or a failed task, the work is completed in sequence and no committed work is lost.
19. A task with a complexity floor signal never runs on the faster model.
20. Each trial's report shows time, queue time, usage, conflicts, fallbacks, and rework, and marks missing figures as `not recorded`.
21. The pull request tells the owner that an enforcement hook changed, and why. PR-dependent.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-1 | PASS | R-001, R-002, R-041, R-077, R-078 | gate evidence; code read |  |
| 2 | AC-2 | PASS | R-052, R-061 | JUnit report; gate suite read |  |
| 3 | AC-3 | PASS | R-011 to R-017, R-019, R-020 | gate evidence; code read |  |
| 4 | AC-4 | PASS | R-018 | gate evidence; code read |  |
| 5 | AC-5 | PASS | R-030 to R-033, R-043 | final test run; code read |  |
| 6 | AC-6 | PASS | R-062, R-063, R-079, R-080, R-082, R-086, and R-107 to R-111 | gate evidence; skill section and steps read |  |
| 7 | AC-7 | PASS | R-022, R-023 | gate evidence; code read |  |
| 8 | AC-8 | PASS | R-024, R-026 to R-028 | gate evidence; code read |  |
| 9 | AC-9 | PASS | R-048, PF-008, R-207, R-208 | JUnit report; gate suite read |  |
| 10 | AC-10 | PASS | R-049 to R-051, R-053, R-083, R-084, R-101 to R-106, R-201 to R-206, PF-201 | JUnit report; gate suite and predicate read | F3 is corrected. The Minor row of the code review (`--author -m`) has no effect outside W and does not change this result |
| 11 | AC-11 | PASS | R-035 to R-039 | gate evidence; code read |  |
| 12 | AC-12 | PASS | R-067 to R-069 | final test run |  |
| 13 | AC-13 | PASS | R-057, R-058, R-060, R-065, R-209; reviewer `cmp` of every mirrored pair | cmp |  |
| 14 | AC-14 | UNVERIFIED | No pull request exists | none | PR-dependent by its own text |
| 15 | AC-15 | PASS | R-073, R-075, R-076, R-085, PF-005 | gate evidence; code read |  |
| 16 | User story 1 | PASS | AC-1 and AC-2 | as for the named criteria |  |
| 17 | User story 2 | PASS | AC-3 | as for the named criteria |  |
| 18 | User story 3 | PASS | AC-5 and AC-6 | as for the named criteria |  |
| 19 | User story 4 | PASS | AC-7 | as for the named criteria |  |
| 20 | User story 5 | PASS | AC-11 | as for the named criteria |  |
| 21 | User story 6 | UNVERIFIED | No pull request exists | none | PR-dependent by its own text |

### Requirement test inventory

The earlier reviews checked the rows of the plan and of cycle 1. This review checked the rows of cycle 2 against the suite and the JUnit report of the latest gate: R-201 to R-209 and PF-201 each name an existing test that asserts the requirement, and all 16 tests of the suite passed. The gap that the second review named for R-083 and R-084 is closed.

R-210 has the reason `NO-TEST: the feature spec has no contract suite`. It holds. The reviewer read the spec section against the file header and found no contradiction.

---

## Summary

**Overall Feature Readiness:** PASS, with two criteria that wait for the pull request

**Criteria summary:**
- **PASS:** 19 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria
- **FAIL:** 0 criteria

**Open items:**

1. AC-14 and user story 6 wait for the pull request. This is expected and needs no correction.

**Recommended follow-up verification steps:**

1. Write the gate change and its reason into the pull request description, and read it before the merge.
2. Confirm the required CI checks at the pull request head. The PowerShell job failed on `main` at the merge base.

---

## Acceptance Criteria Check-off

The executor had checked AC-10 again after cycle 2. This review confirms it. No check box and no criterion text was changed by this review.

### Acceptance Criteria Status

- Source: `.dev/active/1337-parallel-task-and-model-trials/spec.md` and `.dev/active/1337-parallel-task-and-model-trials/user-story.md`
- Total AC items: 21
- Checked off (delivered): 19
- Remaining (unchecked): 2
- Items remaining: AC-14 and user story 6

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 14 | 1 | AC-14 waits for the pull request |
| `user-story.md` | 6 | 5 | 1 | Item 6 waits for the pull request |
