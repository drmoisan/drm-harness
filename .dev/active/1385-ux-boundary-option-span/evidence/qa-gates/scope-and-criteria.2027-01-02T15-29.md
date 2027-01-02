# Scope and criteria (issue #1385, P2-T7)

Timestamp: 2027-01-02T15-29
Command: git diff --name-only 3b19e131c HEAD; git status --porcelain; git diff of the spec files and of docs/ux-gated-workflow.md; gh pr checks 1384 --json bucket
EXIT_CODE: 0
Output Summary: PASS. The diff from the scope base 3b19e131c (the merge base after the merge) holds 82 paths, each in the Write Set of the plan. AC-1 to AC-9 each have passing evidence and are checked off.

## Scope

- Paths outside the Write Set: none. `git status --porcelain` holds only `spec.md` and this record before the commit of this task.
- One path of the Write Set has no change: `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1`. It loads only SCAN and needed no edit.
- Files reserved for #1386: no path of `ux-write-boundary-policy.ps1`, of the Codex routing attestation hook, or of the `ux-design` and `ux-orchestrate` skills is in the diff. `docs/ux-gated-workflow.md` differs in the Penpot bullet of `## Limits` only.
- Criterion text: in `spec.md` of this item only the nine checkboxes differ. The diff of the spec of #1330 holds 7 lines, none of them in its acceptance criteria. The edit of AC-36 in the spec of #1327 came with #1386 and is not in this diff.

## Criteria

| Criterion | Result | Evidence |
| --- | --- | --- |
| AC-1 | PASS | `regression-testing/split-no-change.2027-01-02T13-13.md`: split commit 11ef08c16, unchanged test results; `ux-write-boundary.Parity` and both manifest checks in `qa-gates/sync-check.2027-01-02T14-59.md`; COMMAND 338, STRUCTURE 454, WORDS 258 lines, bound 500 unchanged |
| AC-2 | PASS | `regression-testing/fail-before-option-span.2027-01-02T13-15.md` (98 expected failures), and the passing rows of `decides <Position> as <Expected>` and `denies <Form> <StateCase> with <Code>` in `qa-gates/final-qc-pester.2027-01-02T15-28.md` |
| AC-3 | PASS | `other/reader-comparison.2027-01-02T15-16.md`: seed 1385, 15000 texts, 0 lost refusals and 0 lost STORE paths, no excepted class |
| AC-4 | PASS | `gives no output during a run for <Form>` on both runtimes; 1808 ordinary texts of the comparison, none refused |
| AC-5 | PASS | `regression-testing/fail-before-u3.2027-01-02T13-36.md` (96 expected failures); 223 passed after the edit |
| AC-6 | PASS | `regression-testing/fail-before-handoff.2027-01-02T13-37.md` (10 expected failures); the handoff suites pass |
| AC-7 | PASS, corrected | `denies a literal operand in a sibling worktree beside a span` and `gives a record and the exact targets for <Form>`; F8 class of the comparison: 0 lost |
| AC-8 | PASS | `other/task-check.P1-T7.2027-01-02T13-38.md`; the diff reading above |
| AC-9 | PASS | `other/stage-b-inputs.2027-01-02T12-46.md`: no failure at 6d4355cca. Read again at the time of this record: head 3b19e131c of pull request #1384, which holds #1386, has 36 checks passed, 0 failed, and 6 skipped |

The spec limits AC-2 by #1386: a hidden target with a governed path is refused while the gates are not all approved. The comparison states "no gate approved" and "G4 not approved" show it.
