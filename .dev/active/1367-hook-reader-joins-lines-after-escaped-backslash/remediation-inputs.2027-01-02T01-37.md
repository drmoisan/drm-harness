# Remediation Inputs: Hook reader joins lines after an escaped backslash (Issue #1367)

Timestamp: 2027-01-02T01-37
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1367
Base: main
Merge-Base: 33276909de457bf6c5f9412f8905c5af7d8ddaec
Reviewed-Head: 754c5895e03da1f5942972e0adb4bee6009c1387
Source review artifacts:
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/policy-audit.2027-01-02T01-37.md`
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/code-review.2027-01-02T01-37.md`
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/feature-audit.2027-01-02T01-37.md`

Remediation plan target: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/remediation-plan.2027-01-02T01-37.md` (not yet created; `atomic-planner` authors it)

The path is full because the correction changes a hook decision and the text of rule G3 in `spec.md`.

In the texts below, `/int` is a fast-mode epic integration worktree, `/plain` is a feature worktree, BS is a backslash, and LF is a line feed.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the direct helper, its copies, its tests, and the spec are on this branch, and a scratch copy with the proposed correction restored every lost denial in the pair set.
Finding-Scope: design

- Location: `Get-EpicMergeGateDirectMergeDecision` in `enforce-epic-merge-gate-direct.ps1`, in `.claude/hooks/`, `.codex/hooks/`, and both bundle copies.
- Observed: `git -C /int push origin HEAD:main # note BS BS LF git -C /plain merge x` is denied at the merge base and admitted at the head, in both runtimes. The same holds for `pull` as the second command, for `push --all`, for a second merge with an unreadable target, and when the run follows an option value or a redirection target.
- Cause: the stage function takes the target of the first merge or pull, and the repeat block for later actions omits pushes.
- Expected: no command denied today for a correct reason becomes allowed.

Required result:

1. When the leg does not apply to the first evaluation, each push to main in the text is also evaluated on its own. A push from a fast-mode epic worktree is denied with the reason of the direct leg.
2. This holds for a push before and after a merge or pull, and when the target of the merge cannot be read.
3. The first evaluation, the recorded seam calls for texts without a push to main, and the planner fan-in route of #1331 are unchanged.
4. A push from `/plain` that is not a push to main stays admitted beside a merge in `/plain`.
5. `spec.md` states the push case under G3 and in the table of newly denied commands, and its follow-up entry "Push to main after a plain merge" is removed.
6. The direct helper stays below 700 lines and identical in all four directories.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the comparison is an in-memory probe that the executor can repeat without an external dependency.
Finding-Scope: contained

- Location: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/other/decision-comparison.2027-01-01T23-55.md`, section 2, rows `direct`; cited by AC-21 and R-024.
- Observed: all 8921 recorded rows of the direct leg for each runtime have the stage `none`. The harness admits `git -C /int push origin HEAD:main` alone and `git -C /int merge --no-ff` with a commit id alone, which the real leg denies. The function overrides given to the harness module were not effective, so the leg did not see the mocked worktree listing.
- Expected: the comparison tests the leg that it reports.

Required result:

1. A new comparison artifact with effective mocks. Before the comparison, positive controls show that both single commands above are denied on both sides.
2. The pair set includes pushes to main in both orders with merges and pulls, and separators that leave the first command valid: an even run at the end of a comment, after an option value, and after a redirection target.
3. Each denial that disappears is listed with its reason. If a correct one disappears, work stops.
4. The AC-21 box in `spec.md` is cleared now and checked again only on the new result.

## Requirements for Both Findings

- Add rows for F1 to the direct suites of both runtimes, and record that they fail before the correction below `evidence/regression-testing/`.
- Keep the earlier comparison artifact and mark the new one as its replacement for the direct leg.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the direct, direct-planner, multiple-merge, and consumer suites of both runtimes>`
- `cmp` of the four copies of the direct helper
- `Invoke-ScriptAnalyzer` and `Invoke-Formatter` directly on each changed PowerShell file
- Repeat probes 1 to 12 of Appendix B of the policy audit

## Do Not Do

- Do not restore the old join for even runs.
- Do not change `.claude/settings.json`, a hook registration, `CLAUDE.md`, or `AGENTS.md`.
- Do not weaken a denial or change an existing assertion of the planner fan-in suites.
- Do not start a governed command in a probe.

## Notes Outside This Cycle

- AC-18 and AC-20 wait for the CI results of the final head.
- The two Info rows of the code review need no change here.
