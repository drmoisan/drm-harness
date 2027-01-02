# Preflight limit of the second remediation cycle

Timestamp: 2027-01-02T06-35
Plan: remediation-plan.2027-01-02T03-11.md
Result: PREFLIGHT: REVISIONS REQUIRED in the confirming preflight. The cycle allows one planner revision, so it halts with `blocked_preflight_iteration_limit`. No task of the plan was executed and no production file was changed by this cycle.

BS is a backslash and LF is a line feed.

## State of the Branch

- The reader on the branch still has the defect F3: two texts of the stop record lose a denial. **The branch must not merge in this state.**
- The correction of F1 is committed with its tests. The corrected comparison harness for F2 exists, and its controls are effective.
- The design of this cycle is decided: a text that holds `#`, `<<`, or a backslash directly before CRLF is read as today, and so is every part of it that a hook reads again.

## Defects of the Plan

1. A new parameter of `Read-CommandLineInvocationSegment` breaks `PY-02` in `hook-command-payload.Tests.ps1`, a test of main.
2. A trigger inside an encoded PowerShell payload does not reach the payloads in it.
3. A trigger that only a payload holds does not reach the texts that `Get-TestExecutionCommandRecord` reads again.
4. `Get-BlockedPatternMatch` in `validate-bash.ps1` and `Get-OrchestrationCommandTarget` in `enforce-orchestration-preimplementation-gate-targets.ps1` read a segment again without the trigger. Both can lose a denial, so both files must change.

## Correction, Written and Measured in a Scratch Copy

1. `Read-CommandLineInvocationSegment` keeps its parameters and stores the result of the trigger test on the raw text in the reader context. Only `ConvertTo-CommandLineNormalizedText` gets the optional switch.
2. The command-form helper gets one function, `Read-TestExecutionOlderJoinRecord`. It normalizes with the switch, builds the reader context with the older join, and calls `Add-CommandLinePosixRecord`.
3. The shallow copy of the context is made in `Add-CommandLineWrapperExpansion`, with the value of the parent or of the trigger test on the payload. It covers POSIX and PowerShell payloads.
4. In `Get-TestExecutionCommandRecord`, the older join also applies to `ReRead` texts when the joined tokens of any record meet the trigger test.
5. In the two functions of defect 4, the segment that is read again gets the prefix `#` LF when the whole command meets the trigger test.
6. New rows: `LC-28` (encoded payload with a nested payload), `GC-16` (encoded payload before a text that is read again; no CRLF row), `GC-17` (`validate-bash.ps1`), and `GC-18` (command target). Each fails on the branch and passes at the merge base.
7. Scope, write set, AC-17, AC-19, AC-39, and the baseline and coverage tasks gain four copies each of `validate-bash.ps1` and `enforce-orchestration-preimplementation-gate-targets.ps1`. The Claude and Codex copies of `validate-bash.ps1` differ, and each equals its own bundle copy.
8. The comparison gains a control row for the runner names, encoded payloads, and assembled payloads with `--force` or `--hard` after the closing quote.

## Measurements of the Correction

- 223,671 distinct texts with a trigger: reader output and records equal to the merge base. No gate lost a denial for such a text.
- Direct leg, for each runtime: 25,392 pair texts and 15,000 seeded texts. 163 pair rows and 74 seeded rows lose a denial, none of them with a trigger, and no command that runs in them is denied alone.
- Other gates: every lost denial is admissible by design decision 9.
- Both stop texts and L1 are denied as at the merge base. The reader has 500 lines. Formatter and analyzer report nothing.
- No Pester suite ran against the corrected copy.
- The copy and its edit scripts are in the scratch store of the issue, folder `pf-r3-keep`.

## Next Step

The caller decides whether a further cycle may start. It would apply the correction above to the plan and to `spec.md`, and then run the preflight, the execution, a new review, and CI.
