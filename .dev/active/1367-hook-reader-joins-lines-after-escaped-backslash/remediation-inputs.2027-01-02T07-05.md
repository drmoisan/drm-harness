# Remediation Inputs: fallback B for Issue #1367

Timestamp: 2027-01-02T07-05
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1367
Base: main
Source: `evidence/other/safety-stop-payload-condition.2027-01-02T07-05.md` and the decision of the main session of 2027-01-02 (not an owner directive), recorded in `remediation-inputs.2027-01-02T06-50.md`
Remediation plan target: `remediation-plan.2027-01-02T07-05.md` in this folder

BS is a backslash, LF a line feed.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the reader returns to the content of main; the gate rules are on this branch.
Finding-Scope: design

- Observed: every measured form of the new reading loses at least one correct denial.
- Decision: fallback B. The reader and every change that depends on it return to the content of main. Only the stricter gate rules stay: G1 to G4 and the push evaluation of F1, as far as they do not depend on the new reading.
- The defect of the issue title stays open. This change does not close issue #1367.

Required result:

1. The four copies of `hook-command-payload.ps1` equal main. The classify helper, the command-form helper, `validate-bash.ps1`, and the targets helper are not changed.
2. The production change is exactly these files and copies: `enforce-epic-merge-gate-command.ps1`, `enforce-epic-merge-gate-direct.ps1`, `enforce-epic-merge-gate.ps1` (four copies each), and `enforce-pr-author-skill.ps1` (two copies). Their present content is the starting point. Any comment in them that describes the new reading is corrected.
3. The tests of the new reading are removed: `hook-command-payload.LineContinuation.Tests.ps1` and `hook-command-consumers.Issue1367.Tests.ps1`.
4. In the other branch test files, a row that depends on the new reading is removed, and each such row is named with its text and its decision on main. Every other row stays and passes. No row is given a weaker expected value without a stated reason.
5. No denial of main is lost. With an unchanged reader, each gate rule only adds denials. The comparison proves this for the full decision of the merge gate and the direct leg in both runtimes and of the author gate on Claude: no text changes from denied to allowed. One such text stops the work.
6. One plain merge of one pull request, alone in its command, stays admitted.
7. `spec.md`, `issue.md`, and the pull request body state that the reader defect stays open.
8. `if` block case: with the reader of main, the text that the earlier design would have admitted stays denied as today. The documents and the reviewer state this.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the harness with effective mocks exists.
Finding-Scope: contained

- A new comparison on the committed code, with positive controls for each of the three gates in the state of the comparison, above all the direct leg and the full merge gate.
- The comparison of 2027-01-01 did not reach the direct leg. Statements that rely on its `direct` rows are corrected.

## Do Not Do

- Do not design another reading of line breaks.
- Do not change `.claude/settings.json`, a hook registration, a manifest, `CLAUDE.md`, or `AGENTS.md`.
- Do not change the test files that `spec.md` lists as not writable.
- Do not start a governed command in a probe.
