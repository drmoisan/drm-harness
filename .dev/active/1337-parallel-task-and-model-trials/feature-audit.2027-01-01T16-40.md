# Feature Audit: Parallel task and model trials (#1337)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main`
**Head Branch:** `feature/parallel-task-and-model-trials-1337`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance re-audit after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/parallel-task-and-model-trials-1337` (commit `413d46b71b5378ffd4b4a42a65a4597f8babc4e3`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284`, which is also the head of `origin/main` after a fetch during this review
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and reviewer checks at the head
- **Feature folder used:** `.dev/active/1337-parallel-task-and-model-trials`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Scope note:** full branch diff, 75 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (15 criteria)
- `user-story.md` (6 criteria)

### Acceptance criteria

The full text is in the source files and did not change in this branch state. Each line gives the first sentence.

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
| 1 | AC-1 | PASS | R-001, R-002, R-041, R-077, R-078 | JUnit report; code read |  |
| 2 | AC-2 | PASS | R-052, R-061 | JUnit report; gate suite read |  |
| 3 | AC-3 | PASS | R-011 to R-017, R-019, R-020 | JUnit report; code read |  |
| 4 | AC-4 | PASS | R-018 | JUnit report; code read |  |
| 5 | AC-5 | PASS | R-030 to R-033, R-043 | final test run; code read |  |
| 6 | AC-6 | PASS | R-062, R-063, R-079, R-080, R-082, R-086, and R-107 to R-111; the grouped steps and both skill sentences were read | JUnit report; diff read | F2 is corrected |
| 7 | AC-7 | PASS | R-022, R-023 | JUnit report; code read |  |
| 8 | AC-8 | PASS | R-024, R-026 to R-028 | JUnit report; code read |  |
| 9 | AC-9 | PASS | R-048, PF-008 | JUnit report; gate suite read |  |
| 10 | AC-10 | PARTIAL | R-049 to R-051, R-053, R-083, R-084, and R-101 to R-106 pass | code trace in the code review; not executed | F1 is corrected. F3: two commands separated by an escaped backslash and a line break are allowed as one, and an escaped absolute path outside W is not declined |
| 11 | AC-11 | PASS | R-035 to R-039 | JUnit report; code read |  |
| 12 | AC-12 | PASS | R-067 to R-069 | final test run |  |
| 13 | AC-13 | PASS | R-057, R-058, R-060, R-065, R-106, R-112; reviewer `cmp` of every mirrored pair | cmp |  |
| 14 | AC-14 | UNVERIFIED | No pull request exists | none | PR-dependent by its own text |
| 15 | AC-15 | PASS | R-073, R-075, R-076, R-085, PF-005 | JUnit report; code read |  |
| 16 | User story 1 | PASS | AC-1 and AC-2 | as for the named criteria |  |
| 17 | User story 2 | PASS | AC-3 | as for the named criteria |  |
| 18 | User story 3 | PASS | AC-5 and AC-6 | as for the named criteria | F2 is corrected |
| 19 | User story 4 | PASS | AC-7 | as for the named criteria |  |
| 20 | User story 5 | PASS | AC-11 | as for the named criteria |  |
| 21 | User story 6 | UNVERIFIED | PR-dependent | as for the named criteria |  |

### Requirement test inventory

The first review compared every `TEST:` row of the plan with the JUnit report of the final run. Those tests still exist, and the suites that changed since then passed in the remediation gate. This review checked the rows R-101 to R-112 of the remediation plan: each named test exists, asserts its requirement, and passed. One gap remains: R-083 and R-084 require that a chained command and an operand outside W are denied, and their tests have no case with a backslash (F3).

Both `NO-TEST:` reasons of the first plan still hold.

---

## Summary

**Overall Feature Readiness:** PARTIAL

**Criteria summary:**
- **PASS:** 18 criteria
- **PARTIAL:** 1 criterion
- **UNVERIFIED:** 2 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. AC-10: the gate leg misreads a backslash (F3).
2. AC-14 and user story 6 wait for the pull request. This is expected and needs no correction.

**Recommended follow-up verification steps:**

1. Correct F3, prove each new case before the correction, and repeat the gate suite.
2. Write the gate change into the pull request description, and read it before the merge.
3. Confirm the required CI checks at the pull request head.

---

## Acceptance Criteria Check-off

The remediation executor had checked AC-10 again. This review set it back to `[ ]`, because it is PARTIAL. AC-6 and user story 3 stay checked. No criterion was newly checked, and no criterion text changed.

### Acceptance Criteria Status

- Source: `.dev/active/1337-parallel-task-and-model-trials/spec.md` and `.dev/active/1337-parallel-task-and-model-trials/user-story.md`
- Total AC items: 21
- Checked off (delivered): 18
- Remaining (unchecked): 3
- Items remaining: AC-10, AC-14, and user story 6

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 13 | 2 | AC-10 PARTIAL; AC-14 waits for the pull request |
| `user-story.md` | 6 | 5 | 1 | Item 6 waits for the pull request |
