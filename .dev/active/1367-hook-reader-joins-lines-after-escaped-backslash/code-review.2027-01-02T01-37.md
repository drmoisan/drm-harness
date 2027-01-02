# Code Review: Hook reader joins lines after an escaped backslash (#1367)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
**Base Branch:** `origin/main` (merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec`)
**Head Branch:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367` (`754c5895e03da1f5942972e0adb4bee6009c1387`, pull request #1374)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch changes 73 files: 18 copies of five PowerShell hook files, eight test files, and the feature folder. The reader keeps a line break after an even run of backslashes, and the gates deny texts with more than one governed command.

**What is sound:** the reader follows the shell rules for the texts it covers and keeps the older result elsewhere. G1, G2, and G4 behave as specified in every probed form.

**This branch changes enforcement hooks in both runtimes.**

**Top 3 risks:**
1. F1: a push to main that is denied today becomes admitted.
2. F2: the recorded comparison gives no evidence for the direct leg.
3. CI results for the PowerShell jobs are pending.

**PR readiness recommendation:** **No-go.** Two blocking findings.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and its three copies | `Get-EpicMergeGateDirectMergeDecision`, block `if (-not $stage.Applies)` | F1. A push to main from a fast-mode epic worktree loses its denial when a merge or pull in another worktree follows on the line after an even run. Example: `git -C /int push origin HEAD:main # note BS BS LF git -C /plain merge x`. | When the leg does not apply, also evaluate each push to main on its own through the stage function. Add tests in both runtimes and amend G3 and the follow-up text in `spec.md`. | The old reader joined the lines, so the push was read alone and denied. The new reader reports both commands, the leg takes the target of the merge first, and G3 repeats only merges and pulls. This violates the no-loss invariant and AC-21. | Policy audit, Appendix B, probes 1 to 7 |
| Blocking | `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/other/decision-comparison.2027-01-01T23-55.md` | Section 2, rows `direct` | F2. The direct leg never applied in the harness. All 8921 recorded rows for each runtime carry the stage `none`, and the harness admits `git -C /int push origin HEAD:main` alone, which the real leg denies. | Correct the mocks, add positive controls, and run the comparison again with separators that leave the first command valid. | The artifact is the only evidence for AC-21 and R-024, and its statement that no denial is lost is wrong for this leg. | Recorded harness output, and probes 8 and 9 |
| Info | `.claude/hooks/enforce-epic-merge-gate-command.ps1` | G2 | A text with an unclosed quote and no merge is also denied in a session with merge evidence. | None; the executor recorded it. | The result is a refusal. | Executor evidence and code read |
| Info | `.claude/hooks/enforce-pr-author-skill.ps1` | body flags | The gate does not read the short flags `-b` and `-F`. | Follow-up, as the spec states. | Present before this branch. | `spec.md`, follow-ups |

No covered file reaches the 700-line tier. The direct helper has 693 lines, so the correction of F1 needs compaction to stay below 700, which AC-17 and its test require.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The parity rule and the kept join for `<<` and CRLF are separated clearly.
- G1 counts actions instead of comparing numbers, so order and wrapping do not matter.
- The direct leg keeps its first evaluation, so the planner fan-in route is unchanged.

#### Cause of F1

`Get-EpicMergeGateDirectStageDetail` uses the target of the first merge or pull, and uses a push only when there is no merge or pull. Before the change, the faulty join hid the merge, and the push was evaluated. After the change, the merge in `/plain` is evaluated, and the leg does not apply. The repeat block collects `merge` and `pull` matches and omits `push`.

The reviewer tried the recommendation in a scratch copy. It restores all 30 lost pair texts. It also denies a push to main after a plain merge, which the spec lists as a follow-up, so the spec text must change with it.

---

## Test Quality Audit

- The reader suite covers each run length, context, and break type.
- The gate suites have denied and admitted rows in both runtimes, with fail-before records.
- Missing: a push to main beside a merge or pull, in both orders.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | No new process call |
| No correct denial becomes an allowance | FAIL | F1 |
| A single plain merge stays admitted | PASS | MM-08 rows |
| Copies are identical | PASS | SHA-256 comparison |

---

## Research Log

No external research was required.

---

## Verdict

Two blocking findings remain, F1 and F2. Both can be corrected on this branch.
