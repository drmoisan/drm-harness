# Remediation Inputs - Issue #1327 (third review, after remediation cycle 2)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design

- Reviewed head: `b1a4652fa032ae81b19752e8589db5599ce4c26b`
- Base: `epic/ux-gated-workflow-integration`, merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`
- Source audits, in `.dev/active/1327-ux-approval-capture-and-write-boundaries/`: `policy-audit.2027-01-01T21-39.md`, `code-review.2027-01-01T21-39.md`, `feature-audit.2027-01-01T21-39.md`
- Remediation plan target: `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T21-39.md` (copied from `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`; the planner authors its content)
- Path reason: the correction changes what the write-boundary hook denies, which is a hook decision, so the light path is not available. No spec criterion, exported name, or file inventory changes, so the mode is proportionate.
- Prior findings: F9 and F10 of `remediation-inputs.2027-01-01T19-09.md` are closed. Every probe of those two findings returns the exact target or an unresolvable record, and the full confirmation pass on `68a0ce773` reports 0 failures. The finding below is another input class of the same function. It is present at the first-review head as well, and neither earlier review nor the executor's 332 probes covered it.
- Attempt count: this is the third review. Two remediation attempts are used and one remains.

## Finding F13: a modelled write command inside a double-quoted command substitution is not seen

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one function of one parser file, its three byte copies, and existing test files of the branch; it calls a scanner function that every caller already loads, and it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, line 361 (where `Opaque` is set from `Unbalanced` and `HasLiveSubstitution`) and lines 417 to 475 (where `Opaque` is used only for a redirection or a modelled command of the same record). Byte copies: `.codex/hooks/ux-write-boundary-command.ps1` and the two bundle copies under `extensions/drm-harness/resources/`.
- Observed (parser probes of this review, Appendix B of `policy-audit.2027-01-01T21-39.md`, table `Form of F13`): each of these commands returns no target, no unresolvable record, and no uncovered form, so the boundary hook gives no output and the write proceeds before G3 and G4:
  - `x="$(touch src/main/a.ts)"`
  - `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"`
  - `x="$(cp a.ts src/main/a.ts)"`, `x="$(mv src/main/a.ts b.ts)"`, `x="$(sed -i s/a/b/ src/main/a.ts)"`
  - `echo "$(rm src/a.ts)"` and `echo "a $(rm src/main/a.ts) b" && true`
  - an `echo` whose double-quoted substitution pipes `echo y` into `tee src/main/a.ts`
  - `echo "out: $(echo y > src/main/a.ts)"`
  - the backtick spellings inside double quotes, for example ``x="`touch src/main/a.ts`"``
  - `cat <<< "$(touch src/main/a.ts)"`
- For comparison, correct today: `x=$(mkdir -p src/main/n && cd src/main/n && pwd)` (unquoted) returns `src/main/n`; `echo "$(date)" > src/main/a.ts` and `rm "src/main/$(basename x)"` return an unresolvable record; `x="$(cat src/main/a.ts)"` returns no record.
- Cause: `Read-CommandLineSegment` does not end a record at `$(` or a backtick inside a double-quoted span. It keeps the text in the enclosing record and sets `HasLiveSubstitution`. The parser reads only the command word of the enclosing record, so the body of the substitution is never read as commands.
- Expected: AC-35 of `spec.md` for every modelled write command with a literal operand. The double-quoted form is the usual spelling of a command substitution, and neither DD-8, `## Enforcement Limits`, the skill, nor the hook help excludes it. The spelling without quotes is already read.
- Correction: for a record with `HasLiveSubstitution`, read the body of each command substitution of the record as commands. One way is to pass each body to `Read-CommandLineSegment` and process the returned records as units of their own, with the `cd` state of the enclosing command. Where a body cannot be delimited with confidence, fail closed: add an unresolvable record when the text of the body holds a modelled command word at a command position or an output operator. Apply the same rule to a backtick body inside double quotes, and to a nested substitution. Keep the existing `Opaque` handling of the enclosing record. Update the notes of the file. Copy the file byte for byte to its three copies.
- Results that must not change: a body of read-only commands gives no record (`x="$(cat src/main/a.ts)"`, `x="$(git rev-parse HEAD)"`); a heredoc body inside the substitution is not read as commands, so `git commit -m "$(cat <<'X'` with a body that names `rm src/main/a.ts` gives no record; a single-quoted text that holds `$(rm ...)` gives no record.
- Tests: add rows to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (both twins) for each modelled command (`>`, `>>`, `cp`, `mv`, `tee`, `sed -i`, `touch`, `mkdir`, `rm`) inside a double-quoted substitution with a governed operand, for the assignment form and the argument form, for a backtick body, for a nested substitution, for a `cd` inside the body before a relative operand (unresolvable), and for the three unchanged results above. Add AC-35 rows for `touch` and `mkdir` inside a quoted substitution, one ungoverned-path row, and one AC-38 row for the receipt store to `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`. Record fail-before evidence for the rows that expect a target or a denial.

## Probe Duty Before the Gate

- Before the remediation gate, probe the finished parser by input class, as cycle 2 did, with at least these classes for nested command contexts: a double-quoted substitution as an assignment value, as a command argument, as a here-string word, inside an `if` condition, and after a reserved word; a backtick body; two levels of nesting; a substitution beside a redirection of the enclosing command; a body with a pipe, a list, a group, and a heredoc. Record the probes under `evidence/other/`.
- This review did not probe about 100 forms of a second batch, because hooks refused the Bash call that held the case text and the call was not repeated (`policy-audit.2027-01-01T21-39.md`, Appendix B, `Hook refusals in this review`). The unprobed class is scanner state after quoted text, parameter expansions (`${x}`, `${x:-y}`, `${#x}`, `${arr[@]}`), arithmetic (`$((1<<2))`), an escaped quote, and a `#` inside a word, each followed by a later modelled command in the same command text, for example `echo ${x}; rm src/main/a.ts`. Include this class in the probes of the cycle. A form of this class that returns no target and no unresolvable record for the later command is within this finding's verification and is corrected in the same cycle.

## Optional in the Same Cycle (not required for closure)

- F14 of `code-review.2027-01-01T21-39.md`: `echo x >&$(cmd)` returns the target `cmd`; return an unresolvable record.
- F12 (narrowed): an operand that ends in a backslash (an escaped space) is split; mark it unresolvable or keep the space in the token.
- F11 (narrowed): report `timeout`, `stdbuf`, `eval`, and `trap` as an uncovered form.
- If the planner includes one of these, it needs its own inventory rows; if not, it stays an observation. The spec does not require them: see `### Judgment on the limits the executor reported` in the code review.

## After the Finding

- Check `AC-35` in `spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` again, with no text change, after the verification commands pass. This review reverted both check-offs in the working tree.
- Add inventory rows for the new cases to `## Requirement Test Inventory` of the remediation plan.

## Verification

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- Formatter and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` on each changed PowerShell file, named by path, because the files lie below dot folders.
- Per-file line coverage of `ux-write-boundary-command.ps1` in both twins stays at or above 85%, read from `artifacts/pester/powershell-coverage.xml` of the remediation gate.
- The probes of the table `Form of F13` return the exact target or an unresolvable record, the three unchanged results stay as they are, and every other probe row of Appendix B keeps its present result.
- The parser file stays below the 500-line bound that `ux-write-boundary.Parity.Tests.ps1` asserts (479 logical lines now). Shorten the notes or move a rule into a helper function of the same file before the bound is reached (F15 of the code review); do not add a file outside the write set unless the plan adds it with its mirrors and manifest entries.
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` has 492 logical lines. Keep it at or below 500 by placing new rows in the two target suites, or plan a part file with the spec inventory updated by the planner.

## Do Not Do

- Do not close the finding by narrowing AC-35, DD-8, or the covered-tools text, or by adding the form to the uncovered list in place of a correction; that changes an acceptance criterion and needs a spec decision.
- Do not change `hook-command-scanner.ps1`; it is shared by other hooks and is outside the write set of this feature.
- Do not change the reason codes, the deny prefix, an exported name, or the policy file.
- Do not weaken or remove an existing test row, including the rows of cycles 1 and 2.
- Do not edit a generated file by hand; if the skill text changes, edit its source and run the generator.
- Do not include the observations F3 to F8 and F15 in this cycle, except the helper split that F15 names when the line bound requires it.

## Orchestrator Addendum (coordinator instruction, not an owner approval)

The mode line was changed from proportionate to design by the orchestrator, because the coordinator requires the split that F15 recommends, which adds a file with its mirrors and manifest entries to the inventory. The coordinator also requires:

- F13 closed as a class: a substitution body in every position (quoted and unquoted `$( )`, backticks, `<( )` and `>( )`, nested, as an argument, an assignment value, a redirection operand, and in a heredoc body that the shell expands). Where the body cannot be read reliably, return the existing unresolvable record. No new entry in the uncovered list in place of a correction.
- F14 and F12 corrected in this cycle. F3, F4, and F11 stay observations.
- A generated probe table before the review: each modelled write command crossed with each wrapper (reserved word, prefix word, leading redirection, pipeline, subshell, group, each substitution form, quoted and unquoted), with a governed and an ungoverned path; misses are fixed inside the cycle; a representative set is kept as tests and the full table as evidence; ordinary read-only commands give no record.
- Probes run with at most 2 processes at nice 15.
- AC-35 is not narrowed.
