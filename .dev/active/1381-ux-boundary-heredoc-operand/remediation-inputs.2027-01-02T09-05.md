# Remediation Inputs - Issue #1381 (re-audit 1)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `eb983edd431af5a4d20f1f81f3a923aecc37ac0c`
- Base: `epic/ux-gated-workflow-integration`, merge base `4e067b323f3284ad7cd7f720ebba74cb9d900e29`
- Source audits, in `.dev/active/1381-ux-boundary-heredoc-operand/`: `policy-audit.2027-01-02T09-05.md`, `code-review.2027-01-02T09-05.md`, `feature-audit.2027-01-02T09-05.md`
- Remediation plan target: `.dev/active/1381-ux-boundary-heredoc-operand/remediation-plan.2027-01-02T09-05.md` (header only; the planner authors its content)
- Path reason: the correction changes what the write-boundary hook refuses, which is a hook decision, so the light path is not available. No criterion, exported name, or file inventory changes, so the cycle is proportionate.
- F1 of the prior review is closed.

## Finding F6: a literal attached target directory in the receipt store is not recognized after a counted span

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one line of one function, its three byte copies, and test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

SPAN(x) is the word `"$(cat <<'WORD' ... WORD )"` with the body x. STORE is a fixture path under the approval receipt store.

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandBlindTarget`, line 312 (the loop that collects the words). Byte copies in `.codex/hooks` and both bundles.
- Observed: each text gives a record, `Word` holds the option and the path as one word, and the entry hook reports no store target, so the call is not refused without a run:
  - `cp SPAN(docs/a.md) -tSTORE`
  - `cp SPAN(docs/a.md) --target-directory=STORE`
  - `cp docs/b.md SPAN(docs/a.md) --target=STORE`
  - `cp SPAN(docs/a.md) "--target-directory=STORE"`
  - `mv SPAN(docs/a.md) --target-directory=STORE`
  - `mv SPAN(docs/a.md) -ftSTORE`
  - `cp > SPAN(docs/o) -tSTORE`
- Comparison: the merge base gives an exact store target for each of these texts. `cp --target-directory=STORE SPAN(docs/a.md)` and `cp SPAN(docs/a.md) -t STORE` give a store target at the head.
- Cause: the line feeds of a span end the command in each blind text, so the option after the span is not read as an option of `cp` or `mv`, and the word split does not separate the value from the option name.
- Same cause, present at the merge base as well: `cp $(echo docs/a.md) --target-directory=STORE`.
- Expected: rule S. The path is recognized, and the call is refused with and without a run on both runtimes, as at the merge base.
- Correction, one way: in the word loop, add the value of each word of the form `-tVALUE` (a short cluster that ends in t, as the parser reads it) and `--name=VALUE` as a further word, and keep the whole word. A scratch candidate with this change fits in the existing line. It gave 0 lost store paths in 6000 generated texts, 0 misses in 5000 further texts, no added or removed record, and no difference in the targets and records of 4000 texts without a span.
- Side effect to state in the help text or the plan: a text with a record that reads a receipt-store path through such an option is refused as well. This is in the fail-closed direction and equals the present effect of a separate word.
- Tests, with fail-before evidence: the texts above and the substitution text as rows of `returns the store path as a word for <Form>` in `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`; at least one `cp` and one `mv` text as `denies <Form> <StateCase> with <Code>` rows, with and without a run, in both `enforce-ux-write-boundary.Tests.ps1` files. The option before the span is a row that passes before the edit.

## Verification

- The launcher `pester` suite with `-TestPath` over the Pester union of [P1-T9] of `plan.2027-01-02T01-49.md`, with coverage of CMD and STRUCT in both hook trees at or above 85%.
- A comparison of the reader at the merge base and at the corrected head over generated texts that hold a span beside literal paths: no text may lose the store path.
- Formatter and analyzer with the repository settings on each changed PowerShell file.
- Equal hashes of the four copies of `ux-write-boundary-command.ps1`, at most 499 lines.

## Do Not Do

- Do not close the finding by adding it to the limits of rule M.
- Do not change the entry hooks, the scan file, the policy file, the shared scanner, the reason codes, or the counted positions of decision MS-6.
- Do not weaken or remove an existing test row.
- F2, F3, F4, and F5 of the code review are not part of this cycle.
