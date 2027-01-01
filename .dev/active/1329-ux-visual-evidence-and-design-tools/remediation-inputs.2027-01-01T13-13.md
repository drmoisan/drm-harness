# Remediation Inputs: UX visual evidence and design tools (Issue #1329)

Timestamp: 2027-01-01T13-13
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1329
Base: epic/ux-gated-workflow-integration
Merge-Base: ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9
Reviewed-Head: 5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47
Source review artifacts:
- `.dev/active/1329-ux-visual-evidence-and-design-tools/policy-audit.2027-01-01T13-13.md`
- `.dev/active/1329-ux-visual-evidence-and-design-tools/code-review.2027-01-01T13-13.md`
- `.dev/active/1329-ux-visual-evidence-and-design-tools/feature-audit.2027-01-01T13-13.md`

The path is full only because the prior cycle was light. Both findings are contained. The fixes change no acceptance criterion, public parameter, validator contract, or hook decision, and no file outside the branch diff.

F1, F2, and F3 of the prior cycle are closed for their recorded reproductions. All reproductions below use `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` in a scratch directory with `"fixture": true` observations. No Penpot tool is needed.

## Finding F4

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the module and its tests are on this branch, and the defect reproduces locally with synthetic observations.
Finding-Scope: contained

- Location: `.claude/lib/ux-evidence/UxPenpotObservation.psm1`, `Test-UxPenpotScope`.
- Observed: an identifier that is an empty list, or a list with only a null element, counts as equal to the target, because `-cne` filters a list and the empty result is false.
- Expected (`spec.md`, resume procedure and adapter entry): an observed identifier that differs from the target or is absent gives `PENPOT_SCOPE_MISMATCH`.
- Reproduction 1: `verify-scope` for `f1/p1/b1` with an observation whose three identifiers are `[]`. The result is `recorded: true`, exit 0.
- Reproduction 2: an open write on `f1/p1/b1`; `resume` from session B; `resume` again with `"board_id": []` and an empty `marker_op_ids`. The result is `next_action: dispatch`, exit 0.
- `record -State confirmed` and `export` accept the same observation.

Required result:

1. An observed identifier that is not a non-empty text is a difference and is named in the message. `Test-UxNonEmptyString` already makes this check.
2. The rule holds for `verify-scope`, `record -State confirmed`, `export`, and both forms of `resume`. Nothing is recorded, no entry is returned, and an open write stays open.
3. Tests in `tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1` cover each of the three identifiers with an empty list, a list that holds null, and a list that holds the correct text. One `resume` case in `tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1` covers the empty list. The cases fail before the fix.

## Finding F5

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script and its tests are on this branch, and the defect reproduces locally with synthetic observations.
Finding-Scope: contained

- Location: `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, `Get-UxObservationRefusal` with `-AllowFailure`.
- Observed: `record -State failed` accepts an observation classified as `PENPOT_NOT_CONFIGURED`. The write is closed, and `next` gives `dispatch` without a probe.
- Expected (`user-story.md`, scenario 3): an observation that shows no tool call proves nothing about the dispatched write. The write stays open, and `resume` probes it.
- Reproduction: `record -State dispatched`; `record -State failed` with an observation whose `tool` is null, or with an empty JSON object; `next`. The last result is `next_action: dispatch`, exit 0.

Required result:

1. `failed` with an observation classified as `PENPOT_NOT_CONFIGURED` gives that code, appends nothing, and keeps the write open; `next` then gives `probe`.
2. `failed` with `PENPOT_UNKNOWN_ERROR`, with `PENPOT_UNSUPPORTED_OPERATION`, with a successful observation of the correct target, or with `-OwnerDecision` and no observation stays accepted.
3. Tests in `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1` cover the fixture `not-configured` and an empty object, and fail before the fix.
4. The adapter entry section of `spec.md` names the code beside `PENPOT_DISCONNECTED`, with its reason. The acceptance criteria stay unchanged.

## Shared Work

- Refresh the bundle copies below `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/`.
- Runbook guidance for notes N7 and N8 may be added in the same change: after a disconnect or an error that does not show a refused write, use `resume`; use `failed` only for a refused write or a read that shows the missing shape. This is optional and not a finding of this cycle.
- Verification: the remediation gate in phase-gate form with coverage, over the union that `remediation-gate.F1-F3.2027-01-01T13-07.md` lists.

## Do Not Do

- Do not weaken the lock, the re-dispatch limit, or an existing assertion.
- Do not add a failure code or change an acceptance criterion.
- Do not call a Penpot tool, and label every new observation as a fixture.

## Notes Outside This Cycle

- Notes N1 to N8 in the code review need no change before the merge.
- The re-review checks three criteria again: "UX-12 explicit targets" and "UX-12 idempotent resume" in `spec.md`, and "UX-12: writes require explicit file, page, and board targets ..." in `user-story.md`.
- Seven criteria wait for integration CI, and the live check waits for the owner's sign-in.
