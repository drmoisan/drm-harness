# ux-penpot-live-check-corrections (Issue #1369)

- Date captured: 2027-01-01
- Author: drmoisan
- Status: Promoted -> .dev/active/1369-ux-penpot-live-check-corrections/ (Issue #1369)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

Part of epic #1325. Follow-up to #1329. Depends on #1329.

- Issue: #1369
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1369
- Last Updated: 2027-01-01
- Work Mode: minor-audit

## Summary
The live Penpot check (UX-12) passed on 2027-01-01. It also showed that the adapter and its runbook rest on three assumptions that differ from the live behavior.

## Environment
- OS/version: Linux
- Python version: not applicable (PowerShell 7)
- Command/flags used: `Invoke-UxPenpotAdapter.ps1`, resume fallback without plugin data
- Data source or fixture: values read back in the live check, 120.0000048 and 119.9999976 for a width set to 120

## Steps to Reproduce
Finding 1 comes from the code and the live values. The fallback was not run, and no test reproduces it yet.

1. Journal a write that sets a width of 120.
2. Resume the open write with a probe that has no plugin data and reads the width back as 120.0000048.
3. `Compare-UxPenpotReadBack` in `.claude/lib/ux-evidence/UxPenpotJournal.psm1` compares the two values exactly.

## Expected Behavior
1. A numeric property that differs only by floating-point noise counts as equal, so an applied change is confirmed.
2. The runbook states that in Claude Code a PNG export is saved as a file and can be stored, and keeps the SVG route.
3. The runbook states where to read the required `session_id`: `penpot.currentUser.sessionId`.

## Actual Behavior
1. An applied size change is judged absent and released for a second dispatch. An applied create is judged partial and blocked.
2. Runbook assumption I1 says that the agent cannot store a PNG export.
3. The runbook asks for a session id and does not say where it comes from. An empty value is reported as `PENPOT_DISCONNECTED`.

## Logs / Screenshots
- [x] Attached minimal logs or screenshot
- Snippet: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/other/penpot-live-check.2027-01-01T19-12.md` on `epic/ux-gated-workflow-integration`

## Impact / Severity
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Finding 1 affects only the fallback used when plugin data is unavailable. There it can repeat a write that was already applied.

## Suspected Cause / Notes

Finding 1 follows from reading the code; the fallback was not run.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: the tolerance on both sides of the limit and the exact comparison of other types.

## Acceptance Criteria
- [ ] `Compare-UxPenpotReadBack` treats two numeric property values as equal when they differ by no more than a small, named, documented tolerance.
- [ ] Tests with 120.0000048 and 119.9999976 for a payload value of 120 return `full` for a property change and for a create.
- [ ] A numeric difference above the tolerance is still a difference, with tests on both sides of the limit.
- [ ] Strings, booleans, nulls, and a number compared with a string keep the exact comparison, with a test for each.
- [ ] The operation id and the journal format do not change.
- [ ] The runbook records the observed I1 result for Claude Code and keeps the SVG route.
- [ ] The runbook names `penpot.currentUser.sessionId` as the source of `session_id` and states that an empty value is reported as `PENPOT_DISCONNECTED`.
- [ ] The bundle copies are byte-identical to the changed files.

## Next Step

- [x] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
