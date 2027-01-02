# Feature Audit: Hook reader joins lines after an escaped backslash (#1367)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
**Base Branch:** `origin/main`
**Head Branch:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367`
**Work Mode:** `full-bug`
**Audit Type:** Second acceptance audit, after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367` (commit `b6cb41d20859d4bd0749522a7ebc82b34fc0488b`, pull request #1374)
- **Merge base:** `633d0cbb45a65eacdcf48aa5bffe05cdf7284954`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and decision probes at the merge base and the head
- **Feature folder used:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
- **Requirements source:** `spec.md` version 1.0
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 106 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (25 criteria; AC-1 to AC-15 and AC-39 are withdrawn there)

### Acceptance criteria

The full text is in `spec.md`.

1. AC-16: The full PowerShell suite passes. No test file of `main` is changed, except under the exception stated under Existing test files, with the reason recorded, and ...
2. AC-17: Each of the 14 copies under Files to Change equals its bundle copy, the command helper and the direct helper are byte-identical in the four directories, and ...
3. AC-18: For every changed production file, line coverage is at least 85% for each measured copy and does not drop from the baseline, and every changed executable line ...
4. AC-19: The branch diff changes no production file other than the 14 copies, adds no production file, and changes no settings permission, hook registration, manifest, ...
5. AC-20: The required CI checks, including the PowerShell tests on Windows and Linux where CI runs them, pass on the pull request head.
6. AC-21: In the recorded comparison of `main` and the changed code, for the full decisions of the merge gate and the direct leg in both runtimes and of the pull request ...
7. AC-22: In both runtimes, the merge gate denies a text with two actions for every kind of action listed under G1, including two mutation fields in one GraphQL call, ...
8. AC-23: In both runtimes, the merge gate denies a merge of 99 and a merge of 12 in both orders with each separator listed under G1.
9. AC-24: In both runtimes, the merge gate denies two merges in each wrapped form listed under G1.
10. AC-25: In both runtimes, the merge gate denies a merge together with a `--disable-auto` command in both orders.
11. AC-26: In both runtimes, a denial under G1 has a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each merge must ...
12. AC-27: In both runtimes, a text that the review guard denies keeps the reason of the review guard when it also holds more than one merge.
13. AC-28: In both runtimes, each merge gate row in the table Commands that stay admitted is admitted when the session proves pull request 99.
14. AC-29: In both runtimes, each G1 row in the table Commands newly denied is denied.
15. AC-30: In both runtimes, `$GH pr merge 99 --merge` and `gh pr merge 99 --merge # it's the merge` are denied with a reason that starts with `EPIC_MERGE_GATE_BLOCKED: ...
16. AC-31: In both runtimes, each G3 text in the table Commands newly denied is denied with a reason of the direct leg. For a merge or pull the stage may differ from the ...
17. AC-32: In both runtimes, each direct leg text in the table Commands that stay admitted is admitted.
18. AC-33: The existing tests of the planner fan-in route of #1331 pass unchanged in both runtimes.
19. AC-34: The pull request author gate denies each G4 text in the table Commands newly denied, when the first command alone is admitted, with a reason that starts with ...
20. AC-35: The pull request author gate admits each of its rows in the table Commands that stay admitted when the single command is admissible.
21. AC-36: In both runtimes, the texts N1, N3, N4, M1, and M3 are denied by the full merge gate decision.
22. AC-37: For each of G1 to G4, including the push cases of G3, the denial cases that `main` admits fail against the gate files of `main` with the unchanged reader, and ...
23. AC-38: In both runtimes, by the direct leg and by the full merge gate, a push to `main` from `/int` is denied with the stage X reason in each of these texts: (a) ...
24. AC-40: In every directory that holds them, `hook-command-payload.ps1`, `enforce-orchestration-preimplementation-gate-classify.ps1`, `test-execution-command-form.ps1`, ...
25. AC-41: In both runtimes, `gh pr merge 99 --merge`, alone in its command, stays admitted under the existing evidence conditions, and the same merge of 12 stays denied.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-16 | PASS | JUnit report: 39627 tests, 0 failures; the two changed test files of main read in the diff; no file of the not-writable list changed | existing full-run reports; suite or diff read |  |
| 2 | AC-17 | PASS | SHA-256 comparison and logical line counts by the reviewer: 281, 692, 499, 477, and 410 lines | sha256sum |  |
| 3 | AC-18 | PASS | Coverage report of CI run 53273203759 against baseline CI run 53255454025: every measured copy has at least 93.15% lines, none is below its baseline, and all 119 changed executable lines are covered | gh run download and a recount | Met at the reviewed head. The box stays open for step S9 |
| 4 | AC-19 | PASS | Branch diff: 14 gate copies and eight test files outside the feature folder | git diff --name-status |  |
| 5 | AC-20 | PASS | All checks passed at the reviewed head, including CI Required Gate and the PowerShell jobs on Windows and Linux | gh pr checks | Met at the reviewed head. Later commits need their own result; the box stays open for step S9 |
| 6 | AC-21 | PASS | decision-comparison.2027-01-02T08-09.md with its control files, the code structure, and the independent probes in Appendix B of the policy audit | in-memory decision probes | 0 texts change from denied to allowed |
| 7 | AC-22 | PASS | MultipleMerge suites of both runtimes (MM-01) | existing full-run reports; suite or diff read |  |
| 8 | AC-23 | PASS | MultipleMerge suites of both runtimes (MM-02) | existing full-run reports; suite or diff read |  |
| 9 | AC-24 | PASS | MultipleMerge suites of both runtimes (MM-03) | existing full-run reports; suite or diff read |  |
| 10 | AC-25 | PASS | MultipleMerge suites of both runtimes (MM-04) | existing full-run reports; suite or diff read |  |
| 11 | AC-26 | PASS | MultipleMerge suites of both runtimes (MM-01 to MM-05) | existing full-run reports; suite or diff read |  |
| 12 | AC-27 | PASS | MultipleMerge suites of both runtimes (MM-09) and the ReviewGuard suite | existing full-run reports; suite or diff read |  |
| 13 | AC-28 | PASS | MultipleMerge suites of both runtimes (MM-08) | existing full-run reports; suite or diff read |  |
| 14 | AC-29 | PASS | MultipleMerge suites of both runtimes (MM-02, MM-04, MM-05) | existing full-run reports; suite or diff read |  |
| 15 | AC-30 | PASS | MultipleMerge suites of both runtimes (MM-06) | existing full-run reports; suite or diff read |  |
| 16 | AC-31 | PASS | MultipleTarget suite (DM-01) and MainPush suites of both runtimes (DP-01) | existing full-run reports; suite or diff read |  |
| 17 | AC-32 | PASS | DM-02 and DP-02 | existing full-run reports; suite or diff read |  |
| 18 | AC-33 | PASS | Both direct planner suites, 308 tests each, unchanged in the diff, 0 failures | existing full-run reports; suite or diff read |  |
| 19 | AC-34 | PASS | enforce-pr-author-skill.MultipleCommand.Tests.ps1 (PA-01, PA-03) | existing full-run reports; suite or diff read |  |
| 20 | AC-35 | PASS | enforce-pr-author-skill.MultipleCommand.Tests.ps1 (PA-02) | existing full-run reports; suite or diff read |  |
| 21 | AC-36 | PASS | MultipleMerge suites of both runtimes (MM-07) | existing full-run reports; suite or diff read |  |
| 22 | AC-37 | PASS | fail-before-fallback-b.2027-01-02T07-43.md: 230 expected failures | existing full-run reports; suite or diff read |  |
| 23 | AC-38 | PASS | DP-01, DP-02, and DP-04 in both runtimes; A-D1-1 in the unchanged direct suites | existing full-run reports; suite or diff read |  |
| 24 | AC-40 | PASS | Git object comparison by the reviewer: 20 of 20 files equal the merge base | git rev-parse |  |
| 25 | AC-41 | PASS | MM-08 plain and MM-10 in both runtimes, and probes 4 to 6 | existing full-run reports; suite or diff read |  |

### Points that the caller asked to judge

| # | Point | Result |
|---|---|---|
| 1 | AC-21 and the controls of the comparison | Met. The controls reach each gate on both sides, the direct leg included. No text was found that main denies and the head admits |
| 2 | The `if` block case | The text stays denied with stage X in both runtimes, as on main. `spec.md` describes it correctly. The `if` block alone is admitted on both sides, which `spec.md` lists as an open item |
| 3 | One plain merge | Met. A merge of 99 is admitted with evidence, and a merge of 12 is denied |
| 4 | New denials of G1 to G4 | Stated in `spec.md`, including text with an open quote and no merge word. Acceptable as fail-closed rules |
| 5 | Documents | Met. Four records carry a correction note, and no unmarked statement remains that the direct leg lost no denial. `spec.md`, `issue.md`, and the follow-up text say that the defect stays open. `user-story.md` has an outdated scenario (Minor) |
| 6 | Changed files | Met. 14 gate copies, six branch test files, and two test files of main. All files of AC-40 equal the merge base |
| 7 | AC-18 and AC-20 | CI passed during this review, and both criteria are met at the reviewed head. They stay unchecked until the final head is confirmed. Not blocking |

### Requirement test inventory

The plan of this cycle has 32 rows. Every named test exists and asserts its requirement. The `NO-TEST:` reasons hold.

---

## Summary

**Overall Feature Readiness:** PASS for the delivered scope. The defect of the issue title stays open by decision, and the change does not close issue #1367.

**Criteria summary:**
- **PASS:** 25 criteria (AC-18 and AC-20 at the reviewed head)
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Open items:**

1. AC-18 and AC-20: confirm the results at the final head at step S9, then check the boxes.
2. Confirm before the merge that the pull request does not list #1367 as a closing issue.
3. Add a note to `user-story.md`. This does not block the merge.

**Recommended follow-up verification steps:**

1. Confirm the required CI checks at the final pull request head.
2. If a later commit changes production or test files, compare the coverage of the changed files again.

---

## Acceptance Criteria Check-off

The executor had already checked 23 criteria. AC-18 and AC-20 are evaluated as PASS at the reviewed head, but the caller keeps them open until the final head has its CI result. This review changed no check box and no text.

### Acceptance Criteria Status

- Source: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/spec.md`
- Total AC items: 25
- Checked off (delivered): 23
- Remaining (unchecked): 2
- Items remaining: AC-18 and AC-20, both pending confirmation at the final pull request head

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 25 | 23 | 2 | AC-18 and AC-20 wait for the final head |
