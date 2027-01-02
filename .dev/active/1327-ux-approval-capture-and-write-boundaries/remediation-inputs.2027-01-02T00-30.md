# Remediation Inputs - Issue #1327 (fourth review, after remediation cycle 3)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design

- Reviewed head: `4aebeeedf756353c4119506ebc44b82103353459`
- Base: `epic/ux-gated-workflow-integration`, merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`
- Source audits, in `.dev/active/1327-ux-approval-capture-and-write-boundaries/`: `policy-audit.2027-01-02T00-30.md`, `code-review.2027-01-02T00-30.md`, `feature-audit.2027-01-02T00-30.md`
- Remediation plan target: `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-02T00-30.md` (copied from `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`; the planner authors its content if a cycle is opened)
- Path reason: each correction changes what the write-boundary hook denies, which is a hook decision, so the light path is not available. No spec criterion, exported name, or file inventory changes.
- Prior findings: the forms that F13 of `remediation-inputs.2027-01-01T21-39.md` listed, F14, and F12 are corrected. F13 is not closed as a class: the three findings below are forms of ordinary command text that return no target, no unresolvable record, and no uncovered form.
- Attempt count: this is the fourth review. Three remediation attempts are used, which is the limit of the loop. Whether a further attempt is opened is a decision of the orchestration loop and the owner. The count was not used in any severity judgment.
- Probe evidence: `policy-audit.2027-01-02T00-30.md`, Appendix B, `### Parser probes` (269 texts; tables F16, F17, F18, and `Other differences`).

## Finding F16: the word `case` as an argument in a quoted substitution hides the later commands of the call (regression of cycle 3)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the lexical pass of the scan file and the fail-closed read of the parser file, their byte copies, and test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command-scan.ps1`, `ConvertTo-UxWriteBoundaryCommandText`, lines 289 to 300 (the `case` stack) and 303 to 307 (a body that is still open); `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, lines 481 to 490 (the fail-closed read). Byte copies in `.codex/hooks` and both bundles.
- Observed: each of these returns no record at the reviewed head, and returned the stated result at the pre-cycle commit `e57ab81a3`:
  - `x="$(echo case)"; touch src/a.ts` (before: target `src/a.ts`)
  - `x="$(grep -c case notes.txt)"; rm src/a.ts`, also with a line feed in place of `;` (before: target `src/a.ts`)
  - `echo "$(echo test case)" > src/main/a.ts` (before: one unresolvable redirection record)
  - `msg="$(git log --grep case -1)" && echo "$msg" > src/main/a.ts` (before: target `src/main/a.ts`)
  - `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval` (before: target `~/.drm-harness/ux-approval`, which is denied at all times under AC-38)
- Cause: inside a quoted `$( )` body the word `case` pushes the depth, and the next `)` at that depth is taken as a pattern closer. With `case` as an argument the body never closes, every character to the end of the text is written as spaces, and the fail-closed read of the body text meets the closing `)"` first, so the scanner reads the quote as an opening quote and the later commands stand inside it.
- Expected: AC-35 and AC-38 for the later command. A body that holds `case` as an argument ends at its `)`. Where the end of a body cannot be found, every modelled command word at a command position and every output operator in the rest of the text gives an unresolvable record, whatever the quote state.
- Correction, one way: treat a `)` as a pattern closer only in pattern position (after `in` or `;;`); when a body is still open at the end of the text and no `esac` was read, close it at the first `)` that balances without the `case` rule and read the rest as ordinary command text. In addition, make the fail-closed read of a body without its closer independent of the scanner's quote state.
- Results that must not change: the body with a real case statement (`x="$(case a in a) rm src/a.ts;; esac)"`, also with `(a)` patterns and two arms) returns its targets; `x="$(echo case; rm src/a.ts)"` and `echo "$(echo case) $(rm src/a.ts)"` return a record for `rm` (exact or unresolvable); `echo "$(echo in case)"; true` returns no record.
- Tests: add probe-table wrappers for a body that holds `case` as an argument before a later command and beside a redirection of the enclosing command, with a governed and an ungoverned path; add an AC-35 row and an AC-38 row with no run to both targets suites; correct the scan-suite row `the word case without esac`, whose expected body text ends in `)"`. Record fail-before evidence.

## Finding F17: a substitution inside a parameter expansion is not read

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the expansion frame of one function of the scan file, its byte copies, and test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command-scan.ps1`, `ConvertTo-UxWriteBoundaryCommandText`, lines 215 to 219 (the `expansion` frame skips every character up to the first `}`).
- Observed (no record): `x="${y:-$(rm src/a.ts)}"`, `echo "${y:+$(rm src/a.ts)}"`, `echo "${y:?$(rm src/a.ts)}"`, `echo "${y/$(rm src/a.ts)/z}"`, `echo "${arr[$(rm src/a.ts)]}"`, the backtick form, `echo "${y:-$(echo z > src/main/a.ts)}"`, `OUT="${OUT:-$(mkdir -p src/main/out && echo src/main/out)}"`, `echo ${y:-"$(rm src/a.ts)"}`, `x="$(echo "${y:-$(rm src/a.ts)}")"`, and `echo "${y:-$(rm -rf ~/.drm-harness/ux-approval)}"`.
- For comparison, correct today: `x=${y:-$(rm src/a.ts)}`, `x="${y:-"$(rm src/a.ts)"}"`, `cat <<EOF` with `${y:-$(rm src/a.ts)}` in the body, and `echo "${y:-z} $(rm src/a.ts)"` return the target. `echo "${x:-$(cat src/main/a.ts)}"` returns no record and must stay so.
- Expected: AC-35 and the addendum of the third-review inputs (a substitution body in every position, nested included). The form was not read before the cycle either.
- Correction: in the `expansion` frame, open a body at `$(` and at a backtick by the rules of the quoted span, return it when the expansion stands in a double-quoted span or the substitution is itself quoted, and read quoted spans inside the expansion so that a `}` in a quoted word does not end it. Where the end of the expansion cannot be found, read the rest fail closed.
- Tests: probe-table wrappers `FIXTURE="${FIXTURE:-$({C})}"` and `echo ${FIXTURE:-"$({C})"}`; one AC-35 row and one read-only row in both targets suites; scan-suite rows for the body of each form. Record fail-before evidence.

## Finding F18: an ANSI-C string with an escaped apostrophe hides the rest of the call

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the single-quoted span rule of one function of the scan file, its byte copies, and test files of the branch; the shared scanner file is not edited, and no external dependency or owner decision is needed.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command-scan.ps1`, `ConvertTo-UxWriteBoundaryCommandText`, lines 245 to 249 (a `$'` span is read as a single-quoted span that ends at the first apostrophe, as the shared scanner reads it).
- Observed (no record): `echo $'it\'s'; rm src/a.ts`, `x=$'\''; rm src/a.ts`, `echo $'a\'b' $'c\'d'; rm src/a.ts`, `printf $'a\'b\n' > src/a.ts`, and `git commit -m $'Don\'t break'` followed by `rm src/a.ts` on the next line.
- For comparison, correct today: `echo $'a' ; rm src/a.ts` and `echo $'a\nb'; rm src/a.ts` return the target.
- Expected: the probe duty of the third-review inputs (`## Probe Duty Before the Gate`, second item: scanner state after quoted text and an escaped quote before a later modelled command). The form was not read before the cycle either. It is less frequent than the forms of F16 and F17.
- Correction: in the lexical pass, read `$'` as a span that ends at the next apostrophe that no backslash precedes, and write each backslash pair inside it as two neutral characters in `Text`, so that the scanner sees a balanced span. Do not edit `hook-command-scanner.ps1`.
- Tests: the wrapper `echo $'fixture\'s'; {C}` in the group `Scanner state before a later command`; one AC-35 row in both targets suites; one scan-suite row that asserts the text length is kept. Record fail-before evidence.

## Optional in the Same Cycle (not required for closure)

- F19 of `code-review.2027-01-02T00-30.md`: a `#` after an escaped blank starts a comment (`echo a\ #b; rm src/a.ts` returns no record; target before the cycle). Do not start a comment when the blank is the second character of a backslash pair.
- F20: a `<<\EOF` body is read fail closed by rule H, because the shared scanner does not find its end. Pass hidden text to the fail-closed read only when the lexical pass did not place it in a quoted-delimiter heredoc frame.

## Probe Duty Before the Gate

- The generated table compares results and its expected results are derived, but its wrapper list decides what it can find. Before the gate, extend the wrapper list with the positions of F16 to F18 and with each frame kind of the lexical pass crossed with a later command: a body, a quoted span, an expansion, and a heredoc body, each ending normally, each holding the other kinds, and each holding a word that the pass treats specially (`case`, `esac`, `#`, `<<`).
- For every place where the lexical pass and the shared scanner read the same text differently, add a wrapper that puts a later write command after that text.
- Add one read-only command that holds the word `case` to the read-only list.

## After the Findings

- Check `AC-35` in `spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` again, with no text change, after the verification passes. This review reverted both check-offs in the working tree.

## Verification

- The probes of the tables F16, F17, and F18 of Appendix B return the exact target or an unresolvable record; the comparison rows and the rows under `Results that must not change` keep their results; every other probe row of Appendix B keeps its present result unless the plan states the change.
- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath` over the probe-table suite, the scan suite, `ux-write-boundary-command.Tests.ps1`, both `enforce-ux-write-boundary.Tests.ps1` files, both targets suites, `ux-write-boundary.Parity.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, and `ux-approve-skill-contract.Tests.ps1`.
- Formatter and `Invoke-ScriptAnalyzer` with the repository settings on each changed PowerShell file, named by path.
- Per-file line coverage of the parser file and the scan file in both hook trees stays at or above 85%.
- The parser file (493 lines) and `ux-write-boundary-command.Tests.ps1` (493 lines) stay below the 500-line bound of the parity suite; new code goes to the scan file (369 lines) and new cases to the probe-table, scan, and targets suites.

## Do Not Do

- Do not close a finding by narrowing AC-35, DD-8, or the covered-tools text, or by adding the form to the uncovered list in place of a correction.
- Do not change `hook-command-scanner.ps1` or `hook-command-heredoc.ps1`.
- Do not change the reason codes, the deny prefix, an exported name, or the policy file.
- Do not weaken or remove an existing test row, apart from the one scan-suite row that F16 names.
- Do not edit an expected result of the probe table by hand; a differing row is corrected in the code.
