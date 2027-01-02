# Remediation Inputs - Issue #1381 (initial review)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `2322aa8a2be47bdd9685b60eb7aab2995896127d`
- Base: `epic/ux-gated-workflow-integration`, merge base `128a6b99208422720a4fca8f44d0ac510fab9cb9`
- Source audits, in `.dev/active/1381-ux-boundary-heredoc-operand/`: `policy-audit.2027-01-02T08-02.md`, `code-review.2027-01-02T08-02.md`, `feature-audit.2027-01-02T08-02.md`
- Remediation plan target: `.dev/active/1381-ux-boundary-heredoc-operand/remediation-plan.2027-01-02T08-02.md` (copied from the plan template; the planner authors its content)
- Path reason: the correction changes what the write-boundary hook refuses, which is a hook decision, so the light path is not available. No criterion, exported name, or file inventory changes, so the cycle is proportionate.

## Finding F1: a counted span of sed loses the words of the blind read when the in-place option stands after a span

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one condition of one function, its three byte copies, and test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

SPAN(x) is the word `"$(cat <<'WORD' ... WORD )"` with the body x. STORE is a fixture path under the approval receipt store.

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, line 423. Byte copies in `.codex/hooks` and both bundles.
- Observed, each with one record of kind variable, no `Word`, and no store target from the entry hook:
  - `sed SPAN(s/a/b/) -i SPAN(STORE)`
  - `sed -e SPAN(s/a/b/) -i SPAN(STORE)`
  - `sed s/a/b/ SPAN(STORE) -i`
- Comparison: `sed -i s/a/b/ SPAN(STORE)` and the literal spelling `sed s/a/b/ 'STORE' -i` give a store target.
- Cause: the line feeds of a span end the command in each blind text, so the in-place option after a span is not in the blind command of `sed`, and that command gives no record. CMD returns the blind result only when it holds a record or the command word holds a `$`; otherwise the exact read continues and gives a record without words.
- Expected: AC-1 and AC-3. A counted span of a command whose word was read goes through rules Q and S, so STORE is refused with and without a run on both runtimes.
- Correction, one way: pass `-SpanWord` also when no unmodelled prefix option was read and the command word holds no `$`. The blind reader then adds a record when it has none, and its result with the words is returned. The change fits in the existing line. A scratch candidate with this change gave 0 misses in 2500 generated texts, no additional refusal, and no difference in 4000 texts without a span. The label `command word` of the added record is not exact for an operand; a label such as the command name is preferable if it fits the line budget.
- Results that must not change: `sed -n SPAN(s/a/b/p) path` gives no record; `sed -i SPAN(s/a/b/) path`, `sed -i -e SPAN(s/a/b/) path`, and `sed -e SPAN(s/a/b/) -i path` keep the exact target; `sudo -s fixture-tool SPAN(x)` gives no record (stated limit); every commit-message row gives no record.
- Tests, with fail-before evidence: the three texts as rows of `returns the store path as a word for <Form>` in `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`; at least one of them as a `denies <Form> <StateCase> with <Code>` row, with and without a run, in both `enforce-ux-write-boundary.Tests.ps1` files; `sed -e SPAN(s/a/b/) -i path` as a row of `keeps the exact target of <Form>`.

## Verification

- The launcher `pester` suite with `-TestPath` over the Pester union of [P1-T9] of `plan.2027-01-02T01-49.md`, with coverage of CMD and STRUCT in both hook trees at or above 85%.
- Formatter and analyzer with the repository settings on each changed PowerShell file.
- Equal hashes of the four copies of CMD, at most 499 lines.
- After the gate, check AC-1 and AC-3 in `issue.md` again, with no text change. This review reverted both check-offs in the working tree.

## Do Not Do

- Do not close the finding by adding the option order to the limits of rule M.
- Do not change the entry hooks, the scan file, the policy file, the shared scanner, the reason codes, or the counted positions of decision MS-6.
- Do not weaken or remove an existing test row.
- F2, F3, and F4 of the code review are not part of this cycle.
