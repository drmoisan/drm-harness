# Code Review: Hook reader joins lines after an escaped backslash (#1367)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`
**Base Branch:** `origin/main` (merge base `633d0cbb45a65eacdcf48aa5bffe05cdf7284954`)
**Head Branch:** `bug/hook-reader-joins-lines-after-escaped-backslash-1367` (`b6cb41d20859d4bd0749522a7ebc82b34fc0488b`, pull request #1374)
**Review Type:** Second review after remediation cycle 1, full branch diff

---

## Executive Summary

The branch changes 106 files: 14 copies of four PowerShell hook files, eight test files, and the feature folder. The command reader equals main. The gates get four rules (G1 to G4), and each rule can only add a denial.

**What is sound:** the position of each rule excludes a lost denial, and the recorded comparison and the independent probes agree. F1 and F2 of the first review are closed.

**This branch changes enforcement hooks in both runtimes.**

**Top 3 risks:**
1. The defect of the issue title stays open by decision. A governed command on the line after an escaped backslash is still admitted in the cases that `spec.md` lists.
2. G2 denies any text with an open quote in a session with merge evidence, also without a merge word.
3. Commits after the reviewed head need their own CI result.

**PR readiness recommendation:** **Go**. CI passed at the reviewed head; it must also pass at the final head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/user-story.md` | Scenario and Limits | The text says that after the change the hooks read two commands and the gate evaluates the second one. This change does not deliver that. | Add a dated note that the reader is unchanged and that the defect stays open. | The file is context only and refers to `spec.md` as governing, so no criterion is affected. The statement is still wrong for the delivered change. | File read; `spec.md`, Decision |
| Minor | Pull request #1374 | Linked issues | When this review read the metadata, GitHub listed #1367 as an issue that the merge closes. The pull request text was being updated at the same time and was not judged. | Before the merge, confirm that the list of closing issues is empty. | `spec.md` and `issue.md` state that the change does not close the issue. | `gh pr view 1374 --json closingIssuesReferences` and `artifacts/pr_context.summary.txt` |
| Info | `.claude/hooks/enforce-epic-merge-gate-command.ps1` | G2 reason text | For text without a merge word, such as `echo a # it's`, the reason says that the text holds a merge that the gate cannot read. | In later work, name the open quote or unreadable payload as a possible cause at the start of the reason. | The denial is specified and fails closed, and the reason already names an unbalanced quote as something to correct. | Policy audit, Appendix B, row 10 |
| Info | `.claude/hooks/enforce-pr-author-skill.ps1` | body flags | The gate does not read the short flags `-b` and `-F`. | Follow-up, as the spec states. | Present on main. | `spec.md`, Open items |

No covered file reaches the 700-line tier. The direct helper has 692 lines.

---

## Implementation Audit

### PowerShell implementation audit

#### No rule can admit a text

- **G1 and G2.** `Get-EpicMergeGateMultipleActionDecision` is called only when the earlier checks did not deny, and its result is used only when it denies. In the Codex gate it stands between the shape check and the review check. When it does not deny, the review check runs as before.
- **G3.** The repeated evaluation runs only when the first one does not apply. An admission by the leg needs a text with exactly one segment (`Get-EpicMergeGateDirectShapeOperand`), and the planner route uses the same function. A single segment gives at most one structural merge, which is then the first action, and the repetition skips the first action. So a repeated evaluation can only deny or not apply.
- **G3, skipped actions.** An action with the same `-C` values as the first has the same target. The first evaluation already tests every merge and pull against the allowlist and every push to main, so the skip loses nothing.
- **G4.** `Get-PrAuthorMultipleCommandReason` is called only when the existing checks return no reason.
- **Errors.** In the direct leg an error denies. In the merge gate, a payload that raises an error only in an added reading keeps its denial in both runtimes.

#### What changed well

- G1 counts actions over three readings of the line breaks, so a join cannot hide a second merge.
- The target key compares raw values, so two spellings of one path cause one more evaluation and not a missed one.
- No comment or help text claims that the reader is corrected.

#### New denials

Each new denial is stated in `spec.md` with its rule and reason. They are acceptable as fail-closed rules: a command that is admissible alone is admitted when it is submitted alone, and for an open quote the writer can close the quote or remove the apostrophe from the comment. Text with balanced quotes, and an apostrophe inside double quotes or inside a heredoc body, stays admitted.

---

## Test Quality Audit

- The Claude and the Codex suites use the same row texts for the merge gate and for the push cases.
- 230 of 448 rows fail against the gate files of main with the unchanged reader, which are exactly the rows that the plan names.
- The push cases of F1 are tested in both orders, with a merge, a pull, and an unreadable target, by the leg and by the full gate.
- The two changed test files of main follow the exception in `spec.md`: six rows with two merges expect the G1 denial, and the selection keeps the same rows as before.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe subprocess or command construction | PASS | No new process call |
| No denial becomes an allowance | PASS | Code structure, recorded comparison, independent probes |
| A single plain merge stays admitted | PASS | MM-08 `plain`, MM-10, and probes |
| Copies are identical | PASS | SHA-256 comparison |
| No disproportionate run time for hostile text | PASS | Policy audit, Appendix B, row 12 |

---

## Research Log

No external research was required.

---

## Verdict

No blocking finding. The change is ready to merge. CI passed at the reviewed head and must also pass at the final head.
