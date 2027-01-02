# Bug: ux-handoff-input-needs-orchestration-checkpoint (#1391)

- Issue: https://github.com/drmoisan/drm-harness/issues/1391
- Work Mode: full-bug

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

## Source

