# Code Review: Parallel task and model trials (#1337)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `feature/parallel-task-and-model-trials-1337` (`b40bb982456c9f6b369c957f45f96209ba68099e`, no pull request yet)
**Review Type:** First full review

---

## Executive Summary

The branch changes 61 files. Both trials are off unless the item checkpoint holds `task_trials` with a JSON `true` flag.

**What changed:**
`Invoke-TaskTrial.ps1` checks whether tasks qualify, writes plan slices, settles finished trial branches from Git facts, and renders a report. Three pure modules hold the rules. The Claude preimplementation gate has a new allow leg for the worktree of an active trial. The orchestrate skill and the execution-environment brief describe the procedure.

**This branch changes an enforcement hook.** The pull request description must say so (AC-14).

**Top 3 risks:**
1. The new gate leg accepts a commit command that also redirects output to any path, when the redirection repeats a quoted message (F1, Blocking).
2. For a task in both trials, the command output orders a check-off before the merge. A later conflict then leaves the task marked as done, and no executor repeats it (F2, Blocking).
3. No live trial has run. The steps are executed by an orchestrator that reads text, so contradictory text has a direct effect.

**PR readiness recommendation:** **No-Go** until F1 and F2 are corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` and its bundle copy | F1: `Test-OrchestrationTaskTrialCommand`, the `-m`/`-F` value branch (`$isQuoted`) | The leg accepts an angle bracket in a commit message value when the same text appears in quotes anywhere in the command. It does not check that this occurrence is the quoted one. `git -C <W> commit -m 'x>P' -m x>P` is allowed, and the shell writes the output of Git to `P`, which can be an absolute path in another worktree. | Accept a value with an angle bracket only when each of its occurrences is quoted. Otherwise decline. Add negative cases with a relative and an absolute target, and with a bare `-m >` after a quoted one. Update the bundle copy. | `spec.md` states that in every form no token is a redirection, and AC-10 states that the leg keeps the deny when any condition fails. The input is unusual and is not a likely accident. The leg is also documented as a policy-level control. It is still an allow decision in an enforcement hook for a write outside the trial worktree, which the gate denied before this branch. | Reviewer probe of `Invoke-OrchestrationPreimplementationGateDecision` with an in-memory fixture: one plain commit allowed; `commit -m x > out.txt` denied; the two commands with a repeated quoted value allowed |
| Blocking | `scripts/dev-tools/TaskTrialPlan.psm1` | F2: `Get-TaskTrialNextStep`, result `routine`, for a task with a branch | With both trials on, the steps of an accepted Trial A group tell the orchestrator to run the routine check for each task. The result for such a task says: after a successful run, mark it `[x]` in the master plan; after a failed run, the normal executor finishes it. Both orders apply before `Settle` and before the merge. | For a task with a branch, return steps that only record the routing entries and use the returned model in the Trial A delegation. State that `Settle` and the merge decide the check-off and the fallback. Keep the steps of a task without a branch. Assert this in the test of the next steps. | Step 9 of the Trial A sequence marks each merged task, and no other. If the merge conflicts or `Settle` reports an undeclared write, a task that is already `[x]` is refused by `Slice` and skipped by the final executor, so its work is missing without a message. The commits stay on the trial branch. | Reviewer call of `Get-TaskTrialNextStep -Result routine` with a branch, and of `Get-TaskTrialSliceDecision` for a checked task: "Task P1-T2 is already checked", while the next task is accepted |
| Minor | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand`, operand loop | An absolute path attached to a short option is not recognized. `poetry -C <W> run ruff check -o/other/x.py a.py` is accepted, while `--output-file=/other/x.py` is declined. | Decline a word that starts with one hyphen and has an absolute path after the option letter. It can be done together with F1. | The spec excludes an absolute path outside the worktree as an operand. An attached option value is at the edge of that text, so this is not treated as a failed criterion. | Reviewer probe of the predicate |
| Minor | `.claude/skills/orchestrate/SKILL.md` | `## Task Trials (issue #1337)`, item 2 of the S5 order | "After each successful run, this orchestrator marks the tasks `[x]`" follows a sentence on normal slices but does not say so. It can be read as applying to a Trial A executor as well. | Say that for Trial A only merged tasks are marked, after `Settle`. Keep the section within 30 lines. | The wording supports the same error as F2. | Skill text, line 690 |
| Minor | `evidence/qa-gates/ac-reconciliation.2027-01-01T15-29.md` | row R-051 | The row names `enforce-epic-merge-gate.ItemResolution.Tests.ps1`. The test for this requirement is the test of the same name in the TaskTrial gate suite. | Correct the row in the next reconciliation record. | The required test exists and passed, so only the record is wrong. | Gate suite, test `denies an ambiguous item`; JUnit report |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `-m`/`-F` handling | `git commit -am 'a > b'` and `git commit --message='a > b'` are declined, although the bracket is quoted. | None required. The deny text names the accepted forms. | A false deny is the safe side. | Reviewer probe of the predicate |
| Info | `scripts/dev-tools/Invoke-TaskTrial.ps1` | default `RunProcess` | Standard error is merged into the output. A Git warning during `git status` therefore counts as an uncommitted change, and one during `rev-list` ends the command with exit 1. | None now. Separate the streams if a live trial shows such a warning. | The result is a fallback or a stop, and no work is lost. | Code read |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | whole file | 507 lines, above the 500-line guidance and below the 700-line tier. | None. | No finding is defined at this tier; it is stated for information only. | Logical line count |

Two Blocking findings. No changed covered file reaches the 700-line tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Refusal is the default. An unreadable input, an unknown signal, a placeholder path, or an undeclared folder gives a refusal or a fallback.
- Settlement decides from Git which branches are merged and ignores the record for that question. A branch without a commit after the base is not counted as merged.
- `--no-renames` makes the old path of a rename visible to the check for undeclared writes.
- The floor signals, signal names, and tier order come from the routing catalog, and the test takes its cases from that catalog.
- The gate leg reads the branch name first, so a normal denied call lists no worktree.

#### API and safety notes

- `Settle` and `Report` have no writer. `Check` and `Slice` write only after acceptance.
- No generated step contains a reset, rebase, forced push, or branch deletion.
- The gate leg does not apply to delegations or to an injected checkpoint, and an error keeps the earlier deny text.
- A routing receipt is looked up by agent and not by phase, so the extra receipts of trial tasks do not conflict with the routing gate.

### Python implementation audit

#### What changed well

- No production change. The tolerance test covers four shapes in both modes, with a control. No `Any` and no suppression.

### TypeScript implementation audit

#### What changed well

- No production change. The test mirrors the Python values and has the same control.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- All 11 new test files and both changed gate suites, read in full or as a diff.
- The JUnit report of the final Pester run, all task-check and phase-gate artifacts by name, and the final gate artifacts in full.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or real process.
- **Isolation:** one suite for each unit.
- **Speed:** about 14 s for the nine new Pester suites.
- **Diagnostics:** case names in `-Because`.
- **Gap:** full line coverage did not reveal F1 or F2, because both are wrong results on executed lines.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the recorded leak scan has 0 failures |
| No unsafe subprocess or command construction | PASS | Argument array; validated branch names |
| Input validation at boundaries | PARTIAL | F1 in the command predicate; all other inputs are validated |
| Error handling remains explicit | PASS | Exit codes 0 to 3 have one meaning each |
| Configuration / path handling is safe | PASS | Absolute paths, ordinal comparison, and parent segments refused |
| Committed work is not lost | PARTIAL | F2 for a task in both trials |

---

## Research Log

No external research was required.

---

## Verdict

The design is careful and the tests are broad. Two contained defects contradict the specification: one in the enforcement hook, and one in the generated steps for the combination of both trials. Correct both before the pull request.
