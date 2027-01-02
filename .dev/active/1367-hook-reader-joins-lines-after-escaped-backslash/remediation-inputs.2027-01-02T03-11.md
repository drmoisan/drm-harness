# Remediation Inputs: Hook reader joins lines after an escaped backslash (Issue #1367), second cycle

Timestamp: 2027-01-02T03-11
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1367
Base: main
Source: the safety stop of the first cycle, `evidence/other/safety-stop-direct.2027-01-02T03-12.md`, and the findings F1 and F2 of `remediation-inputs.2027-01-02T01-37.md`
Remediation plan target: `remediation-plan.2027-01-02T03-11.md` in this folder

BS is a backslash and LF is a line feed.

## State at the Start of This Cycle

- F1 is corrected in the four copies of the direct helper, with new test files for both runtimes. Task checks passed. The phase gate, the full suite, and the coverage check have not been run.
- F2 is corrected in the scratch harness, whose positive controls are effective. Its comparison artifact was not written, because the comparison met the stop condition.
- Tasks P1-T4 to P2-T6 of `remediation-plan.2027-01-02T01-37.md` are open. That plan is closed as failed. The new plan takes over its open work.

## Finding F3

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the reader and its tests are on this branch.
Finding-Scope: design

- Location: `ConvertTo-CommandLineNormalizedText` in `hook-command-payload.ps1`, in every copy.
- Observed: two seeded texts hold a `git merge` that a shell runs and that the direct leg denies alone. The texts are denied at the merge base and admitted on the branch. Example: `git -C /int push origin topic # c BS LF git -C /int merge --no-ff <sha> # c BS BS LF git -C /plain push --mirror origin`.
- Cause: the reader joins an odd run at the end of a comment, so the next command is read as part of the comment. At the merge base an incorrect join of the even run produced a denial that covered the hidden command. The corrected even-run rule removes that denial.
- Effect: AC-21 stops the change. The hidden command is hidden from every gate that uses the reader, so the other gates can lose a denial in the same way.
- Expected: a command that runs after a comment is visible to the gates.

Design decision:

1. A text that holds a `#` anywhere keeps the older join as a whole, in the same way as text that holds `<<` or a backslash directly before CRLF (R3). The `#` is tested on the raw text that the function receives, so a `#` in quotes, in a word, or after an escape also counts.
2. The reader output for such a text is therefore identical to the output of the merge base, and the gate rules G1 to G4 only add denials. No denial can be lost for it, whatever the position of the `#`.
3. A text without `#` holds no comment, so no comment can hide a command in it. Its rules (R1, R2, and R1 after an unclosed quote) stay as they are. The separate rule for text with a word-start `#` is removed.
4. Two more precise designs were drafted and rejected before execution. They ended a comment at the line break where the reader could prove that the `#` starts a comment. Each needed further conditions for quotes, substitutions, and payloads, and each missing condition could lose a denial. The simple rule is safe by construction.
5. Cost: a text that holds `#` is read as today, including today's incorrect join of an even run. This is a follow-up, not a regression. The issue describes two plain command lines and no comment.
6. The direct leg alternative in the stop record covers one gate only and would also deny an ordinary multi-line synchronization merge, so it is not used.
7. AC-21 is not relaxed.
8. Added after preflight: when the older join applies to a text, it also applies to every nested payload and substitution body that the reader takes from it. Without this, a payload assembled from several quoted parts is read again without its `#` and can lose a denial (text L1 of the preflight report). This replaces the claim of item 2 for such payloads.
9. Added after preflight, for AC-21: a command is judged in the form in which the text writes it. That form is the smallest part of the text that a shell accepts as one complete command and that holds the command, such as the whole `if` block, loop, negated command, pipeline, or split word. It is governed when its gate denies that form on its own in the same state. A comment is never part of a command, so a command after a comment is judged without the comment.
   - The stop texts and L1 are therefore losses that must not occur.
   - A text such as `push origin topic BS BS LF --mirror LF if true; then git merge ...; fi` is not one. Its gate admits the `if` line on its own today, and the denial came only from a join that added `--mirror` to an unrelated push. Each such form is listed by kind with this reason and stays a follow-up.

Required result:

- Both texts of the stop record are denied in both runtimes by the direct leg and by the full merge gate, as at the merge base.
- For every text with `#` in the comparison, the reader output is equal on both sides.
- A governed command that is continued with one backslash stays denied, also after a comment with an apostrophe.
- One plain merge followed by nothing else stays admitted.
- The reproduction of the issue, two command lines without `#`, is read as two commands.
- The reader keeps at most 500 lines and its copies stay identical.
- The comparison of AC-21 is complete for every gate with effective positive controls, and its texts include comments that end in one to four backslashes, before and after each kind of governed command.

## Do Not Do

- Do not relax AC-21 or another criterion.
- Do not restore the old join for even runs.
- Do not change `.claude/settings.json`, a hook registration, `CLAUDE.md`, or `AGENTS.md`.
- Do not change the test files of issue #1307.
- Do not start a governed command in a probe.
