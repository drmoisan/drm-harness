# ux-review-corrections (Issue #1386)

- Date captured: 2027-01-02
- Author: repository owner
- Status: Promoted -> .dev/active/1386-ux-review-corrections/ (Issue #1386)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

UX workflow: corrections from the review of the whole integration pull request #1384. Part of epic #1325. Follow-up to #1327, #1328, #1329, and #1330.

- Issue: #1386
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1386
- Last Updated: 2027-01-02
- Work Mode: minor-audit

## Summary

A review of pull request #1384 at 6d4355ccad512488bfb8745d783ce4eb06350b5b found five defects or gaps that no child review had found, because each lies between two children of epic #1325. The epic orchestrator confirmed each in the code.

1. On Codex, `record-subagent-routing-attestation.ps1` reads routing receipts from three state files only. The UX coordinator skill stores them in `artifacts/orchestration/ux-state.json`. The start of a UX agent is then recorded as not validly routed, and its tool calls and its stop are refused.
2. On both runtimes, `Get-UxWriteBoundaryTargetCode` in `ux-write-boundary-policy.ps1` returns UX_BOUNDARY_TARGET_NOT_DERIVABLE before it considers the gate states. After G1 to G4 are approved, ordinary commands such as `mkdir -p "$OUT/x"` stay refused for all later work.
3. The `ux-design` skill tells the coordinator to write JSON input files for the Penpot adapter to the temporary folder of the system. The Claude preimplementation gate classifies by extension and refuses them there too.
4. On Codex, the SubagentStart and SubagentStop matchers cover the generated profile names such as `ux-designer-c3`, not the base names. The skill does not say that the base names may not be started.
5. In a destination with `core.autocrlf=true`, a checkout may change text files under `.dev/ux/`, so that approvals bound to their bytes become stale. This is reasoned, not tested.

## Environment

- OS/version: Linux
- Python version: not applicable (PowerShell 7 hooks and Markdown skills)
- Command/flags used: reading of the code at the head of pull request #1384
- Data source or fixture: none

## Steps to Reproduce

1. Finding 1: on Codex, start a UX agent whose routing receipt is only in `artifacts/orchestration/ux-state.json`.
2. Finding 2: with G1 to G4 approved and a UX run active, run `mkdir -p "$OUT/x"`.
3. Finding 3: on Claude Code, write an adapter input file with the extension `.json` to the temporary folder of the system before the gate admits implementation writes.

## Expected Behavior

The corrections stated in the acceptance criteria.

## Actual Behavior

1. The attestation records the start as not validly routed.
2. The call is refused with UX_BOUNDARY_TARGET_NOT_DERIVABLE.
3. The preimplementation gate refuses the Write call.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: none

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Each finding lies between two children of epic #1325, so no child review found it. The change for finding 2 is an exception to AC-36 of #1327, which says that such targets are refused while a run is active. The main session decided the exception (MS-12), and it is on the list for the repository owner. The store path rule is not changed.

Corrections from the research:

- Finding 3 is narrower than stated. The Claude gate allows a `.json` file in the temporary folder through its scratch rule (#1026). It refuses the file when that rule does not apply, for example when a registered worktree lies under the temporary folder, in an epic scope, or for `apply_patch` on Codex. A `.txt` file that holds JSON is accepted in all of these cases.
- Gates have no status with the name revoked. The recorded status is `reopened`. The hook does not compute hashes again, so an approval counts as current when no recorded gate status is `stale` or `reopened`.
- Texts such as `rm -rf ~/.drm-harness/ux-approval/*` are refused today only as targets that cannot be derived, and only while a run is active. The change for finding 2 would permit them, so AC-4 needs a check that recognizes a text that names the store. That check also refuses a text that reads the store and writes to a target that cannot be derived.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: the Codex routing attestation, the write-boundary policy, and the gate classification of the adapter input file
- [ ] Integration scenario to retest: none
- [ ] Manual verification notes: none

## Acceptance Criteria

- [ ] AC-1: The Codex routing attestation also reads `ux-state.json`. A valid receipt there gives a valid attestation. A missing receipt and a wrong one (another agent, profile, or model) stay invalid, and a malformed file fails closed as for the other state files. Failing test first; hook and bundle copy are equal. Every other Codex hook that reads routing receipts for the same agent start, tool call, or stop is checked, and the record names each with its result.
- [ ] AC-2: When all four gates are approved and current, a target that cannot be derived is not refused with UX_BOUNDARY_TARGET_NOT_DERIVABLE, on both runtimes. Tests cover `mkdir -p "$OUT/x"`, `npm test > "$LOG" 2>&1`, `rm -rf build/*.tmp`, and a heredoc written to `"$TMPDIR/a.txt"`.
- [ ] AC-3: With any gate not approved, stale, or revoked, or with a run state or profile that cannot be read, the refusal of AC-2 is unchanged. Tests cover each gate and each of these states.
- [ ] AC-4: The approval receipt store is refused in every state, all gates approved included, also for a text that cannot be read but names the store.
- [ ] AC-5: The change to the scope of AC-36 of #1327 is stated in the help block, the user guide, and this issue. The text of AC-36 is not edited.
- [ ] AC-6: The `ux-design` skill and the Penpot runbook name one input-file form that the unchanged preimplementation gate and the adapter both accept. A test runs the gate classification and the adapter's file reading on that form. The gate is not changed.
- [ ] AC-7: The Codex skill text states that only the generated profiles of the UX agents may be started, and why. No configuration is changed.
- [ ] AC-8: The user guide documents the rule `.dev/ux/** -text` for the `.gitattributes` file of a destination, with its reason, and says that the effect was not tested.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
