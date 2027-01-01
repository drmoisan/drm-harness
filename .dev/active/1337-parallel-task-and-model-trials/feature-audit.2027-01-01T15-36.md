# Feature Audit: Parallel task and model trials (#1337)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main`
**Head Branch:** `feature/parallel-task-and-model-trials-1337`
**Work Mode:** `full-feature`
**Audit Type:** First acceptance review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/parallel-task-and-model-trials-1337` (commit `b40bb982456c9f6b369c957f45f96209ba68099e`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284` (2027-01-01T06:26:20-05:00), which is also the head of `origin/main`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and reviewer checks at the head
- **Feature folder used:** `.dev/active/1337-parallel-task-and-model-trials`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Base note:** the local branch `main` is older than `origin/main`. The merge base with `origin/main` was used.
- **Scope note:** full branch diff, 61 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (15 criteria)
- `user-story.md` (6 criteria)

### Acceptance criteria

1. AC-1: Both trials are off by default. Pester unit tests show that an absent `task_trials`, JSON `false`, `null`, a string, a number, and a malformed object each make `Check` and `Slice` exit 3 and call no writer.
2. AC-2: A disabled run behaves as today. Pester gate tests show the same decision with each disabled value as with no key, and the same deny text when the key is absent. A skill contract test shows that the trial section applies only when the key is present.
3. AC-3: Trial A refuses tasks that share a file, a generated output, or a dependency. Pester unit tests cover each Trial A refusal code and one accepted group.
4. AC-4: Trial A refuses a task that exceeds the production-file limit, counting bundle copies. Pester unit tests cover the limit and the first value above it.
5. AC-5: When one executor fails and the other succeeds, `Settle` lists the successful branch for merging and the failed task as a fallback. Pester unit tests with an injected process runner cover this, a dirty worktree, a branch without commits, and an undeclared write.
6. AC-6: A failed merge or an interruption falls back to sequential execution without losing committed work. A skill contract test requires the conditional abort, the kept earlier merge, the kept trial branch, sequential completion, and the recovery rules, and confirms that the section gives no reset, rebase, forced-push, or branch-deletion command. Pester unit tests show that `Settle -Resume` decides merged tasks from Git, and that it works when no worktree or branch exists.
7. AC-7: Trial B is never used when a complexity floor signal applies. Pester unit tests read the floor signals from the routing catalog, set each one in turn, and expect `TRIAL_FLOOR_SIGNAL`. Missing, extra, and non-boolean signals are also refused.
8. AC-8: Trial B accepts a routine task only when its resolved model is faster than the normal one. Pester unit tests cover an accepted documentation task, an accepted bundle-copy task, a non-routine task, and a model that is not faster.
9. AC-9: The gate leg allows a Write, a `git -C` commit, and a launcher command in a listed trial worktree when every condition holds. Pester gate tests cover each call type.
10. AC-10: The gate leg keeps the deny when any condition fails. Pester tests negate each condition separately, check the suffix code, and show that a reader error leaves today's deny text. They deny a command chained with a session-root segment in each order.
11. AC-11: Each trial produces a comparison report with time, queue time, usage, conflicts, fallbacks, and rework. Pester unit tests render a record for each trial with trial and non-trial delegations, and show a missing figure as `not recorded`.
12. AC-12: The checkpoint validators accept a checkpoint with `task_trials`. Python, Pester, and Jest tolerance tests cover valid and malformed values.
13. AC-13: Mirrored files match their sources, and the new hook is in the pack manifest. The parity, manifest, and brief contract tests pass.
14. AC-14: The pull request description states the preimplementation gate change. PR-dependent: verified by reading the pull request body after the pull request exists and before the merge.
15. AC-15: Normal tasks before and between trials run from their own slice, and a trial starts only after every earlier task and phase gate is closed. Pester unit tests cover the accepted and refused task lists and the preamble of each kind of slice. A skill contract test requires the order, the check-off by the orchestrator, and the master plan for the remaining tasks.
16. Without a kickoff line, neither trial runs and the run behaves as it does today.
17. Tasks that share a file, a generated output, or a dependency are not run in parallel.
18. After a merge conflict or a failed task, the work is completed in sequence and no committed work is lost.
19. A task with a complexity floor signal never runs on the faster model.
20. Each trial's report shows time, queue time, usage, conflicts, fallbacks, and rework, and marks missing figures as `not recorded`.
21. The pull request tells the owner that an enforcement hook changed, and why. PR-dependent: checked after the pull request exists and before the merge.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-1 | PASS | R-001, R-002, R-041, R-077, and R-078; tests read | read tests; JUnit report |  |
| 2 | AC-2 | PASS | R-052 and R-061; tests read | read tests; JUnit report |  |
| 3 | AC-3 | PASS | R-011 to R-020; tests read, one case for each refusal code | read tests; JUnit report |  |
| 4 | AC-4 | PASS | R-018; three and four files, with bundle copies | read tests; JUnit report |  |
| 5 | AC-5 | PASS | R-030 to R-033 and R-043; tests read | read tests; JUnit report |  |
| 6 | AC-6 | PARTIAL | R-062, R-063, R-079, R-080, R-082, and R-086 pass; reviewer call of `Get-TaskTrialNextStep` and `Get-TaskTrialSliceDecision` | in-memory reviewer probe | F2: for a task in both trials, the generated steps order a check-off before the merge. After a conflict the task is not completed in sequence |
| 7 | AC-7 | PASS | R-022 and R-023; cases come from the catalog | read tests; JUnit report |  |
| 8 | AC-8 | PASS | R-024 and R-026 to R-028; tests read | read tests; JUnit report |  |
| 9 | AC-9 | PASS | R-048 and PF-008; each call type allowed | read tests; JUnit report |  |
| 10 | AC-10 | PARTIAL | R-049 to R-051, R-053, R-083, and R-084 pass; reviewer probe of the gate decision | in-memory reviewer probe | F1: a redirection that repeats a quoted commit message is allowed |
| 11 | AC-11 | PASS | R-035 to R-039; tests read | read tests; JUnit report |  |
| 12 | AC-12 | PASS | R-067 to R-069; tests read in three languages | read tests; JUnit report |  |
| 13 | AC-13 | PASS | R-057, R-058, R-060, and R-065; reviewer `cmp` and generator check | cmp; Invoke-HarnessGeneration.ps1 -Check |  |
| 14 | AC-14 | UNVERIFIED | No pull request exists | gh run list; no pull request | PR-dependent by its own text |
| 15 | AC-15 | PASS | R-073, R-075, R-076, R-085, and PF-005; tests read | read tests; JUnit report |  |
| 16 | User story 1 | PASS | AC-1 and AC-2 | as for the named criteria |  |
| 17 | User story 2 | PASS | AC-3 | as for the named criteria |  |
| 18 | User story 3 | PARTIAL | AC-5 and AC-6; F2 for a task in both trials | as for the named criteria |  |
| 19 | User story 4 | PASS | AC-7 | as for the named criteria |  |
| 20 | User story 5 | PASS | AC-11 | as for the named criteria |  |
| 21 | User story 6 | UNVERIFIED | PR-dependent | as for the named criteria |  |

### Requirement test inventory

The reviewer compared every `TEST:` row of the plan with the JUnit report of the final run. Each Pester test that a row names exists in a trial suite and passed. The rows that name whole suites, pytest tests, or a Jest test name files that exist, and those suites have 0 failures. The tests assert their requirement, with two gaps:

- R-084 requires that a redirection is not allowed. Its test has six redirection cases, but none of the class in F1.
- R-074 requires complete `next` steps for each result. Its test checks only the place of work for a task in both trials, so it does not detect F2.

Both `NO-TEST:` reasons hold: R-070 depends on the pull request, and R-071 depends on figures that only the harness supplies. The row for R-051 in the reconciliation record names a wrong file (Minor, code review).

---

## Summary

**Overall Feature Readiness:** PARTIAL

**Criteria summary:**
- **PASS:** 16 criteria
- **PARTIAL:** 3 criteria
- **UNVERIFIED:** 2 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. AC-10: the gate leg allows a commit command with a redirection in one input class (F1).
2. AC-6 and user story 3: the steps for a task in both trials order a check-off before the merge (F2).
3. AC-14 and user story 6 wait for the pull request. This is expected and needs no correction.

**Recommended follow-up verification steps:**

1. Correct F1 and F2 and repeat the gate, plan, and command suites.
2. Write the gate change into the pull request description, and read it before the merge.
3. Confirm the required CI checks at the pull request head.

---

## Acceptance Criteria Check-off

The executor had checked AC-6, AC-10, and user story 3. This review set them back to `[ ]`, because they are PARTIAL. The criterion text is unchanged. No criterion was newly checked. The remediation executor checks the three again after their verification.

### Acceptance Criteria Status

- Source: `.dev/active/1337-parallel-task-and-model-trials/spec.md` and `.dev/active/1337-parallel-task-and-model-trials/user-story.md`
- Total AC items: 21
- Checked off (delivered): 16
- Remaining (unchecked): 5
- Items remaining: AC-6, AC-10, AC-14, user story 3, and user story 6

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 15 | 12 | 3 | AC-6 and AC-10 PARTIAL; AC-14 waits for the pull request |
| `user-story.md` | 6 | 4 | 2 | Item 3 PARTIAL; item 6 waits for the pull request |
