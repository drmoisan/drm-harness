# Remediation Inputs: UX engineering handoff and distribution (Issue #1330)

Timestamp: 2027-01-02T11-17
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: proportionate
Issue: 1330
Base: epic/ux-gated-workflow-integration
Merge-Base: 338728e336d28c7570d86e341aa3d08595bc322a
Reviewed-Head: cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2
Source review artifacts:
- `.dev/active/1330-ux-engineering-handoff-and-distribution/policy-audit.2027-01-02T11-17.md`
- `.dev/active/1330-ux-engineering-handoff-and-distribution/code-review.2027-01-02T11-17.md`
- `.dev/active/1330-ux-engineering-handoff-and-distribution/feature-audit.2027-01-02T11-17.md`

The path is light because there are three findings, each autonomous and contained. Two are one-line corrections in one function with its copies and tests, and one is a name in the plan. No acceptance criterion, public interface, validator contract, or hook decision changes. No earlier remediation cycle exists.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the module, its copies, and its tests are on this branch, and the failure reproduces locally.
Finding-Scope: contained

- Location: `.claude/lib/ux-workflow/UxHandoffDocument.psm1`, `ConvertTo-UxHandoffBlock`, line 105.
- Observed: the mapping `{"Screen":"Editor","Keys":"Ctrl+S saves"}` is rendered as `- Ctrl+S saves: none`, and the writer exits 0.
- Expected: two bullets, `- Keys: Ctrl+S saves` and `- Screen: Editor`.
- Cause: `$Value.Keys` returns the JSON member `Keys` and not the key collection. `$Value.PSBase.Keys` returned both names in the review.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the module, its copies, and its tests are on this branch, and the failure reproduces locally with the existing section reader.
Finding-Scope: contained

- Location: `.claude/lib/ux-workflow/UxHandoffDocument.psm1`, `ConvertTo-UxHandoffBlock`, line 100.
- Observed: an input line `##` followed by a tab, or a line that holds only `##`, stays unchanged. The promotion reader ends the section there, and four subsections are missing from the issue body.
- Expected: the line is indented as a `## ` line is, and every subsection is copied.
- Cause: the guard pattern is `^## `, and the reader pattern is `^##\s+`. The pattern `^##(?=\s|$)` covered each such line in the review and left `###` lines unchanged.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the plan is a feature record on this branch.
Finding-Scope: contained

- Location: `plan.2026-12-30T20-19.md`, `## Spec Rule Test Inventory`, row A02.
- Observed: the named test does not exist.
- Expected: the row names `no acceptance or writer test file starts a process, writes a temporary file, or uses the network`.

## Light Fix Tasks

- [ ] [P0-T1] Fix findings F1 and F2 in `.claude/lib/ux-workflow/UxHandoffDocument.psm1` and its copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/`, add cases that fail before the fix to `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` (a member named `Keys`, `##` with a tab, `##` alone), and run the task check with the parity tests, recording the evidence.
- [ ] [P0-T2] Fix finding F3 in `.dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md`, row A02, by writing the existing test name.

## Orchestrator Additions

The orchestrator moved this cycle from light to proportionate, because F5 is a refusal that the MS-7 change of this branch lost. The cycle therefore also covers two non-blocking findings:

- F4: an object of the handoff input counts as empty when none of its members states something. An object with at least one member that states something stays complete, so an empty list beside a filled member is accepted. Tests: `[{"screen":"","states":[]}]` and the evidence `{"b":""}` are refused; `{"screen":"Editor","transitions":[]}` is accepted.
- F5: in `.claude/hooks/enforce-ux-agent-write-scope.ps1` and its bundle copy, one or more dots end a protected name when no word character or hyphen follows them. Tests: `ux-state.json.` and `approvals./G1-1.json` are refused; `ux-state.json.tmp` and `approvals.md` stay admitted.

- F2, extended: the next step of the documented procedure, `new_active_feature_folder`, reads the promoted entry with `getSection` of `extensions/drm-harness/src/lib/new-active-feature-folder/markdown.ts` (Python counterpart `scripts/dev_tools/new_active_feature_folder_markdown.py`), which ends a section at `^\s*##\s+`. A guard that only adds a leading blank moves the loss to that step, and a continuation line of a list item is affected as well. The guard therefore puts a backslash before the two number signs of each rendered input line that matches `^\s*##(?=\s|$)`, at every nesting level, inside and outside a code fence. `###` lines stay unchanged. The specification requires only that no line inside a section begins with `## `, so no criterion changes. The tests assert the result with the patterns of both readers. The reader files are not changed.

F6 to F8 need no change.

## Do Not Do

- Do not change the golden entry; neither correction affects it.
- Do not change the promotion reader.
- Do not mark the live `/ux-approve` check, the interrupted Penpot write, or a criterion pending integration CI as met.

## Notes Outside This Cycle

- F4 (objects with blank members) and F5 (trailing dot in the write-scope hook) are Minor. F5 changes a hook decision and does not fit the light path. Both are in this cycle by `## Orchestrator Additions`.
- After the correction, check `user-story.md` lines 46 and 49 again.
