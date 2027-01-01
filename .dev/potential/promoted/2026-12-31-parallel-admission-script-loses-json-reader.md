# parallel-admission-script-loses-json-reader (Issue #1354)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1354-parallel-admission-script-loses-json-reader/ (Issue #1354)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1354
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1354
- Last Updated: 2027-01-01
## Summary

Since PR #1350 (issue #1294), `Invoke-ParallelAdmission.ps1` cannot parse JSON when it runs as a script. `/parallel-add` therefore refuses every item and reports an open run as closed.

## Environment

- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable (PowerShell 7)
- Command/flags used: `pwsh -NoProfile -NonInteractive -File .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 guard-run -CheckpointPath artifacts/orchestration/parallel-orchestrator-state.json -ManifestMode open`
- Data source or fixture: the checkpoint of an open parallel run

## Steps to Reproduce

1. Check out `main` at or after the merge of PR #1350.
2. Run the command above against the checkpoint of an open run.
3. Observe the rejection and exit code 1.

## Expected Behavior

`guard-run` reads the checkpoint and accepts an open run. Every other subcommand that parses JSON works when the script is started with `pwsh -File`.

## Actual Behavior

`guard-run` rejects the open run because the JSON reader is not defined. `assess` fails for the same reason.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `PARALLEL_ADMISSION_REJECTED: run_closed: checkpoint ... could not be read (The term 'ConvertFrom-ParallelAdmissionJson' is not recognized as a name of a cmdlet, function, script file, or executable program. ...)`

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

No item can be added to a running parallel run. Items already admitted are not affected.

## Suspected Cause / Notes

- The script imports `ParallelAdmissionJson.psm1` and later imports `ParallelSchedulingInput.psm1`, which PR #1350 added.
- `ParallelSchedulingInput.psm1` itself imports `ParallelAdmissionJson.psm1` with `-Force`. That reload removes the function from the scope of the calling script.
- Reproduced in isolation: the function is present after the first import and absent after the second. With the two imports in the opposite order, it is present, and the scheduling functions are available.
- The existing tests dot-source the script in a Pester session and did not detect the defect. The reason must be established so that the new test does detect it.

## Proposed Fix / Validation Ideas

- [ ] Import `ParallelSchedulingInput.psm1` before `ParallelAdmissionJson.psm1` in the script and its bundle copy, and state the reason in a comment, as the script already does for the scheduling module.
- [ ] Add a regression test that fails on the unfixed script and exercises the module state that a real script start produces.
- [ ] Check every function that the script calls after its imports, and check other entry scripts that import `ParallelAdmissionJson.psm1` or `ParallelSchedulingInput.psm1`, for the same loss.
- [ ] Verify manually that `guard-run` and `assess` succeed when started with `pwsh -File`.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
