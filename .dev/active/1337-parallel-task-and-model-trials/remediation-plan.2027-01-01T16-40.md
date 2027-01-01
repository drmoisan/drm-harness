# parallel-task-and-model-trials - Remediation Plan, Cycle 2

- **Issue:** #1337
- **Owner:** drmoisan, **Last Updated:** 2027-01-01T16-40
- **Work Mode:** full-feature, base branch `main`
- **Remediation-Mode:** proportionate

## Required References

- Inputs: `remediation-inputs.2027-01-01T16-40.md` in this folder (F3). Requirements: `spec.md`, section `### Preimplementation gate leg`, and AC-10.
- Policy: the order in the `policy-compliance-order` skill. Environment facts: the `execution-environment` skill.
- `<FEATURE>` is `.dev/active/1337-parallel-task-and-model-trials`. `SCRATCH` is `<session scratchpad>/issue-1337/`; evidence records the token, not a host path.

## Design

Cycles 1 and 2 each found a text that the shell and the shared readers split differently. The leg now checks the raw command before it parses anything, and declines text for which the two could differ.

**Plain-text rule.** A command is read only when all of these hold:

1. It has no line break, no control character, no backslash, no backtick, and no `$`, in or out of quotes. The only permitted white space outside quotes is the ASCII space.
2. Outside matched quotes it has only ASCII letters, digits, the space, and the characters `_ . / : = @ , + % -`.
3. Every quote is closed, and a double-quoted part has no `!`.

There is no list of bad characters. Any other character inside quotes, such as `<`, `>`, or a non-ASCII letter, is text.

**Operand rule.** With plain text, the words of the scanner are the words of the shell, so a quoted value is an operand like any other. An operand is declined when it contains a `..` segment or an absolute path outside W, whether quoted or not. Only the value of `-m`, `--message`, `-F`, or `--file` of `git commit` is not an operand, and only before a `--` word.

A path can start at the beginning of an operand or later in it, for example after `=`, `,`, `:`, `@`, a space, a quote character, or the letters of a one-hyphen option. An unclear case is declined: `-osub/x` is, and `-o sub/x` is the accepted spelling.

## Rules for Every Task

- Commit each task after its task check. Task-check evidence is `<FEATURE>/evidence/other/task-check.remediation2-P<N>-T<M>.<timestamp>.md`.
- **Static checks below dot folders.** The repository format and analyzer runs skip `.claude/` on this host. Run `Invoke-ScriptAnalyzer` with the repository settings and `Invoke-Formatter` in check form directly on the hook, its bundle copy, and the test file, and state this in the evidence.
- Tests use in-memory text and mocks. They create no temporary file, worktree, or Git commit.
- Do not change `hook-command-payload.ps1`, `hook-command-scanner.ps1`, an acceptance-criterion text, a refusal code, a permission, a setting, a validator, or another gate leg. Run no live trial.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/remediation-baseline/static-baseline.<timestamp>.md`
  - No test suite runs here. The artifact cites `remediation-gate.2027-01-01T16-33.md` and the latest `final-tests.*.md` and `coverage-delta.*.md` below `<FEATURE>/evidence/qa-gates/` as the test, coverage, Python, and TypeScript reference. This cycle changes no Python or TypeScript file.
  - Acceptance: the artifact holds the command, exit code, and finding count of each direct format and analyzer check of the three PowerShell files.

### Phase 1 — Correction

- [x] [P1-T1] Apply the plain-text rule and the operand rule in `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`, and copy the file to the bundle
  - Context:
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand, Test-OrchestrationTaskTrialPath, Get-OrchestrationTaskTrialResult`
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand`
    - Match: `.claude/hooks/hook-command-scanner.ps1` | `ConvertTo-CommandLineToken`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `denies each command outside the accepted forms`
  - **Plain text.** One case-sensitive regular expression in a script variable states the rule for the whole command. Its end anchor must not accept a final line feed. `Test-OrchestrationTaskTrialCommand` applies it first.
  - **Words.** Then read the words with `ConvertTo-CommandLineToken`. Remove the calls of `Read-CommandLineInvocationSegment` and `Read-CommandLineSegment`, and the checks for record count, `Literal`, `Unbalanced`, `Opaque`, masked text, and angle brackets. Plain text has no second command, and a payload such as `sh -c` has no accepted form. Keep the evaluation of the four forms, including the rule for a later `--prefix` or `-C` of npm. Compare the words by their exact characters: `-ceq` and `-cin` ignore an invisible character such as U+200B, so a quoted `-m` followed by one would be read as the message option.
  - **Operands.** One regular expression finds each place where a path outside W can start: a drive letter with `:/`; a `/` that does not follow a letter, a digit, `_`, `.`, `%`, `+`, `-`, or another `/`; the first `/` of a one-hyphen option with no `=` or `,` before that slash; a `~`; and a `..` that ends a segment, whatever stands before it. A segment ends at the end of the word and at each character after which a path can start. Decline when the text from any such place to the end of the word is not a path in W. This replaces the splitting, the option-letter removal, and `$script:TaskTrialAbsolutePattern`. `Test-OrchestrationTaskTrialPath` needs only the `..` and in-W checks, because W is absolute.
  - **Header and deny text.** State both rules in condition 4 of the file header, and correct the dependency list. Extend the detail of `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED` with `git -C <path> commit -F <file>` for a message of several lines. Keep its opening words `issue one simple command`, which a test asserts. Do not change the codes.
  - The command function and its path function together have fewer lines than before.
  - **Tests, written first:**
    - `denies each command outside the accepted forms` gets the four F3 inputs: `-m x\\`, a line break, and a second `git add`; `-o \/<other>/x`; and the path between escaped quotes, bare and inside double quotes. It also gets a multi-line `-m` value, and these operands that name a path outside W: a quoted absolute path, `"x <other>/a"`, `-qo<other>/x`, `-o../item/x`, `@<other>/args`, `--config "cache-dir='<other>'"`, and `commit -- -m <other>/a.ps1`. It also gets `-o<other>/a=b`, `--exclude=..,b`, and a quoted `-m` with U+200B before `<other>/a.ps1`.
    - New test `declines each character outside the allowlist`: put each ASCII code from 0 to 127, unquoted, inside an operand of `git add`. A character of the allowlist is accepted, and every other one is declined. A second table puts each control character, the backslash, the backtick, and `$` inside single and double quotes, and `!` inside double quotes; each is declined.
    - New test `accepts the four forms with quoted text and a drive path`: call `Test-OrchestrationTaskTrialCommand` directly with a root below `C:/`, because other functions of the leg cannot join such a path on Linux. Cover each form, `--directory`, `env -u VIRTUAL_ENV`, a quoted absolute operand in W with a space, and `-oC:/` with a path in W. An operand on the same drive outside W is declined.
    - `allows a commit message with angle brackets and a message file` gets `-m 'feat!: x'` and a quoted non-ASCII message.
    - Every other existing case of the suite keeps its text and its expected result.
  - **Fail-before proof.** A test stops at its first failing case, so a script below `SCRATCH` records the result of every new case before the production edit. Write `<FEATURE>/evidence/regression-testing/fail-before.F3.<timestamp>.md` with `ExpectedExitCode:` for the failing run. A case that is already declined is named as a guard.
  - Acceptance: rows R-201 to R-209 and PF-201 pass, the proof has the earlier result of each F3 input, and the two copies are byte-identical.
- [x] [P1-T2] Correct the attribution text in `.dev/active/1337-parallel-task-and-model-trials/spec.md`, section `### Preimplementation gate leg`
  - Context:
    - Edit: `.dev/active/1337-parallel-task-and-model-trials/spec.md` | `### Preimplementation gate leg`
    - Match: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Test-OrchestrationTaskTrialCommand`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `declines each character outside the allowlist`
  - Replace the sentence about one record of `Read-CommandLineInvocationSegment` with the plain-text rule. State the operand rule for quoted values and its `git commit` exception, and that a message of several lines needs `-F`. Keep the table of forms.
  - Do not edit the brief or the orchestrate skill. Their text, one simple command in one of four forms and one command for each call, stays true.
  - Acceptance: a read of the section against the file header finds no contradiction and no sentence that requires one record of the earlier reader. The task check records this read. No acceptance-criterion text changes.

### Phase 2 — Remediation Gate and Self-Review

- [x] [P2-T1] [phase-gate] Run the remediation gate and record `<FEATURE>/evidence/qa-gates/remediation-gate.<timestamp>.md`
  - Stages 1 to 6 run across the repository, with the direct checks for files below `.claude/` and `Invoke-HarnessGeneration.ps1 -Check`.
  - The unit stage runs the union of the two task-check selections. It contains at least: the task trial, `ReleaseAllowance`, and `ParallelRecords` suites of the gate; `hook-dependency-guard-completeness.Tests.ps1`; `test_push_down_claude_resource_contracts.py`; and `test_push_down_pack_manifest_dependency_closure.py`. Pester runs in coverage mode. Python has no changed file and makes no coverage claim. TypeScript records "no selected tests" unless the rule selects one.
  - Acceptance: one clean pass with zero failing tests. The artifact lists the union and the rule for it, and each command, exit code, and count. The hook has at least 85 percent line coverage and no drop against `remediation-gate.2027-01-01T16-33.md`. Any fix or rewrite restarts the gate.
- [x] [P2-T2] Write a new complete reconciliation record `<FEATURE>/evidence/qa-gates/ac-reconciliation.<timestamp>.md` and check off AC-10 in `.dev/active/1337-parallel-task-and-model-trials/spec.md`
  - The record carries all rows of `ac-reconciliation.2027-01-01T16-33.md` and adds the rows of this plan. Each result names its source run. The earlier records stay unchanged.
  - Acceptance: AC-10 is checked with its passing tests. AC-14 and the last user-story criterion stay unchecked and pending the pull request. No criterion text changes.
- [x] [P2-T3] Run the self-review of the branch diff and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`: resolve the checklists through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and apply them to the diff from the merge base of `origin/main` and `HEAD`
  - Acceptance: one PASS, FAIL, or N/A row for each item, plus the rows "Superseded statements" and "Multi-runtime edge values", and no FAIL row. The artifact records the selector names and no absolute path. A FAIL row is fixed, and the phase restarts at P2-T1.

## Requirement Test Inventory

- R-201 | The chained command after an escaped backslash and a line break is declined | P1-T1 | TEST: denies each command outside the accepted forms
- R-202 | An absolute path outside W is declined after an escaped slash and between escaped quotes, bare and inside double quotes | P1-T1 | TEST: denies each command outside the accepted forms
- R-203 | Each ASCII character outside the allowlist is declined unquoted, including each quote that is not closed, and each allowlist character is accepted | P1-T1 | TEST: declines each character outside the allowlist
- R-204 | A control character, backslash, backtick, or dollar sign is declined in each quote type, and an exclamation mark in double quotes | P1-T1 | TEST: declines each character outside the allowlist
- R-205 | A quoted or attached operand with a path outside W or a parent segment is declined, also after `--` | P1-T1 | TEST: denies each command outside the accepted forms
- R-206 | A multi-line `-m` value is declined, and the detail keeps its opening words | P1-T1 | TEST: denies each command outside the accepted forms, and denies a command with a second segment in each order
- R-207 | Quoted messages with brackets, an exclamation mark in single quotes, or non-ASCII text, and a message file outside W, stay allowed | P1-T1 | TEST: allows a commit message with angle brackets and a message file
- R-208 | All four forms stay allowed, also with a drive path and a quoted operand in W | P1-T1 | TEST: allows each call type in a listed trial worktree, and accepts the four forms with quoted text and a drive path
- R-209 | The hook equals its bundle copy | P1-T1 | TEST: matches the bundle copies and the manifest
- PF-201 | An attached path with a later `=`, a parent segment before a comma, and an option word with an invisible character are declined | P1-T1 | TEST: denies each command outside the accepted forms
- R-210 | The spec states the plain-text rule, the operand rule, and the `-F` form | P1-T2 | NO-TEST: the feature spec has no contract suite; P1-T2 records the read of the section against the file header

## Pre-Mortem

- Review checklists: a reviewer could find another text that the shell reads differently. The rule is an allowlist on the raw text, and the table test covers every ASCII character, so the proof does not depend on single cases.
- Coverage: the defect was on covered lines, so coverage does not prove the correction. The fail-before proof and the table do, and P2-T1 also checks the per-file figure.
- Mirror parity: P1-T1 updates the Claude bundle copy in the same task. No fact of the execution-environment brief becomes false, so no brief-update task is needed.
- File size: the hook has about 255 lines and becomes shorter. The suite stays below the 500-line guidance.
- Test isolation: the remediation gate uses one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers when a test is selected, each re-run only after a fix.
- CI-only behavior: the drive-path test calls only string functions, so it gives the same result on Linux and Windows. The direct checks cover the dot folder that local folder scans skip.
- Evidence: each artifact uses a clock-read timestamp, repository-relative paths, and the token `SCRATCH`. The new reconciliation record is complete, because readers select the latest file.

## Write Set

- `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` (modify)
- `.dev/active/1337-parallel-task-and-model-trials/spec.md` (modify)

## Open Questions / Notes

- Some commands that were allowed are now declined, for example an unquoted `*` or `[`, a final line break, and `-m` attached to text with a slash. Each has an accepted spelling with quotes or a separate value.
- A quoted angle bracket in an operand, as in `git commit -am 'a > b'`, becomes allowed, because it is text for the shell. This settles an Info row of the code review.
