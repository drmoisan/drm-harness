# Feature Audit: Hook reader joins lines after an escaped backslash (#1367)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
**Base Branch:** `origin/main`
**Head Branch:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance audit

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367` (commit `754c5895e03da1f5942972e0adb4bee6009c1387`, pull request #1374)
- **Merge base:** `33276909de457bf6c5f9412f8905c5af7d8ddaec`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and decision probes at the merge base and the head
- **Feature folder used:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 73 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (37 criteria)

### Acceptance criteria

The full text is in `spec.md`.

1. AC-1: For unquoted other text, runs of one and three backslashes before LF each become the run without its last backslash, followed by one space in place ...
2. AC-2: For unquoted other text, runs of two and four backslashes before LF are returned unchanged with the break, and the reader reports the next line as a ...
3. AC-3: Inside double quotes in other text, runs of one to four backslashes before LF give the same results as AC-1 and AC-2 for the normalized text.
4. AC-4: In other text with no fallback trigger, a closed single-quoted span holding runs of one to four backslashes before LF is returned unchanged. A single ...
5. AC-5: The output equals the output before the change, for odd and even runs, unquoted, inside double quotes, inside single quotes, and when a word-start ...
6. AC-6: In other text, after an unclosed single quote and after an unclosed double quote, odd runs before LF are joined and even runs are unchanged to the ...
7. AC-7: A governed command continued with one backslash stays denied when it follows a heredoc whose body holds an apostrophe, and when it follows a comment ...
8. AC-8: Applying the function to its own output returns the same text for every reader case in AC-1 to AC-6, including the CRLF cases and the mixed LF and ...
9. AC-9: Null and empty input, text with no backslash before a line break, and `{}` placeholder text, including `{}` before a continuation, yield the same ...
10. AC-10: For each gate in the Gate cases table with basis "Measured" or "Measured on Claude", the listed text is now recognized as governed and denied, or ...
11. AC-11: `enforce-epic-merge-gate-direct` recognizes the direct `git merge` on the second line in both runtimes.
12. AC-12: `enforce-epic-merge-gate-review` binds no PR number for `gh pr merge --merge --body x BS BS LF 42` in both runtimes.
13. AC-13: The gate cases for AC-10 to AC-12 fail against the unfixed reader, and that run is recorded under `evidence/regression-testing/`.
14. AC-14: The single-quoted payloads `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` and the same text with `pytest tests` are recognized as ...
15. AC-15: For each gate in the Gate cases table, a governed command continued with one backslash that is denied today stays denied, and the ungoverned control ...
16. AC-16: The full PowerShell suite passes. No test file of `main` is changed, except the expected value of a row that admitted a text G1 to G4 deny, and a row ...
17. AC-17: Every copy listed under Files to change equals its bundle copy; the reader, the command helper, and the direct helper are byte-identical in every ...
18. AC-18: For every changed production file, line coverage is at least 85% for each measured copy and does not drop from the baseline, and every changed ...
19. AC-19: The branch diff changes no production file other than the copies listed under Files to change, adds no production file, and changes no settings ...
20. AC-20: The required CI checks, including the PowerShell tests on Windows and Linux where CI runs them, pass on the pull request head.
21. AC-21: In the recorded comparison of today's code and the changed code, which covers the gate classifications and the full decisions of the merge gate and ...
22. AC-22: In both runtimes, the merge gate denies a text with two actions for every kind of action listed under G1, including two mutation fields in one ...
23. AC-23: In both runtimes, the merge gate denies a merge of 99 and a merge of 12 in both orders with each separator listed under G1.
24. AC-24: In both runtimes, the merge gate denies two merges in each wrapped form listed under G1.
25. AC-25: In both runtimes, the merge gate denies a merge together with a `--disable-auto` command in both orders.
26. AC-26: In both runtimes, a denial under G1 has a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each ...
27. AC-27: In both runtimes, a text that the review guard denies keeps the reason of the review guard when it also holds more than one merge.
28. AC-28: In both runtimes, each merge gate row in the table Commands that stay admitted is admitted when the session proves pull request 99.
29. AC-29: In both runtimes, each G1 row in the table Commands newly denied is denied.
30. AC-30: In both runtimes, `pwsh -c 'gh pr merge 12 --merge BS LF --squash'`, `$GH pr merge 99 --merge`, and `gh pr merge 99 --merge # it's the merge` are ...
31. AC-31: In both runtimes, each G3 text in the table Commands newly denied is denied with a reason of the direct leg. The stage named in the reason may differ ...
32. AC-32: In both runtimes, each direct leg text in the table Commands that stay admitted is admitted.
33. AC-33: The existing tests of the planner fan-in route of #1331 pass unchanged in both runtimes.
34. AC-34: The pull request author gate denies each G4 text in the table Commands newly denied, also with `BS BS LF` between the commands, when the first ...
35. AC-35: The pull request author gate admits each of its rows in the table Commands that stay admitted when the single command is admissible.
36. AC-36: In both runtimes, the safety-stop texts N1, N3, N4, M1, and M3 are denied by the full merge gate decision, and P8 is recognized by ...
37. AC-37: For each of G1 to G4, the denial cases that today's code admits fail against the gate scripts without the new rule, and that run is recorded under ...

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-1 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-01) | existing full-run reports; suite or diff read |  |
| 2 | AC-2 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-02, LC-03) | existing full-run reports; suite or diff read |  |
| 3 | AC-3 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-04, LC-05) | existing full-run reports; suite or diff read |  |
| 4 | AC-4 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-06, LC-07) | existing full-run reports; suite or diff read |  |
| 5 | AC-5 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-15, LC-19 to LC-21) | existing full-run reports; suite or diff read |  |
| 6 | AC-6 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-11 to LC-13) | existing full-run reports; suite or diff read |  |
| 7 | AC-7 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-06) | existing full-run reports; suite or diff read |  |
| 8 | AC-8 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-14) | existing full-run reports; suite or diff read |  |
| 9 | AC-9 | PASS | hook-command-payload.LineContinuation.Tests.ps1 (LC-15) | existing full-run reports; suite or diff read |  |
| 10 | AC-10 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-01) | existing full-run reports; suite or diff read |  |
| 11 | AC-11 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-04) | existing full-run reports; suite or diff read |  |
| 12 | AC-12 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-05) | existing full-run reports; suite or diff read |  |
| 13 | AC-13 | PASS | evidence/regression-testing/fail-before.2027-01-01T20-46.md | existing full-run reports; suite or diff read |  |
| 14 | AC-14 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-07, GC-10) | existing full-run reports; suite or diff read |  |
| 15 | AC-15 | PASS | hook-command-consumers.Issue1367.Tests.ps1 (GC-02, GC-03, GC-08, GC-09, GC-11, GC-12) | existing full-run reports; suite or diff read |  |
| 16 | AC-16 | PASS | JUnit report, 0 failures; the two changed test files read in the diff | existing full-run reports; suite or diff read |  |
| 17 | AC-17 | PASS | SHA-256 comparison and line counts by the reviewer | existing full-run reports; suite or diff read |  |
| 18 | AC-18 | PARTIAL | Coverage recomputed: every measured copy is at least 93.15%, no uncovered changed line | existing full-run reports; suite or diff read | The local figures meet the criterion. The CI-to-CI comparison with the baseline is pending |
| 19 | AC-19 | PASS | Branch diff read; empty diff for settings, rules, skills, and config | existing full-run reports; suite or diff read |  |
| 20 | AC-20 | UNVERIFIED | Pull request checks read: none failed, the PowerShell jobs were still running | gh pr view | CI-dependent; decided at step S9 |
| 21 | AC-21 | FAIL | F1 and F2; probes in Appendix B of the policy audit | in-memory decision probes | The box is checked in spec.md, but the criterion is not met. It also says that the change does not merge in this case |
| 22 | AC-22 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 23 | AC-23 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 24 | AC-24 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 25 | AC-25 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 26 | AC-26 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 27 | AC-27 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 (MM-09) and the ReviewGuard suite | existing full-run reports; suite or diff read |  |
| 28 | AC-28 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 29 | AC-29 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 30 | AC-30 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 | existing full-run reports; suite or diff read |  |
| 31 | AC-31 | PASS | enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1 (DM-01) | existing full-run reports; suite or diff read | Covers a later merge or pull only, not a push to main (F1) |
| 32 | AC-32 | PASS | enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1 (DM-02) | existing full-run reports; suite or diff read |  |
| 33 | AC-33 | PASS | Both enforce-epic-merge-gate-direct-planner.Tests.ps1 files, unchanged in the diff | existing full-run reports; suite or diff read |  |
| 34 | AC-34 | PASS | enforce-pr-author-skill.MultipleCommand.Tests.ps1 (PA-01, PA-03) | existing full-run reports; suite or diff read |  |
| 35 | AC-35 | PASS | enforce-pr-author-skill.MultipleCommand.Tests.ps1 (PA-02) | existing full-run reports; suite or diff read |  |
| 36 | AC-36 | PASS | enforce-epic-merge-gate.MultipleMerge.Tests.ps1 and enforce-epic-merge-gate-multiple-merge.Tests.ps1 (MM-07); hook-command-consumers.Issue1367.Tests.ps1 (GC-13) | existing full-run reports; suite or diff read |  |
| 37 | AC-37 | PASS | evidence/regression-testing/fail-before-gate-rules.2027-01-01T22-39.md and fail-before-direct-rows.2027-01-01T22-54.md | existing full-run reports; suite or diff read |  |

### Governing requirement of the spec

| Requirement | Status | Evidence |
|---|---|---|
| No command denied today for a correct reason becomes allowed | FAIL | F1: a push to main from a fast-mode epic worktree, followed by a merge or pull after an even run, in both runtimes |
| A single plain merge of one pull request in its own command stays admitted | PASS | MM-08 rows in both runtimes |

### Requirement test inventory

The plan has 44 rows. Every named test identifier exists in the test tree. The `NO-TEST:` reasons hold, except R-024: its record does not test the direct leg (F2).

---

## Summary

**Overall Feature Readiness:** FAIL. AC-21 and the governing requirement are not met.

**Criteria summary:**
- **PASS:** 34 criteria
- **PARTIAL:** 1 criterion (AC-18)
- **UNVERIFIED:** 1 criterion (AC-20)
- **FAIL:** 1 criterion (AC-21)

**Open items:**

1. F1: evaluate each push to main when the direct leg does not apply to the first merge or pull.
2. F2: repeat the comparison with effective mocks and positive controls.
3. AC-18 and AC-20: read the CI results at step S9.

**Recommended follow-up verification steps:**

1. Repeat probes 1 to 12 of the policy audit after the correction.
2. Confirm the required CI checks at the final pull request head.

---

## Acceptance Criteria Check-off

This review changed no check box and no text. The executor had checked AC-21, and this review evaluates it as FAIL. The remediation must clear that box until the corrected comparison supports it.

### Acceptance Criteria Status

- Source: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/spec.md`
- Total AC items: 37
- Checked off (delivered): 35, of which 34 are confirmed by this review
- Remaining (unchecked): 2
- Items remaining: AC-18, AC-20; AC-21 is checked but not met

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 37 | 34 | 2 | AC-21 is checked in the file and evaluated as FAIL |
