# Remediation Inputs: UX visual evidence and design tools (Issue #1329)

Timestamp: 2027-01-01T12-24
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1329
Base: epic/ux-gated-workflow-integration
Merge-Base: ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9
Reviewed-Head: 7c6d6caa0d5e0eac4fe1bb0bbfcb55afaf28ff4d
Source review artifacts:
- `.dev/active/1329-ux-visual-evidence-and-design-tools/policy-audit.2027-01-01T12-24.md`
- `.dev/active/1329-ux-visual-evidence-and-design-tools/code-review.2027-01-01T12-24.md`
- `.dev/active/1329-ux-visual-evidence-and-design-tools/feature-audit.2027-01-01T12-24.md`

The path is light because there are three findings, each is autonomous and contained, and no earlier cycle exists. The fixes use existing functions and failure codes. They change no acceptance criterion, public parameter, validator contract, or hook decision, and no production file outside the two named locations and their bundle copies.

All reproductions use `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` in a scratch directory with `"fixture": true` observations. No Penpot tool is needed.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the module and its tests are on this branch, and the defect reproduces locally with synthetic observations.
Finding-Scope: contained

- Location: `.claude/lib/ux-evidence/UxPenpotJournal.psm1`, `Resolve-UxPenpotResume`.
- Observed: a successful probe observation of another file, page, or board is evaluated for the open write. An empty `marker_op_ids` list then gives `dispatch`.
- Expected: a probe proves something only for the file, page, and board that it names.
- Reproduction: `verify-scope` and `record -State dispatched` for `f1/p1/b1`; `resume` from session B; `resume` again with an observation of `f1/p1/b2` and an empty `marker_op_ids`. The result is `next_action: dispatch`, exit 0.

Required result:

1. When the classified observation is a success and any of the three identifiers differs from `$open.target` or is absent, the function returns `PENPOT_SCOPE_MISMATCH` and no record. `Test-UxPenpotScope` already makes this comparison.
2. The rule applies to the marker probe and to the `read_back` fallback. The write stays open, and a later `resume` with a correct probe still works.
3. An observation with an error or without a session still gives `PENPOT_RESUME_BLOCKED`.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script and its tests are on this branch, and the defect reproduces locally with synthetic observations.
Finding-Scope: contained

- Location: `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, actions `record` and `export`.
- Observed: `record -State confirmed` and `export` accept a successful observation of another file or board and append a record with the target of the command line.
- Expected: a record states only what its observation shows for the stated target.
- Reproduction: with an open write on `f1/p1/b1`, `record -State confirmed` with an observation of `f2/p1/b9`; and `export` for `f1/p1/b1` with an observation of `f1/p1/b2`. Both give `recorded: true`, exit 0.

Required result:

1. `confirmed` and `export` with a successful observation whose identifiers differ from the target, or are absent, give `PENPOT_SCOPE_MISMATCH`, append nothing, and return no entry.
2. `failed` with an observation that supplies a different identifier is refused in the same way. An identifier that a failed observation leaves null is no difference.
3. `-OwnerDecision` without an observation, and `export` without an observation, behave as before.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script and its tests are on this branch, and the defect reproduces locally with a synthetic observation.
Finding-Scope: contained

- Location: `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`, action `record` with `-State failed`.
- Observed: an observation classified as `PENPOT_DISCONNECTED` is accepted as the basis of `failed`. The record closes the write, and `next` gives `dispatch` without a probe.
- Expected (`user-story.md`, scenario 3): after a disconnect the write stays open, and `resume` probes it.
- Reproduction: `record -State dispatched`, then `record -State failed` with an observation whose `error_text` is `tab appears to be suspended`, then `next`. The last result is `next_action: dispatch`.

Required result:

1. `failed` with an observation classified as `PENPOT_DISCONNECTED` gives that code, appends nothing, and keeps the write open.
2. `failed` with `PENPOT_UNKNOWN_ERROR` or `PENPOT_UNSUPPORTED_OPERATION` stays accepted, as the existing test requires.
3. `failed` with `-OwnerDecision` and no observation stays accepted.

## Light Fix Tasks

- [x] [P0-T1] Fix finding F1 in `.claude/lib/ux-evidence/UxPenpotJournal.psm1`; add cases to `tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1` for a probe with another file, page, and board, for the `read_back` fallback, and for a correct probe afterwards, each failing before the fix; state the rule in the resume section of `spec.md` and in section 6 of `.claude/lib/ux-evidence/penpot-live-check-runbook.md`.
- [ ] [P0-T2] Fix finding F2 in `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`; add cases to `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1` for `confirmed`, `failed`, and `export` with an observation of another target, each failing before the fix; state the rule in the adapter entry section of `spec.md`.
- [ ] [P0-T3] Fix finding F3 in `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`; add cases to `tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1` for a suspended tab and for no session, with `next` giving `probe` afterwards, each failing before the fix; state the rule in the adapter entry section of `spec.md`; then refresh the bundle copies below `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and run the task check with format, lint, and coverage for the three findings.

## Do Not Do

- Do not weaken the lock, the re-dispatch limit, or an existing assertion.
- Do not add a failure code or change an acceptance criterion.
- Do not call a Penpot tool, and label every new observation as a fixture.

## Notes Outside This Cycle

- Notes N1 to N6 in the code review need no change before the merge.
- The re-review checks the two cleared criteria again: "UX-12 idempotent resume" in `spec.md` and "UX-12: writes require explicit file, page, and board targets ..." in `user-story.md`.
- Seven criteria wait for integration CI, and the live check waits for the owner's sign-in.
