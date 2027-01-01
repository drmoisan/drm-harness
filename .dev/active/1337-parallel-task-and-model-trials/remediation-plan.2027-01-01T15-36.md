# parallel-task-and-model-trials - Remediation Plan

- **Issue:** #1337
- **Owner:** drmoisan, **Last Updated:** 2027-01-01T15-36
- **Work Mode:** full-feature, base branch `main`
- **Remediation-Mode:** proportionate

## Required References

- Inputs: `remediation-inputs.2027-01-01T15-36.md` in this folder (F1, F2, and two Minor rows). Requirements: `spec.md` and `user-story.md`.
- Policy: the order in the `policy-compliance-order` skill. Environment facts: the `execution-environment` skill.
- `<FEATURE>` is `.dev/active/1337-parallel-task-and-model-trials`. `SCRATCH` is `<session scratchpad>/issue-1337/`; evidence records the token, not a host path.

## Rules for Every Task

- Commit each task after its task check. Task-check evidence is `<FEATURE>/evidence/other/task-check.remediation-P<N>-T<M>.<timestamp>.md`.
- **Static checks below dot folders.** The repository format and analyzer runs skip `.claude/` on this host. For each changed PowerShell file below that folder, and for its bundle copy, run `Invoke-ScriptAnalyzer` with the repository settings and the formatter in check form directly on the file, and state this in the evidence.
- **Fail-before proof.** Write the new cases first. A test stops at its first failing case, so a script below `SCRATCH` also records the result of each new case before the production edit. The artifact declares the expected non-zero exit of the test run with `ExpectedExitCode:`.
- Tests use in-memory text and mocks. They create no temporary file, worktree, or Git commit.
- Change no acceptance-criterion text, refusal code, permission, setting, validator, or other gate leg. Run no live trial. Keep the combination of both trials.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Static Baselines

- [x] [P0-T1] Record the static baselines for PowerShell, Python, and TypeScript in `<FEATURE>/evidence/remediation-baseline/static-baseline.<timestamp>.md`
  - No test suite runs here. The artifact cites the latest `final-tests.*.md` and `coverage-delta.*.md` below `<FEATURE>/evidence/qa-gates/` as the test and coverage reference.
  - Acceptance: the artifact holds the command, exit code, and finding count of each format, lint, and type-check step, including the direct checks of the task trial hook and its bundle copy.

### Phase 1 — Corrections

- [x] [P1-T1] Correct F1 in `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`, so that an unquoted angle bracket is always declined, and copy the file to the bundle
  - Context:
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand`
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand`
    - Match: `.claude/hooks/hook-command-scanner.ps1` | `Read-CommandLineSegment`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `denies each command outside the accepted forms`
  - Quoting state: the gate already loads `Read-CommandLineSegment`. Its `MaskedText` replaces quoted text with spaces and keeps unquoted text, including an escaped bracket. Read the `RawText` of the single record with it and decline, before the form is evaluated, unless exactly one segment returns whose `MaskedText` has no `<` or `>`. Add no second scanner.
  - Undecidable case: the scanner does not know shell comments, so a quote after an unquoted `#` can hide a second line. Decline when `MaskedText` has a `#` at the start of a word.
  - Remove the search for the quoted value in the raw text. The value of `-m`, `--message`, `-F`, and `--file` then needs no bracket check of its own. Every other word keeps its present checks.
  - Attached path: a word of one hyphen, one letter, and an absolute path directly after it is checked as an operand, so a path outside W is declined and a path in W is accepted.
  - New denied cases, each accepted before the correction: a repeated quoted value with a relative target; the same with an absolute target in the other worktree; a bare `-m >` after a quoted `>`; a `#` comment whose quote spans a line break before a redirection; and `-o` with an attached path in the other worktree.
  - Update the condition 4 text and the dependency list in the file header. Do not change the codes or the deny texts.
  - Existing tests: `allows a commit message with angle brackets and a message file`, `allows each call type in a listed trial worktree`, and `denies a command with a second segment in each order` keep every case and must pass.
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before.F1.<timestamp>.md`.
  - Acceptance: rows R-101 to R-106 of the inventory pass, the fail-before artifact shows each new denied case as accepted, and the two copies are byte-identical.
- [x] [P1-T2] Correct F2 in `scripts/dev-tools/TaskTrialPlan.psm1`, so that the routine steps of a grouped task leave the check-off and the fallback to `Settle` and the merge
  - Context:
    - Edit: `scripts/dev-tools/TaskTrialPlan.psm1` | `Get-TaskTrialNextStep`
    - Match: `scripts/dev-tools/TaskTrialRecord.psm1` | `Get-TaskTrialGroupDelegation, Format-TaskTrialReport`
    - Test: `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | `returns the next steps for each result`
  - For result `routine` and a task with a branch, return these steps in order:
    1. Add a routine group for the task to the trial record with `ended_at` null, and commit it. The report lists the task under the routine trial from this group.
    2. Write the two routing entries of the task with the returned model.
    3. Use the returned model and the slice in the one Trial A delegation of the task, in its trial worktree and together with the other task of its group. It is not a second delegation. Record the delegation with trial `both`.
    4. After the executor has finished, write its outcome and `ended_at` to the routine group, and leave `fallback_code` null there, because the parallel group records a fallback.
    5. State that `Settle` and the merge decide the check-off and any fallback, and that nothing is marked in the master plan before them.
  - These steps contain no `[x]` and no completion by the normal executor. The steps of a task without a branch do not change.
  - Existing tests: `returns the next steps for each result` gets the new assertions for the `grouped` case and an assertion of the unchanged completion step for the `routine` case. `writes slices and returns the accepted result` in `Invoke-TaskTrial.Tests.ps1` asserts the text from the model to the trial branch and must pass unchanged. The `TaskTrialReport.Tests.ps1` suite is unaffected and must pass.
  - Evidence: `<FEATURE>/evidence/regression-testing/fail-before.F2.<timestamp>.md`.
  - Acceptance: rows R-107 to R-110 of the inventory pass, and the fail-before artifact shows that the grouped assertions fail before the correction.
- [x] [P1-T3] Correct the check-off text in `## Task Trials (issue #1337)` of `.claude/skills/orchestrate/SKILL.md` and its bundle copy
  - Context:
    - Edit: `.claude/skills/orchestrate/SKILL.md` | `## Task Trials (issue #1337)`
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` | `## Task Trials (issue #1337)`
    - Test: `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | `states the order of normal tasks and trials`
  - Item 2 of the S5 order applies to a normal slice and to a Trial B task outside a Trial A group. It adds that a Trial A task is marked only after its merge. The Trial B paragraph limits completion by the normal executor to a task outside a Trial A group, because its present sentence supports the same error.
  - Edit the existing lines and add none. Keep every fragment that the contract suite asserts.
  - Acceptance: rows R-111 and R-112 of the inventory pass.

### Phase 2 — Remediation Gate and Self-Review

- [ ] [P2-T1] [phase-gate] Run the remediation gate and record `<FEATURE>/evidence/qa-gates/remediation-gate.<timestamp>.md`
  - Stages 1 to 6 run across the repository, with the direct checks for files below `.claude/` and `Invoke-HarnessGeneration.ps1 -Check`.
  - The unit stage runs the union of the three task-check selections. It contains at least: the four suites under `## Verification Commands` of the inputs; the other suites that name or import `TaskTrialPlan.psm1`; `hook-dependency-guard-completeness.Tests.ps1`; `test_push_down_claude_resource_contracts.py`; and the tests that read the orchestrate skill, by the rule recorded in `task-check.P3-T3.*.md`. Pester runs in coverage mode. Python and TypeScript have no changed file, so their selections run without a coverage claim.
  - Acceptance: one clean pass with zero failing tests. The artifact lists the union and the rule for it, each command, exit code, and count. The hook and `TaskTrialPlan.psm1` each have at least 85 percent line coverage and no drop against the `coverage-delta.*.md` artifact. Any fix or rewrite restarts the gate.
- [ ] [P2-T2] Write a new complete reconciliation record `<FEATURE>/evidence/qa-gates/ac-reconciliation.<timestamp>.md` and check off the three reopened criteria
  - The record replaces the earlier one for readers. It carries all its rows, names `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` as the file of row R-051, and adds the rows of this plan. Each result names its source, the earlier final run or the remediation gate. The earlier record stays unchanged.
  - Acceptance: AC-6 and AC-10 in `spec.md` and the third criterion in `user-story.md` are checked, each with its passing tests. AC-14 and the last user-story criterion stay unchecked and pending the pull request. No criterion text changes.
- [ ] [P2-T3] Run the self-review of the branch diff and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`: resolve the checklists through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and apply them to the diff from the merge base of `origin/main` and `HEAD`
  - Acceptance: one PASS, FAIL, or N/A row for each item, plus the rows "Superseded statements" and "Multi-runtime edge values", and no FAIL row. The artifact records the selector names and no absolute path. A FAIL row is fixed, and the phase restarts at P2-T1.

## Requirement Test Inventory

- R-101 | A repeated quoted value with an unquoted redirection is declined for a relative target and for an absolute target outside W | P1-T1 | TEST: denies each command outside the accepted forms
- R-102 | A bare `-m >` after a quoted `>` is declined | P1-T1 | TEST: denies each command outside the accepted forms
- R-103 | A `#` comment whose quote hides a redirection on the next line is declined | P1-T1 | TEST: denies each command outside the accepted forms
- R-104 | Quoted messages with brackets and a message file outside W stay allowed | P1-T1 | TEST: allows a commit message with angle brackets and a message file
- R-105 | An absolute path outside W attached to a short option is declined, and one in W is accepted | P1-T1 | TEST: denies each command outside the accepted forms, and allows each call type in a listed trial worktree
- R-106 | The hook equals its bundle copy | P1-T1 | TEST: matches the bundle copies and the manifest
- R-107 | The grouped steps contain no check-off and no completion by the normal executor, and name `Settle` and the merge as the decision | P1-T2 | TEST: returns the next steps for each result
- R-108 | The grouped steps keep the routine group, the routing entries, the returned model, the trial worktree, and trial `both` | P1-T2 | TEST: returns the next steps for each result
- R-109 | The steps of a task without a branch keep the check-off and the completion by the normal executor | P1-T2 | TEST: returns the next steps for each result
- R-110 | The command returns the grouped steps with the faster model and the trial branch | P1-T2 | TEST: writes slices and returns the accepted result
- R-111 | The skill marks a Trial A task only after its merge and limits completion by the normal executor to a task outside a group | P1-T3 | TEST: states the order of normal tasks and trials
- R-112 | The skill section has at most 30 lines and equals its bundle copy | P1-T3 | TEST: keeps the section short and mirrored

## Pre-Mortem

- Review checklists: a reviewer could find another statement with the old check-off rule. P1-T3 corrects both sentences of the skill, and P2-T3 has the "Superseded statements" row.
- Coverage: both defects were on covered lines, so coverage does not prove the correction. Each finding has fail-before proof, and P2-T1 also checks the per-file figures.
- Mirror parity: P1-T1 and P1-T3 update the bundle copies in the same task. No fact of the execution-environment brief changes, because the accepted command forms and the codes stay the same, so no brief update is needed.
- File size: the three production and skill edits replace text in place. The hook and the module stay below the 500-line guidance, and the skill section within 30 lines.
- Test isolation: the remediation gate uses one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each over its selection and re-run only after a fix.
- CI-only behavior: the new path cases use the synthetic forward-slash roots of the suite, and the direct checks cover the dot folder that local folder scans skip.
- Evidence: each artifact uses a clock-read timestamp, repository-relative paths, and the token `SCRATCH`. The new reconciliation record is complete, because readers select the latest file.

## Write Set

- `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (modify)
- `.claude/skills/orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` (modify)
- `scripts/dev-tools/TaskTrialPlan.psm1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` (modify)
- `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` (modify)

## Open Questions / Notes

- The row "`Check` accepted, Trial B" in the spec section "API / CLI Surface" describes a task outside a group. Step 9 of "Trial A sequence and fallback" governs a grouped task. The spec text is therefore not changed.
