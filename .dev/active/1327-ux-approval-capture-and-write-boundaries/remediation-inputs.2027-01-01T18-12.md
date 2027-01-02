# Remediation Inputs - Issue #1327

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

- Reviewed head: `81b658230ae228e873775acba156303636e1dd5c`
- Base: `origin/epic/ux-gated-workflow-integration`, merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`
- Source audits, in `.dev/active/1327-ux-approval-capture-and-write-boundaries/`: `policy-audit.2027-01-01T18-12.md`, `code-review.2027-01-01T18-12.md`, `feature-audit.2027-01-01T18-12.md`
- Remediation plan target: `.dev/active/1327-ux-approval-capture-and-write-boundaries/remediation-plan.2027-01-01T18-12.md` (copied from `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`; the planner authors its content)
- Path reason: both corrections change what the write-boundary hook denies, which is a hook decision, so the light path is not available. No spec criterion, exported name, or file inventory changes, so the mode is proportionate.

## Finding F1: an attached redirection operator is not seen by the Bash write-target parser

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to one function of the parser file, its three byte copies, and existing test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: design

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, the redirection loop at lines 244 to 255, and the notes at lines 39 to 41. Byte copies: `.codex/hooks/ux-write-boundary-command.ps1` and the two bundle copies under `extensions/drm-harness/resources/`.
- Observed: for `echo x>src/main/a.ts` and `echo fixture>>src/main/a.ts` the function returns no target, no unresolvable record, and no uncovered form, so the boundary hook produces no output and the write proceeds before G3 and G4. The scanner returns `x>src/main/a.ts` as one token, and the operator pattern `^(?:[0-9]*|&)>{1,2}(?<rest>\S*)$` matches only at the start of a token.
- Expected: AC-35 of `spec.md`: a literal operand of a `>` or `>>` redirection on a governed path is denied on the rules of AC-25 and AC-26, and the same command on an ungoverned path is not denied. DD-8 and `## Enforcement Limits` do not exclude the attached form.
- Design point for the planner: tokens arrive with quotes removed, so `echo "a>b"` and `echo a>b` give the same token. The segment record also carries `RawText`. Choose one rule and state it in the plan: read the quote state from `RawText`, or record an operand that cannot be told apart as unresolvable, which denies with `UX_BOUNDARY_TARGET_NOT_DERIVABLE` while a run is active. The second rule denies a quoted argument that holds `>` on a modelled or unmodelled command during a run; weigh that effect.
- Correction: recognize the operator inside a token under the chosen rule and treat the text after it as the operand; keep the existing handling of `>&` duplication and of the spaced forms. Update the notes of the file to the new behavior. Copy the file byte for byte to its three copies.
- Tests: add rows to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (both twins) for `>` and `>>` in the attached form with a governed operand, an ungoverned operand, a file-descriptor prefix, and a quoted argument that holds `>`; add one AC-35 row per form to `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`.

## Finding F2: a modelled write command after a prefix word with an option is not seen

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The correction is confined to the prefix-word handling of the same parser function, its three byte copies, and existing test files of the branch; it needs no external dependency and no owner decision.
Finding-Scope: contained

- Location: `.claude/hooks/ux-write-boundary-command.ps1`, `Get-UxWriteBoundaryCommandTarget`, lines 232 to 236, and `$script:UxWriteBoundaryCommandPrefixWord` at line 44. Byte copies as for F1.
- Observed: `env -u FOO rm -rf src/main`, `env -u FOO touch src/main/a.ts`, `sudo -u bob rm -rf src/main`, and `time -p rm src/main/a.ts` return no target, no unresolvable record, and no uncovered form. The token after the prefix word is read as the command word, so `-u` or `-p` is looked up in the modelled set. `env FOO=1 touch src/main/a.ts` and `sudo rm src/main/a.ts` are handled.
- Expected: AC-35 of `spec.md` for every modelled write command with a literal operand. `env -u NAME <command>` is a standard command form of this repository (`.claude/rules/bash-command-shape.md`).
- Correction: after a prefix word, skip its option tokens before the command word is read, with the value of each option that takes one (`env -u NAME`, `env -C DIR`, `env --unset NAME`, `env --chdir DIR`, `sudo -u NAME`, `sudo -g NAME`, and the others the planner lists from the manual pages). When a prefix word is followed by an option that the table does not hold, and a modelled command word occurs later in the segment, add an unresolvable record so that the call is denied while a run is active. `env -C DIR` and `env --chdir DIR` change the base of a relative operand; treat a relative operand after them as unresolvable, as after `cd`.
- Tests: add rows to `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (both twins) for each prefix word with and without options, governed and ungoverned operands, and an unknown option.

## After Both Findings

- Check `AC-35` in `spec.md` and the criterion that begins "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`" in `user-story.md` again, with no text change, after the verification commands pass. This review reverted both check-offs.
- Add inventory rows for the new cases to `## Requirement Test Inventory` of the remediation plan.

## Verification

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`
- `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- Formatter and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` on each changed PowerShell file, named by path, because the files lie below dot folders.
- Per-file line coverage of `ux-write-boundary-command.ps1` in both twins stays at or above 85%, read from `artifacts/pester/powershell-coverage.xml` of the remediation gate.
- The probes of Appendix B of `policy-audit.2027-01-01T18-12.md` for the forms of F1 and F2 return a target or an unresolvable record.

## Do Not Do

- Do not close either finding by narrowing AC-35, DD-8, or the covered-tools text, or by adding the form to the uncovered list in place of a correction; that changes an acceptance criterion and needs a spec decision.
- Do not change the reason codes, the deny prefix, an exported name, or the policy file.
- Do not weaken or remove an existing test row.
- Do not edit a generated file by hand; if the skill text changes, edit its source and run the generator.
- Do not include the other observations F3 to F8 in this cycle.
