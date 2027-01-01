# Remediation Inputs: Planner fan-in route of the epic merge gate (Issue #1331)

Timestamp: 2027-01-01T17-52
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1331
Base: main
Merge-Base: 49e2fdcf90266083dd0d7efd4d952909058ae284
Reviewed-Head: 1a57241f4caf22e0ebabfb6c069dce4fe60c7b4d
Source review artifacts:
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/policy-audit.2027-01-01T17-52.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/code-review.2027-01-01T17-52.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/feature-audit.2027-01-01T17-52.md`

Remediation plan target: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/remediation-plan.2027-01-01T17-52.md`

The path is full only because the previous cycle was light. There is one contained finding. The mode is proportionate because no acceptance criterion, public interface, or file outside the branch diff changes. N1, F1 to F4, A1, and A2 are closed. The planner creates the plan file; this review did not create it.

## Finding N2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction is one small lookup function in a helper that this branch adds, and a scratch copy with it gave the expected results in both runtimes.
Finding-Scope: contained

- Location: every property read in `enforce-epic-merge-gate-direct-planner.ps1`, four copies.
- Observed: the helper reads properties through `Get-EpicMergeGateChildCiOrdinalProperty`, which compares names with `-ceq`. That operator ignores invisible characters, and the function returns the first match. Both gates admit the merge in these cases, where X is a key with an added zero-width space or soft hyphen:
  - `next_step` is `EPIC_EXECUTION_READY`, and an earlier X holds `P5` (probe Z1);
  - `head_sha` is missing, and X holds the operand (probe Z2);
  - `integration_branch` names another epic, and an earlier X names the target (probe Z3);
  - an epic checkpoint names the target, and an earlier X holds another text (probe Z4).
- Merge base: each command was denied at stage T in both runtimes.
- Expected: AC-3, AC-6, AC-11, AC-15, and the comparison rules of `spec.md`, which require property names to be compared by code unit.

Required result:

1. The helper has its own property lookup that compares names with `[string]::Equals` and `StringComparison.Ordinal`. It returns `$null` for a value that is not a JSON object, and it returns an array value without unrolling it, as the present function does. Every property read in the helper uses it.
2. Z1 gives the K2 text, Z2 the K6 `head_sha` text, and Z3 and Z4 the stage T text. No git call is added.
3. Fixture rows in both runtimes cover the four cases, and also an invisible variant of `purpose` or `preparation_status` in `planner_worktrees[]` (K5) and of `preflight_status` in `features[]` (K6). Each row fails before the correction. Existing rows do not change.
4. The header of the helper and the comparison rules of `spec.md` name the new lookup. No acceptance criterion changes.
5. The four copies stay byte-identical, and the header's list of call-time dependencies stays correct.

## Orchestrator Additions to This Cycle

The orchestrator added these items before planning, from its own reading of the admit path. They are not findings of the review. They belong to the same class as N2: a checkpoint whose state is ambiguous must deny. Each one only narrows what is admitted.

### Addition A3: an epic checkpoint without a usable integration_branch

Remediability: autonomous
Finding-Scope: contained

- Observed: order 3 ignores an epic checkpoint object whose `integration_branch` is missing, null, blank, or not a string, and one whose value holds characters outside printable ASCII. Such a checkpoint cannot show that it does not name the target.
- Required result: order 3 gives the stage T text unless `integration_branch` of every epic checkpoint is a non-blank, trimmed, printable-ASCII string that differs from the target. A planner checkpoint whose `integration_branch` is present and neither null nor blank nor such a string gives the K1 readable-object text. A planner checkpoint whose value is missing, null, or blank names no branch, as today, because a second planner can be at an early stage.

### Addition A4: a repeated property name

Remediability: autonomous
Finding-Scope: contained

- Observed: `ConvertFrom-Json` keeps the last value of an exactly repeated name without an error. A planner checkpoint that records `next_step` twice, first `EPIC_EXECUTION_READY` and then a planning step, is admitted.
- Required result: a repeated name, compared by code unit after JSON unescaping, in any object of an epic or planner text makes the text unreadable: stage T for an epic text, and K1 for a planner text. The check is a pure function in the helper, for example over `System.Text.Json.JsonDocument`, which enumerates repeated names. Rows cover a top-level repeat, a repeat inside a `features[]` entry, a repeat written with a JSON escape, and an epic text.

### Addition A5: a near match of a terminal next_step

Remediability: autonomous
Finding-Scope: contained

- Observed: order 7 refuses the two terminal values only when they match exactly, so `EPIC_EXECUTION_READY` with a trailing space, in another case, or with an invisible character is admitted.
- Required result: `next_step` must be a trimmed printable-ASCII string, and it must not equal a terminal value when case is ignored. Otherwise the K2 text applies. Check the values that the `epic-plan` skill and the planner validator write during planning, so that no legitimate planning step is refused.

### Sweep

The plan includes one design check over the whole admit path of the helper: every comparison, default, collection read, and ignored value is listed with the reason why an ambiguous or unreadable input denies there. A gap found in that check is closed in this cycle with a row that fails first. This is the last remediation attempt of the loop.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the seven new suites, both enforce-epic-merge-gate-direct suites, the direct parity suite, and the ProcessReduction suites under tests/scripts/dev-tools/>`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`
- Direct `Invoke-ScriptAnalyzer` and `Invoke-Formatter` over the changed PowerShell files, because the local PoshQC run on Linux skips folders whose names start with a dot.
- `gh pr checks 1363` after the push.

## Do Not Do

- Do not change `Get-EpicMergeGateChildCiOrdinalProperty`, the leg, the gates, a validator, or the orchestrator-state rule. The shared function also decides execution-time merges.
- Do not relax a check or an existing row.
- Do not change `.claude/settings.json`.
- Do not check AC-1, AC-20, or AC-27 before CI has passed on the final head.

## Notes Outside This Cycle

- The shared lookup has the same weakness for execution-time decisions at the merge base. Add it to the follow-up issue.
- CI at the reviewed head was still running when this file was written. A failure there is a separate finding.
- The follow-up issue that both files under `evidence/other/` describe is still to be filed.
