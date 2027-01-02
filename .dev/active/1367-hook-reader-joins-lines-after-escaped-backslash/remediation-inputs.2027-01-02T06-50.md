# Remediation Inputs: Hook reader joins lines after an escaped backslash (Issue #1367), third cycle

Timestamp: 2027-01-02T06-50
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1367
Base: main
Source: finding F3 of `remediation-inputs.2027-01-02T03-11.md`, the open work on F1 and F2 of `remediation-inputs.2027-01-02T01-37.md`, and the record `evidence/other/preflight-limit.2027-01-02T06-35.md`
Remediation plan target: `remediation-plan.2027-01-02T06-50.md` in this folder

BS is a backslash and LF is a line feed.

## Decision That Opens This Cycle

The second cycle halted with `blocked_preflight_iteration_limit`. On 2027-01-02 the main session lifted that limit for exactly one new remediation cycle. This is a decision of the main session and not an owner directive. Its conditions are:

1. The cycle starts from the measured design of the preflight limit record.
2. AC-21 stays: no command that is denied today for a correct reason may become allowed.
3. If this cycle finds another lost correct denial, in the preflight, the comparison, or the review, no further correction is designed. The work changes to fallback B (see below).
4. The `if` block case is accepted. A merge inside an `if` block beside an unrelated push is denied today only because of a wrong join, and the gate already admits that `if` line on its own. `spec.md` and the pull request body state it openly, and the reviewer examines it.
5. One plain merge of one pull request, alone in its command, stays admitted under its existing conditions.
6. Every earlier statement that no denial was lost for the direct leg is corrected, because that comparison did not reach the leg.

## State at the Start of This Cycle

- `origin/main` is merged at 4469e890f. The merge changed no production hook file of this item.
- F1 is corrected and committed with its tests.
- F3 is open on the branch: the reader still loses two correct denials.
- No task of `remediation-plan.2027-01-02T03-11.md` was executed. That plan is closed, and its open work moves to the new plan.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: a scratch copy of every changed file with the correction exists and was measured.
Finding-Scope: design

- Location: `ConvertTo-CommandLineNormalizedText` in `hook-command-payload.ps1`, and every function that reads a part of a command text again.
- Observed: a comment that ends in one backslash hides a governed command from the gates. At the merge base a wrong join of a later even run had denied such texts. The corrected even-run rule removes that denial.
- Expected: no correct denial is lost.

Design decision, which replaces items 1, 2, and 8 of the decision list for F3 in the previous inputs; items 3 to 7 and 9 stay:

1. A text that holds `#`, `<<`, or a backslash directly before CRLF is read exactly as today. This includes every part of it that a hook reads again. Only other text gets the new reading.
2. `Read-CommandLineInvocationSegment` keeps its parameters. It stores the result of the trigger test on the raw text in the reader context. Only `ConvertTo-CommandLineNormalizedText` gets the optional switch `-OlderJoin`. A new parameter of the first function would break the row `PY-02` of `hook-command-payload.Tests.ps1`, a test of main.
3. The command-form helper `test-execution-command-form.ps1` gets one function, `Read-TestExecutionOlderJoinRecord`. It normalizes with the switch, builds the reader context with the older join, and calls `Add-CommandLinePosixRecord`.
4. The shallow copy of the context is made in `Add-CommandLineWrapperExpansion`, with the value of the parent or of the trigger test on the payload. It covers POSIX and PowerShell payloads, encoded payloads included.
5. In `Get-TestExecutionCommandRecord`, the older join also applies to `ReRead` texts when the joined tokens of any record meet the trigger test.
6. In `Get-BlockedPatternMatch` of `validate-bash.ps1` and in `Get-OrchestrationCommandTarget` of `enforce-orchestration-preimplementation-gate-targets.ps1`, the segment that is read again gets the prefix `#` LF when the whole command meets the trigger test.
7. `Get-OrchestrationGateWrappedPatternIndex` carries the state per queued text, as the previous plan states.

Required result:

- Each required result of F3 in the previous inputs.
- The four plan defects and corrections 1 to 8 of the preflight limit record are covered: new rows `LC-28`, `GC-16`, `GC-17`, and `GC-18`, each failing on the branch and passing at the merge base.
- The change covers four copies each of the reader, the classify helper, the command-form helper, `validate-bash.ps1`, and `enforce-orchestration-preimplementation-gate-targets.ps1`. The Claude and Codex copies of `validate-bash.ps1` differ, and each equals its own bundle copy. Scope, write set, AC-17, AC-19, AC-39, and the baseline and coverage tasks name these files. The declared radius contains them.
- The comparison has a control row for the runner names, and its sets include encoded payloads and assembled payloads with `--force` or `--hard` after the closing quote.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: a harness with effective mocks exists in the scratch store of the issue.
Finding-Scope: contained

- Required result: the full comparison of AC-21 runs on the committed production code after the correction, with positive controls that show for every gate, above all the direct leg and the full merge gate, that the harness state takes effect. The preflight may use the measurements of the previous preflight and does not repeat the full comparison unless the design changes.

## Corrected Statements

These files say or imply that the direct leg lost no denial. That result has no basis, because the function overrides did not reach the leg:

- `evidence/other/decision-comparison.2027-01-01T23-55.md`, rows `direct`
- every later summary in `spec.md`, in the evidence, and in the pull request body that relies on those rows

The evidence files get a dated correction note at their start and no change to their recorded data. `spec.md` and the pull request body get corrected text.

## Fallback B

The reader and every change that depends on it return to the content of main. Only the stricter gate rules stay: G1 to G4 and the push evaluation of F1, as far as they do not depend on the new reading. `spec.md`, the issue record, and the pull request state that the defect of the title stays open, and the pull request does not close issue #1367.

## Do Not Do

- Do not relax AC-21 or another criterion.
- Do not restore the old join for even runs in text without a trigger, except under fallback B.
- Do not change `.claude/settings.json`, a hook registration, a manifest, `CLAUDE.md`, or `AGENTS.md`.
- Do not change the test files that `spec.md` lists as not writable.
- Do not start a governed command in a probe.
