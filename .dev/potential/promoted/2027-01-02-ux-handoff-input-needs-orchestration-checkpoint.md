# ux-handoff-input-needs-orchestration-checkpoint (Issue #1391)

- Date captured: 2027-01-02
- Author: repository owner
- Status: Promoted -> .dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint/ (Issue #1391)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1391
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1391
- Last Updated: 2027-01-02
## Summary

The UX workflow cannot finish on its own. Its last step writes `.dev/ux/<workflow-slug>/handoff/handoff-input.json`, and the preimplementation gate denies that write unless a ready orchestration checkpoint exists. The owner decided on 2027-01-02 that this file joins the UX record files that the gate already admits (decision CD-2 of epic #1325, confirmed on the same date).

## Environment

- OS/version: all supported systems
- Python version: not applicable
- Command/flags used: a file-tool write in Claude Code or Codex
- Data source or fixture: `main` at `5dcb9339e`

## Steps to Reproduce

1. Use a checkout without a ready orchestration checkpoint.
2. Write `.dev/ux/example/handoff/handoff-input.json` with the file tool.

## Expected Behavior

The write is admitted, as it is for `.dev/ux/application-profile.json` and for the approval records and manifests under `.dev/ux/<workflow-slug>/approvals/`.

## Actual Behavior

The write is denied with `PREIMPLEMENTATION_GATE_BLOCKED`.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

`$script:OrchestrationGateUxRecordPattern` in `enforce-orchestration-preimplementation-gate-ux-records.ps1` lists the admitted paths and does not contain the handoff input. The limit is documented in `docs/ux-gated-workflow.md` and in the `ux-implementation-handoff` skill.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: the exact path is admitted in Claude and Codex; a path with a `..` segment, another file in `handoff/`, another file name, a different letter case, and the same name outside `.dev/ux/` stay refused
- [ ] Integration scenario to retest: the documented flow from approval to handoff without an orchestration checkpoint
- [ ] Remove the limit from the guide and the skill in all copies
- [ ] The exemption gives no approval authority, and the write boundary and the approval store rules are unchanged

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
