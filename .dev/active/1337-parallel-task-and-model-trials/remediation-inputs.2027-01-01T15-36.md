# Remediation Inputs: Parallel task and model trials (Issue #1337)

Timestamp: 2027-01-01T15-36
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1337
Base: main
Merge-Base: 49e2fdcf90266083dd0d7efd4d952909058ae284
Reviewed-Head: b40bb982456c9f6b369c957f45f96209ba68099e
Source review artifacts:
- `.dev/active/1337-parallel-task-and-model-trials/policy-audit.2027-01-01T15-36.md`
- `.dev/active/1337-parallel-task-and-model-trials/code-review.2027-01-01T15-36.md`
- `.dev/active/1337-parallel-task-and-model-trials/feature-audit.2027-01-01T15-36.md`

Remediation plan target: `.dev/active/1337-parallel-task-and-model-trials/remediation-plan.2027-01-01T15-36.md`

The path is full because F1 changes a hook decision, which the light path does not permit. The mode is proportionate: neither correction changes an acceptance criterion, a public interface, or a file outside the branch diff. No earlier remediation cycle exists.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the predicate, its bundle copy, and its tests are in this repository, and the spec already states the required result.
Finding-Scope: contained

- Location: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`, function `Test-OrchestrationTaskTrialCommand`, the branch for the value of `-m`, `--message`, `-F`, and `--file` of `git commit`; and the copy below `extensions/drm-harness/resources/claude-customizations/`.
- Observed: a value with an angle bracket passes when the raw text contains the same value in quotes anywhere. `git -C <W> commit -m 'x>P' -m x>P` is allowed, and the shell redirects the output of Git to `P`. `P` can be relative to the session root or an absolute path in another worktree. `git -C <W> commit -m '>' -m > out.txt` is accepted as well.
- Expected (`spec.md`, `### Preimplementation gate leg`): in every form, no token is a redirection. AC-10: the leg keeps the deny when any condition does not hold.

Required result:

1. A command with any unquoted angle bracket is declined with `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED`, whatever quoted text it also contains.
2. Every case of the test `allows a commit message with angle brackets and a message file` is still allowed.
3. `denies each command outside the accepted forms` has cases for a repeated value with a relative target, a repeated value with an absolute target outside W, and a bare `-m >` after a quoted `>`. These cases do not pass before the correction.
4. The bundle copy is byte-identical. AC-10 is checked again after verification.

Optional in the same edit: decline an absolute path that is attached to a short option, such as `-o/other/x.py` (Minor row of the code review).

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the step text and its test are in this repository, and step 9 of the Trial A sequence in the spec states the correct rule.
Finding-Scope: contained

- Location: `scripts/dev-tools/TaskTrialPlan.psm1`, function `Get-TaskTrialNextStep`, result `routine`, when the task has a branch.
- Observed: for a task of an accepted Trial A group, the steps order the check-off in the master plan after a successful run, and completion by the normal executor after an unsuccessful run. Both come before `Settle` and the merge.
- Expected (`spec.md`, `### Trial A sequence and fallback`, step 9): mark each merged task, and no other. A fallback is decided by `Settle` or by the merge result.
- Effect: when the merge conflicts or `Settle` lists a fallback, the task is already `[x]`. `Slice` refuses it, the master-plan run skips it, and its work is missing.

Required result:

1. For a task with a branch, the steps record the routing entries with the returned model, use that model in the Trial A delegation, and state that `Settle` and the merge decide the check-off and the fallback. They contain no check-off and no completion by the normal executor before `Settle`. The report must still show the task under the routine trial.
2. The steps for a task without a branch stay as they are.
3. The test `returns the next steps for each result` asserts both points for the grouped case, and does not pass before the correction.
4. AC-6 and the third user-story criterion are checked again after verification.

Optional in the same cycle: in item 2 of the S5 order in the orchestrate skill, state that Trial A tasks are marked only after their merge, in both copies and within the 30-line limit (Minor row of the code review).

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1 tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1 tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1 tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1`
- `cmp .claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1 extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`
- `Invoke-ScriptAnalyzer` and `Invoke-Formatter` directly on each changed PowerShell file, because the folder scan skips dot folders on this host
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`

## Do Not Do

- Do not change an acceptance criterion, a refusal code, a permission, a setting, a validator, or another gate leg.
- Do not remove the support for quoted messages with an angle bracket.
- Do not remove the combination of both trials.
- Do not run a live trial.

## Notes Outside This Cycle

- AC-14 and the last user-story criterion are verified when the pull request exists.
- The Info rows of the code review need no change.
- The reconciliation row for R-051 names a wrong test file. Correct it in the next reconciliation record.
