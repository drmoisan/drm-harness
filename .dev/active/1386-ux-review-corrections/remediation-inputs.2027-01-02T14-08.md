# Remediation Inputs - Issue #1386 (first review)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `684f735a581b886768747c730aebb1f325c8fe35`
- Base: `epic/ux-gated-workflow-integration`, merge base `6d4355ccad512488bfb8745d783ce4eb06350b5b`
- Source audits, in `.dev/active/1386-ux-review-corrections/`: `policy-audit.2027-01-02T14-08.md`, `code-review.2027-01-02T14-08.md`, `feature-audit.2027-01-02T14-08.md`
- Remediation plan target: `.dev/active/1386-ux-review-corrections/remediation-plan.2027-01-02T14-08.md` (copied from the plan template; the planner authors its content)
- Path reason: the correction changes what the write-boundary hook denies, which is a hook decision, so the light path is not available. No criterion text, exported name, or reason code changes.

## Finding F1: a hidden target is admitted when the working directory is the receipt store or its parent folder

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one condition in the two entry files, their bundle copies, tests, and the related texts of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `Get-UxWriteBoundaryEntryTarget` in `.claude/hooks/enforce-ux-write-boundary.ps1` (line 263) and `.codex/hooks/enforce-ux-write-boundary.ps1`, and both bundle copies.
- Observed with four gates approved, on both runtimes: with the envelope `cwd` at the store, `rm -rf *`, `rm $F`, `rm -rf "$PWD"`, and `for f in a b; do rm $f; done` are not refused; below the store, `rm G4.*.json` and `echo x > "G4.$ID.json"`; at the parent folder, `rm -rf *`, `rm -rf "$X"`, and `rm -rf ux-approval/*`. The Claude hook of the merge base refused each with `UX_BOUNDARY_TARGET_NOT_DERIVABLE`; the Codex hook of the merge base was not probed.
- Cause: the name rule reads the command text only. The operand of these records is not resolved to a path, so rule S does not find the store either.
- Expected: AC-4, and the store sentence of AC-36 of #1327. The form is not among the limits in `## Decisions`, the help, or the user guide.
- Correction: when at least one unresolvable record exists and no other store target was found, add the store target also when the resolved `cwd` equals the parent folder of the store root or lies below it. Compare whole segments against the real parent path and not against the folder name alone, so that another folder with the same name is not affected. An empty store root gives false. Keep one function text in both entry files.
- Results that must not change: a `cwd` of `.drm-harness-other`; a literal operand; a read-only text; every row of the present ApprovedGates files.
- Tests: in both ApprovedGates files, rows for the store, a folder below it, and the parent folder, each with no run, with no gate approved, and with four gates approved, and the near miss. Record fail-before evidence.
- Texts: state the rule in the help of both entry files, in the user guide, and in `### Write boundary: the store (AC-4)` of `spec.md`, with their text contract rows.

## Optional in the Same Cycle (not required for closure)

- F2: extend the limits sentence in the help, the user guide, and the specification to a folder name that a variable, a brace expansion, or an escape sequence forms in part.
- F3: `user-story.md` line 82 of #1327 and AC-36. The edit of `user-story.md` is outside the present "Not edited" rule of the plan, so the orchestrator first confirms that the relayed confirmation covers it.
- F4: say that the accepted cost applies to a text that names the folder, and not only to one that reads the store.

## After the Finding

- Clear the mark of AC-4 in `spec.md` when the cycle starts, and set it again, with no change of the text, after the verification passes.

## Verification

- Both ApprovedGates files, both `enforce-ux-write-boundary.Tests.ps1` and `enforce-ux-write-boundary.Targets.Tests.ps1` files, the policy file, the text contract file, and the parity suites pass through the launcher.
- Formatter and analyzer on each changed PowerShell file, named by path: 0 findings.
- Each entry file equals its bundle copy and stays at or above 85% line coverage, with each added line covered.

## Do Not Do

- Do not close F1 by adding the form to the limits; that would widen what the repository owner confirmed.
- Do not edit the reader files of #1385 or the reason codes.
- Do not weaken an existing test row.
