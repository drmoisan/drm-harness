# Issue update mirror

Timestamp: 2027-01-02T12-30
PostedAs: comment
URL: https://github.com/drmoisan/drm-harness/issues/1386#issuecomment-8306858717

The promotion tool does not copy these two sections of `issue.md` in the feature folder.

## Notes

Each finding lies between two children of epic #1325, so no child review found it. The change for finding 2 is an exception to AC-36 of #1327, which says that such targets are refused while a run is active. The main session decided the exception (MS-12), and it is on the list for the repository owner. The store path rule is not changed.

Corrections from the research:

- Finding 3 is narrower than stated. The Claude gate allows a `.json` file in the temporary folder through its scratch rule (#1026). It refuses the file when that rule does not apply, for example when a registered worktree lies under the temporary folder, in an epic scope, or for `apply_patch` on Codex. A `.txt` file that holds JSON is accepted in all of these cases.
- Gates have no status with the name revoked. The recorded status is `reopened`. The hook does not compute hashes again, so an approval counts as current when no recorded gate status is `stale` or `reopened`.
- Texts such as `rm -rf ~/.drm-harness/ux-approval/*` are refused today only as targets that cannot be derived, and only while a run is active. The change for finding 2 would permit them, so AC-4 needs a check that recognizes a text that names the store. That check also refuses a text that reads the store and writes to a target that cannot be derived.

## Acceptance Criteria

- [ ] AC-1: The Codex routing attestation also reads `ux-state.json`. A valid receipt there gives a valid attestation. A missing receipt and a wrong one (another agent, profile, or model) stay invalid, and a malformed file fails closed as for the other state files. Failing test first; hook and bundle copy are equal. Every other Codex hook that reads routing receipts for the same agent start, tool call, or stop is checked, and the record names each with its result.
- [ ] AC-2: When all four gates are approved and current, a target that cannot be derived is not refused with UX_BOUNDARY_TARGET_NOT_DERIVABLE, on both runtimes. Tests cover `mkdir -p "$OUT/x"`, `npm test > "$LOG" 2>&1`, `rm -rf build/*.tmp`, and a heredoc written to `"$TMPDIR/a.txt"`.
- [ ] AC-3: With any gate not approved, stale, or revoked, or with a run state or profile that cannot be read, the refusal of AC-2 is unchanged. Tests cover each gate and each of these states.
- [ ] AC-4: The approval receipt store is refused in every state, all gates approved included, also for a text that cannot be read but names the store.
- [ ] AC-5: The change to the scope of AC-36 of #1327 is stated in the help block, the user guide, and this issue. The text of AC-36 is not edited.
- [ ] AC-6: The `ux-design` skill and the Penpot runbook name one input-file form that the unchanged preimplementation gate and the adapter both accept. A test runs the gate classification and the adapter's file reading on that form. The gate is not changed.
- [ ] AC-7: The Codex skill text states that only the generated profiles of the UX agents may be started, and why. No configuration is changed.
- [ ] AC-8: The user guide documents the rule `.dev/ux/** -text` for the `.gitattributes` file of a destination, with its reason, and says that the effect was not tested.
