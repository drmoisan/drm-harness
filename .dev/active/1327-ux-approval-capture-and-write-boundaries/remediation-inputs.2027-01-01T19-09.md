# Remediation Inputs - Issue #1327 (review after remediation cycle 1)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `7a58c709d14858ceedfae24dfad1ea4f89e6ab50`
- Base: `epic/ux-gated-workflow-integration`, merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`
- Source audits, in `.dev/active/1327-ux-approval-capture-and-write-boundaries/`: `policy-audit.2027-01-01T19-09.md`, `code-review.2027-01-01T19-09.md`, `feature-audit.2027-01-01T19-09.md`
- Remediation plan target: `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T19-09.md` (copied from `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`; the planner authors its content)
- Path reason: both corrections change what the write-boundary hook denies, which is a hook decision, and the prior cycle also changed this function, so the light path is not available. No spec criterion, exported name, or file inventory changes, so the mode is proportionate.
- Prior findings: F1 and F2 of `remediation-inputs.2027-01-01T18-12.md` are closed. Every probe of those two findings now returns a target or an unresolvable record, and the cycle's suites pass. The two findings below are other inputs of the same function that neither the first review nor the cycle probed. They are present at the first-review head as well.

## Finding F9: a modelled write command after a shell reserved word or a leading redirection is not seen

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the reading of the command word in one parser file, its three byte copies, and existing test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Read-UxWriteBoundaryCommandPrefix` (lines 236 to 265) and `Get-UxWriteBoundaryCommandTarget` (lines 327 to 330 and the loop at lines 347 to 358). Byte copies: `.codex/hooks/ux-write-boundary-command.ps1` and the two bundle copies under `extensions/drm-harness/resources/`.
- Observed (parser probes of this review, Appendix B of `policy-audit.2027-01-01T19-09.md`): each of these commands returns no target, no unresolvable record, and no uncovered form, so the boundary hook gives no output and the write proceeds before G3 and G4:
  - `if [ -f x ]; then rm src/main/a.ts; fi`
  - `for f in a; do rm src/main/a.ts; done`
  - `while true; do touch src/main/a.ts; done`
  - `if rm src/main/a.ts; then echo; fi`
  - `! rm src/main/a.ts`
  - segments that start with `else`, `elif`, or `until` before `rm`, `touch`, `mkdir`, `cp`, or `tee`
  - `>/dev/null rm -rf src/main` and `2>/dev/null rm -rf src/main` (only the redirection target is returned; the `rm` operand is not)
- Cause: the scanner ends a segment at `;`, so a segment begins with the reserved word, and the token at the start index is read as the command word. A redirection operator at the start index is read as the command word in the same way. A redirection inside such a segment is still returned (`if true; then echo x>src/main/a.ts; fi` gives the target), so only the modelled commands are affected.
- Expected: AC-35 of `spec.md` for every modelled write command with a literal operand. Conditionals and loops are ordinary shell forms, and neither DD-8, `## Enforcement Limits`, the skill, nor the hook help excludes them.
- Correction: before the command word is read, consume the reserved words that can precede a command in a segment (`if`, `then`, `else`, `elif`, `while`, `until`, `do`, `!`, and the others the planner lists from the shell grammar, for example `{` and `time` where not already handled), and consume leading redirection operators with their operands while keeping those operands as redirection targets. Keep the prefix-word and option handling of cycle 1 after that step, so that `then env -u NAME rm ...` and `do sudo rm ...` are read. Update the notes of the file. Copy the file byte for byte to its three copies.
- Tests: add rows to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (both twins) for each reserved word before a modelled command with a governed and an ungoverned operand, for a reserved word before a prefix word with an option, for a leading redirection before `rm`, and for a reserved word before a read-only command (no record). Add AC-35 rows for `then rm` and `do touch` to `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`.

## Finding F10: the operand of a redirection or of a modelled command keeps an attached input operator, and `>&` with a file name is skipped

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the operator scan and the duplication rule of the same parser function, its three byte copies, and existing test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, the scan at lines 301 to 318 (only `>` is set apart) and the duplication rule at line 353.
- Observed (same probes):
  - `cat > src/main/a.ts<<EOF` and `cat>src/main/a.ts<<EOF` (with a body) return the target `src/main/a.ts<<EOF`; `cat >src/main/a.ts<in` returns `src/main/a.ts<in`; `tee src/main/a.ts<<<x` returns `src/main/a.ts<<<x`; `tee src/main/a.ts <<<x` returns a second target `<<<x`.
  - `Test-UxWriteBoundaryPathMatch` matches `src/main/a.ts<<EOF` against `src/main/**` and does not match it against `src/main/*.ts`, `src/main/a.ts`, or `**/*.ts`. A profile whose pattern ends in a file name or an extension therefore does not deny these writes, and the deny text of a profile with a `**` pattern names a path that does not exist.
  - `echo x >&src/main/a.ts` and `echo x>&src/main/a.ts` return no target. In Bash, `>&word` writes standard output and standard error to the file `word` when `word` is not a descriptor number or `-`. The rule at line 353 skips every operand that starts with `&`.
- Expected: AC-35 of `spec.md`: a literal operand of a `>` or `>>` redirection, or of `tee`, on a governed path is denied. The notes of the file state that an operator written with no space around it is read as the spaced form is.
- Correction: in the scan, set the input operators (`<`, `<<`, `<<<`, with an optional descriptor number) apart as the output operators are, and remove an input operator and its operand from the argument list so that it is neither a target nor part of one. Treat `>&word` as a duplication only when `word` is a descriptor number or `-`; otherwise read `word` as the operand. Keep the existing handling of quoted spans, backslash pairs, heredoc bodies, and the fail-closed fallback.
- Tests: add rows to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (both twins) for an attached heredoc operator after a redirection operand, an attached input redirection, a here-string beside `tee` in the attached and the spaced form, `>&` with a file name, and `>&2` and `>&-` (no target). Add one AC-35 row for `cat >src/main/fixture.ts<<EOF` against a profile pattern that ends in an extension, or a parser-level assertion of the exact operand, so that the test fails on the present code.

## After Both Findings

- Check `AC-35` in `spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` again, with no text change, after the verification commands pass. This review reverted both check-offs.
- Add inventory rows for the new cases to `## Requirement Test Inventory` of the remediation plan.
- Optional in the same cycle, not required for closure: observation F11 of `code-review.2027-01-01T19-09.md` (the runner words `timeout`, `nice`, `exec`, `eval`, and `builtin` are neither read through nor reported). If the planner includes it, it needs its own inventory rows; if not, it stays an observation.

## Verification

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- Formatter and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` on each changed PowerShell file, named by path, because the files lie below dot folders.
- Per-file line coverage of `ux-write-boundary-command.ps1` in both twins stays at or above 85%, read from `artifacts/pester/powershell-coverage.xml` of the remediation gate.
- The probes of Appendix B of `policy-audit.2027-01-01T19-09.md` for the forms of F9 and F10 return the exact target or an unresolvable record, and the probes listed there as correct keep their present result.
- The parser file stays below the 500-line guidance tier that `ux-write-boundary.Parity.Tests.ps1` asserts (415 logical lines now); split a helper into the function set of the file or shorten before the limit is reached, without a new file outside the write set unless the plan adds one with its mirrors and manifest entries.

## Do Not Do

- Do not close either finding by narrowing AC-35, DD-8, or the covered-tools text, or by adding the form to the uncovered list in place of a correction; that changes an acceptance criterion and needs a spec decision.
- Do not change the reason codes, the deny prefix, an exported name, or the policy file.
- Do not weaken or remove an existing test row, including the rows of cycle 1.
- Do not edit a generated file by hand; if the skill text changes, edit its source and run the generator.
- Do not include the observations F3 to F8 and F12 in this cycle.
