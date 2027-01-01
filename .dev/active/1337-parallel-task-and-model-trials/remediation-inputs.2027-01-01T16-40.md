# Remediation Inputs: Parallel task and model trials (Issue #1337)

Timestamp: 2027-01-01T16-40
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1337
Base: main
Merge-Base: 49e2fdcf90266083dd0d7efd4d952909058ae284
Reviewed-Head: 413d46b71b5378ffd4b4a42a65a4597f8babc4e3
Source review artifacts:
- `.dev/active/1337-parallel-task-and-model-trials/policy-audit.2027-01-01T16-40.md`
- `.dev/active/1337-parallel-task-and-model-trials/code-review.2027-01-01T16-40.md`
- `.dev/active/1337-parallel-task-and-model-trials/feature-audit.2027-01-01T16-40.md`

Remediation plan target: `.dev/active/1337-parallel-task-and-model-trials/remediation-plan.2027-01-01T16-40.md`

The path is full because F3 changes a hook decision, which the light path does not permit. The mode is proportionate: the correction changes no acceptance criterion, public interface, or file outside the branch diff. F1 and F2 of cycle 1 are corrected and are not part of this cycle.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the predicate, its bundle copy, and its tests are in this repository, and the spec already states the required result.
Finding-Scope: contained

- Location: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`, function `Test-OrchestrationTaskTrialCommand`; and the copy below `extensions/drm-harness/resources/claude-customizations/`.
- Observed, by code trace and not by execution: the leg does not decline a backslash, and its readers do not read one as the shell does.
  - (a) `git -C <W> commit -m x\\`, a line break, and `git add b.ps1` is read as one command and allowed. The shell runs the second command in the session root.
  - (b) `poetry -C <W> run ruff check -o \/<other>/x a.py` is allowed, and the shell passes an absolute path outside W.
  - (c) A path outside W between two escaped quotes is allowed: `-o \" /<other>/x \"`, and the same with each escaped quote inside double quotes, `-o "\"" /<other>/x "\""`.
- Expected (`spec.md`, `### Preimplementation gate leg`): a chained command is declined even when every part names W, and no operand is an absolute path outside W. AC-10: the leg keeps the deny when any condition fails.

Required result:

1. Each command of (a), (b), and (c) is declined with `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED`.
2. A command whose unquoted text has a backslash is declined. A command with an escaped quote inside double quotes is declined. The masked text of the single record keeps an unquoted backslash, so the first check can extend the existing expression on that text.
3. Every command that the suite allows today is still allowed, and every command that it denies is still denied.
4. `denies each command outside the accepted forms` has a case for (a), one for (b), and both cases for (c). The fail-before proof records the result of each case before the correction. If a case is already declined, the proof states that, and the case stays as a guard.
5. The file header states the backslash rule. The bundle copy is byte-identical. AC-10 is checked again after verification.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1 tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `cmp .claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1 extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`
- `Invoke-ScriptAnalyzer` and `Invoke-Formatter` directly on each changed PowerShell file, because the folder scan skips dot folders on this host

## Do Not Do

- Do not change the shared readers `hook-command-payload.ps1` and `hook-command-scanner.ps1`. Other gates use them.
- Do not change an acceptance criterion, a refusal code, a permission, a setting, a validator, or another gate leg.
- Do not remove the support for quoted messages with an angle bracket.
- Do not run a live trial.

## Notes Outside This Cycle

- The handling of an escaped backslash before a line break in the shared reader existed before this branch and affects other gates. It needs its own issue.
- AC-14 and the last user-story criterion are verified when the pull request exists.
- The Info rows of the code review need no change.
