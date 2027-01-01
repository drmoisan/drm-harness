# Remediation Inputs: Planner fan-in route of the epic merge gate (Issue #1331)

Timestamp: 2027-01-01T15-25
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1331
Base: main
Merge-Base: 49e2fdcf90266083dd0d7efd4d952909058ae284
Reviewed-Head: 0c4ec6f795ced3be6dfc45f729a33f8a4dc79434
Source review artifacts:
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/policy-audit.2027-01-01T15-25.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/code-review.2027-01-01T15-25.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/feature-audit.2027-01-01T15-25.md`

Remediation plan target: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-plan.2027-01-01T15-25.md`

The path is full because there are four findings and three corrections change a hook decision from admit to deny. The mode is proportionate because no acceptance criterion, public interface, or file outside the branch diff changes. No earlier remediation cycle exists.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction is a local check in a helper that this branch adds, and the spec already requires ordinal comparison.
Finding-Scope: contained

- Location: `enforce-epic-merge-gate-direct-planner.ps1`, four copies.
- Observed: a `-C` path that differs from the recorded worktree only by a zero-width character, or by a backslash in place of a slash, is verified as the recorded worktree. Git merges in the other worktree, whose branch no planner checkpoint names (probes P1 and P2).
- Expected: AC-3, and the comparison rules of `spec.md`.

Required result:

1. The helper admits only when exactly one live entry has a root equal to the target root by code unit, and the branch of that entry equals the target branch by code unit. Otherwise it returns the stage T text.
2. A backslash in the `-C` value is refused with the K3 text. This also covers a backslash name that is a link and not a listed worktree.
3. The fixture gets rows for both runtimes: a zero-width character in `-C` with a second listed worktree, a composed against a decomposed accented path, and a backslash in `-C` with and without a second listed worktree. Each row fails before the correction. An accented path that matches exactly stays admitted.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction narrows one regular expression in a helper that this branch adds.
Finding-Scope: contained

- Location: `Get-EpicMergeGateDirectPlannerOperand` in `enforce-epic-merge-gate-direct-planner.ps1`, four copies.
- Observed: under PowerShell, `-m 'a’ origin/unlisted ‘b' <sha>` gives git a further merge head, and `-m --% <sha>` removes the verified operand, so git merges the upstream branch (probes P3 to P5).
- Expected: AC-7.

Required result:

1. A quoted word with a character from U+2018 to U+201B or from U+201C to U+201E is refused with the K3 text, both in the message value and in the `-C` value.
2. A bare word that starts with `-` or `@` is refused with the K3 text.
3. The fixture gets one K3 row for each: typographic single quotes, typographic double quotes, `--%`, and `@name`. The rows `ADMIT-MESSAGE` and `ADMIT-MESSAGE-QUOTED` stay admitted.
4. The plan lists the remaining differences between POSIX shells and PowerShell for the accepted characters and states why each one is safe.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: both gate files are in the branch diff, and the helper already denies on an empty string.
Finding-Scope: contained

- Location: the epic and planner checkpoint readers in `.claude/hooks/enforce-epic-merge-gate.ps1` and `.codex/hooks/enforce-epic-merge-gate.ps1`, with their bundle copies.
- Observed: a checkpoint file with zero bytes is read as absent, and the merge is admitted (probes P6 and P7).
- Expected: the issue's requirement to deny when the condition cannot be read, AC-4, and AC-15.

Required result:

1. Each of the four readers returns an empty string when the file exists and its content is `$null`. An absent file still gives `$null`. The decisions of the existing leg do not change, because it treats both values as no checkpoint.
2. A zero-length epic checkpoint gives the stage T text, and a zero-length planner checkpoint gives the K1 text. Tests prove this for both runtimes at the reader level without a temporary file.
3. Residual risk 7 is removed from the helper header, from `## Risks & Mitigations` in `spec.md`, and from the parity test. The link case of the code review's Minor row can take its place.
4. The `Current` fences of ledger entry 0017 that quote these lines are updated in the same commit, with `reduction: 0017` in the subject.
5. The Claude gate has exactly 500 lines, and a contract test sets that as its maximum.

## Finding F4

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the CI log states the cause, and the correction is one path expression.
Finding-Scope: contained

- Location: the planner reader in `.claude/hooks/enforce-epic-merge-gate.ps1`, and `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`.
- Observed: CI run 53155998237, `poshqc / PowerShell QC shard 1`, reports 7920 passed and 4 failed. The failed rows are `INCIDENT-ADMIT`, `GATE-K2-READY`, `GATE-READER-PATH`, and `GATE-ABSENT-FILE`. The message is `Cannot validate argument on parameter 'Path'` for a path that starts with a backslash.
- Expected: AC-1, AC-20, and AC-27.

Required result:

1. The reader joins the root and the relative path with a forward slash, as the epic reader does. F3 changes the same line, so both corrections belong in one task.
2. The four rows pass on Linux and on Windows. CI on the corrected head is the evidence for Windows.

## Orchestrator Additions to This Cycle

These items were added by the orchestrator before planning. They are not findings of the review. The garbled run reference in the Observed line of F4 was also corrected here.

### Addition A1 (same class as F1)

Remediability: autonomous
Finding-Scope: contained

- Location: `Get-EpicMergeGateDirectPlannerOperand` in `enforce-epic-merge-gate-direct-planner.ps1`, four copies; fixture rows `ADMIT-NO-C` and `ADMIT-C-RELATIVE`; residual risk 4.
- Observed: without `-C`, or with a relative `-C`, the gate verifies the session root, while git uses the shell's working directory. A `cd` in an earlier call can place that directory in another worktree, so the merge can land in a branch the gate did not verify. The spec accepted this as residual risk 4.
- Expected: the issue's safety requirement admits only the verified merge. The `epic-plan` skill already gives the command with an absolute `-C` path, so the narrower form does not affect the planner.

Required result:

1. The planner route admits only a command with exactly one `-C` whose value is absolute: it starts with `/`, or with a drive letter, a colon, and `/`. A missing or relative `-C` is refused with the K3 text.
2. The K3 text, the spec's order 8 row, and every asserting test state the absolute `-C` form as required.
3. The two rows become denial rows that fail before the correction. Residual risk 4 is removed from the header, the spec, and the parity test.
4. The decisions of the existing leg for execution-time merges do not change.

### Addition A2 (extends F4)

- Add a gate-level row to the Claude suite whose roots are Windows drive paths (`D:/...`), proving that the epic and planner readers receive `D:/.../artifacts/orchestration/...` and that the merge is admitted. The row must pass on Linux and on Windows, so the production path composition must not depend on an existing drive.
- For the Codex gate, make the planner and epic reader paths independent of the host separator and of an existing drive in the same way, and test the reader level with a drive path, if that is possible without changing another gate decision. Otherwise record the reason.
- Do not skip any row on Windows. Keep the existing `/synthetic-worktrees` rows.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the seven new suites, both enforce-epic-merge-gate-direct suites, the direct parity suite, and the ProcessReduction suites under tests/scripts/dev-tools/>`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`
- Direct `Invoke-ScriptAnalyzer` and `Invoke-Formatter` over the changed hook files, because the local PoshQC run on Linux skips folders whose names start with a dot.
- `gh pr checks 1363` after the push.

## Do Not Do

- Do not relax a check, an existing row, or the `-Path` validation of `Get-EpicOrchestratorCheckpointContent`.
- Do not add a git call; AC-18 limits an admitted merge to five.
- Do not change the existing leg suites or their decision table.
- Do not change `.claude/settings.json`, a validator, or the orchestrator-state rule.

## Notes Outside This Cycle

- After the corrections, AC-1, AC-3, AC-4, AC-7, AC-15, AC-20, and AC-27 need a new verification. Their boxes in `spec.md` are already checked.
- The follow-up issue for abort, continue, and main sync during planning is still to be filed.
