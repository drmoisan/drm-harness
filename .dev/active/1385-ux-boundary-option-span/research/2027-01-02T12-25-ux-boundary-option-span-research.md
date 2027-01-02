# Research: span in an option name of the UX write boundary (#1385)

- Requirements: AC-1 to AC-9 of `issue.md` in this folder. Work mode: minor-audit.
- Method: files were read and searched. No test and no command was run. Results stated for the reader are derived from its text, not from a run.
- The file stamp is the write time of the file, read from the file system by the orchestrator.
- SPAN(x) is `"$(cat <<'WORD' ... WORD )"` with body x. STORE is a path under the approval receipt store. PATH is a governed path. SIBLING is another worktree.

Short names used below:

| Name | File |
| --- | --- |
| COMMAND | `ux-write-boundary-command.ps1` (499 lines) |
| STRUCTURE | `ux-write-boundary-command-structure.ps1` (432 lines) |
| SCAN | `ux-write-boundary-command-scan.ps1` (369 lines) |
| WORDS | `ux-write-boundary-command-words.ps1` (new; proposed name) |
| ENTRY | `enforce-ux-write-boundary.ps1`, one Claude text and one Codex text |

The four hook folders are `.claude/hooks`, `.codex/hooks`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks`. COMMAND, STRUCTURE, SCAN, and WORDS are byte-identical in all four. ENTRY has one text per runtime and one bundle copy of each.

## 1. Split (AC-1)

| File | Content after the split |
| --- | --- |
| WORDS | All `$script:UxWriteBoundaryCommand*` tables; `Get-UxWriteBoundaryCommandLeaf`, `Resolve-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandUncoveredForm`, `Read-UxWriteBoundaryCommandPrefix` |
| COMMAND | `Get-UxWriteBoundaryCommandBlindTarget`, `Get-UxWriteBoundaryCommandTarget` |

- The moved code is about 210 lines. COMMAND falls to about 300 lines. WORDS is about 260 to 300 lines with its help block. These are estimates.
- STRUCTURE and SCAN need no split. Section 3 adds about 15 to 25 lines to STRUCTURE, which stays below 500.
- Load order in ENTRY: WORDS directly before COMMAND, in the same guarded form as its siblings (`try { . ... } catch { Add-HookDependencyFailure ... }`). Functions resolve at call time; the tables must exist before the first call.
- `Resolve-UxWriteBoundaryCommandOperand` is also called by `Resolve-UxWriteBoundaryEntryStoreOperand` in ENTRY. No call changes.
- In the split step, move text only. The statement in `Get-UxWriteBoundaryCommandTarget` that calls `Test-UxWriteBoundaryCommandSpanOperand` and returns `$hidden` is hard to read. It can become a named function (for example `Get-UxWriteBoundaryCommandHiddenResult`) in a later step.
- Proof that the split changes no result: the existing boundary tests pass with edits to dot-source lines and file lists only.

## 2. Lists That Name the Sibling Files

### Edit

| File | Symbol to change |
| --- | --- |
| Both `pack-manifests/core.json` (Claude bundle, Codex bundle) | add the WORDS path to `paths` |
| ENTRY, two texts and two bundle copies | dot-source line |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | `$script:Twin`, both lists of `ManifestRow`, the brief tokens |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | `$script:IdenticalHelpers` |
| `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` | `$boundaryHelp` |
| `tests/scripts/dev_tools/test_ux_epic_pack_manifest_placement.py` | `EXPECTED_PATHS`, one Claude and one Codex entry |
| `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` | `EXPECTED_PATHS`, and the literal 65 in `publishes every path of the Codex-only expected list` becomes 66 |
| `.agents/skills/execution-environment/SKILL.md` and its copies | the sentence that names the pure twins |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, `...-command-scan.Tests.ps1`, `...-command-structure.Tests.ps1` (two places), `...-command.PlainForms.Tests.ps1`, `...-command.ProbeTable.Tests.ps1` | dot-source WORDS where COMMAND is loaded |

Consequences:

- A file in `$boundaryHelp` must hold the DD-12 limit statements, the DD-9 statements, and a section `Uncovered classes` that lists each class and names no covered tool. The help block of WORDS must carry them, as its siblings do.
- The Context `purity` of `ux-write-boundary-command.Tests.ps1` reads COMMAND only. Extend it to WORDS; otherwise the moved code loses that check.
- `holds the reserved words and the prefix words of the command file` (structure tests) reads two moved tables, so it fails until WORDS is loaded.

Execution-environment copies: the source is `.agents/skills/execution-environment/SKILL.md`. `config/harness-parity-matrix.json` marks `.claude/skills/execution-environment/SKILL.md` as generated from it. Run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, then `-Check`. Unconfirmed: whether the generator also writes the two bundle copies. All four must match after the step; copy a bundle file by hand only if the generator does not write it.

### Run only

- `config/harness-parity-matrix.json` names the registered entry hook and no sibling. `config/poshqc-coverage.json` lists the hook folders, so WORDS is measured without an edit.
- Suites: `ux-hooks.Registration`, `hook-dependency-failure.Claude` and `.Codex`, `hook-dependency-guard-completeness`, the PreToolUse dispatch parity suites, `UxAcceptance.*`, the `test_push_down_*` contracts (including `test_push_down_pack_manifest_dependency_closure.py`), and the harness-generation repository gate.

## 3. F7 and F8 (AC-2, AC-4, AC-7)

### Cause of F7

STRUCTURE writes a span as 15 or more `$` characters. The option patterns of `cp`, `mv`, and `sed` accept letters, so the token is not seen as a target-directory, in-place, or script option. `Test-UxWriteBoundaryCommandSpanOperand` skips option tokens and returns false.

### Rule to add, inside `Test-UxWriteBoundaryCommandSpanOperand`

1. **Name rule, `cp`, `mv`, and `sed`.** Read each token before `--` that starts with `-`. It counts when a span stands in the name part.
   - Long option: the name part is the text before `=`.
   - Short cluster: the name part ends at the first letter that takes a value: `S` or `t` for `cp` and `mv`; `e`, `f`, `l`, or `i` for `sed`.
   - Read every such token. Do not skip the value of a value option: the target-directory loop does not skip it either, so the old reader refused `cp -S -SPANtSTORE a b`.
2. **Old-form rule, `sed` only.** Replace each span in all tokens, also those after `--`, by 15 letters `x`. The command counts when more tokens then match the in-place patterns, or the script-option patterns, than before.
3. For `sed`, rule 1 and the in-place part of rule 2 stand before the early return for a command without an in-place option. The script-option part stands after it.

Why rule 2 is needed: the old reader matched `-eSPANi`, `-fSPANi`, and `-lSPANi` as in-place options, because the in-place patterns permit any letters around `i`. By the name rule the span is a value there, and the refusal would be lost. The same holds for `sed -- s/a/b/ -SPANi PATH` and for a script option after `--`. These refusals were not correct readings of `sed`, but AC-3 permits no excepted class.

Keep the code inline. The structure test `imports nothing and performs no I/O` permits one called function only. Change the help bullet `Limit: an option name of a modelled command that is hidden in a span` in STRUCTURE, which is no longer true.

Stay admitted: `sed -n SPAN FILE`, `sed -e SPAN FILE`, `sed -eSPAN FILE`, `grep SPAN FILE`, a commit, and a pull-request body.

### Classes checked for other losses

| Class | Result of the reading |
| --- | --- |
| Options of `rm`, `tee`, `touch`, `mkdir`; options of prefix words; `cd SPAN`; input redirection; flags of uncovered forms | same classification in both readers |
| Output redirection operand | counted now |
| `sed SPAN PATH` without in-place | no record in either reader |
| `NAMESPAN=1 rm X`, `SPAN/rm X` | record now, exact target lost: F8 |

### F8: recommendation is to correct it here

- Cause: `Get-UxWriteBoundaryCommandBlindTarget` returns `Target = @()`. With `-ExactText` it already makes the exact read, but keeps only the operands as words. An unresolvable record is decided against the session root, so a literal operand in SIBLING with its own run is not refused.
- Change: keep the `Target` list of that exact read and return it. This is one or two statements in the same function, which meets the condition of AC-7.
- Return all exact targets, also those that hold the placeholder. `rm SIBLING/src/main/SPAN(a.ts)` was refused by the old reader.
- Effect: a target is added only to a text that is already unresolvable. An ordinary commit has no modelled command and takes no such path.
- Without it AC-3 would need a named exception.
- Order: ENTRY puts exact targets first, and `Join-UxWriteBoundaryDecision` takes the leading code from the first denied target. A command with a span and a literal governed path can now lead with `UX_BOUNDARY_PRODUCTION_BEFORE_G4` in place of `UX_BOUNDARY_TARGET_NOT_DERIVABLE`. By reading, no present row of `hidden write operands` changes: the run rows use scope `production`, and the store targets give the store code.

### Alternatives for F7

- **A. Name rule with old-form rule in `Test-UxWriteBoundaryCommandSpanOperand` (recommended).** One place holds all counted positions, it fits the bound, and it meets AC-3.
- **B. Any span in an option token counts.** Shorter, but it refuses `sed -n -eSPAN FILE`, which AC-4 protects. Rejected.
- **C. Write spans as letters again.** It reopens the #1381 defect. Rejected.
- **D. Add `$` to the option patterns in COMMAND and STRUCTURE.** It changes patterns in two files and also affects variables such as `-$FLAG`. Rejected.

### Tests

Write these first; each must fail before the change.

| File | Test |
| --- | --- |
| `ux-write-boundary-command-structure.Tests.ps1` | rows of the position table: span before `t` (`cp`, `mv`), in a long name, before `i`, `-eSPANi`, after `--`, after `-S`; rows with Expected false for `-S` and `-e` with an attached span and for `sed -n SPAN` |
| `enforce-ux-write-boundary.Tests.ps1`, Claude and Codex, Describe `hidden write operands` | `$notDerivable`: `cp` and `mv` with `-SPANtPATH`, `sed -SPANi s/a/b/ PATH`; `$storeWrite`: the same with STORE, which gives rows with and without a run |
| same Describe | new `It`: `denies a literal operand in a sibling worktree beside a span` with `Get-FixtureHarness -NoRun -SiblingScope 'none'` (F8) |
| same Describe, `$script:AdmittedRow` | `sed -n SPAN FILE`, `sed -eSPAN FILE`; these pass before and after |

The Expected-false rows also pass before the change. Codex tests assert exit code 2; Claude tests assert the reason text.

Changed tests: `gives a record and no target for <Form>` in `ux-write-boundary-command.PlainForms.Tests.ps1` asserts a target count of 0. Rows with literal operands beside a counted span get their exact targets, with F8 as the reason. Rows outside the plain forms use no exact read and keep count 0. No assertion is removed.

## 4. Comparison With the Old Reader (AC-3)

- Old set: COMMAND and STRUCTURE from `SCRATCH/old-reader`. ENTRY, SCAN, the shared scanner, the policy, and the libraries come from the worktree. The last #1381 review states that #1381 did not change ENTRY, SCAN, the policy, or the scanner. Confirm this by hash before the run.
- The worktree ENTRY loads WORDS. For the old set, use ENTRY as it stood before the split, or the comparison mixes both readers.
- Compare the hook decision, not parser records. Load each reader in its own process, with in-memory seams (`StateExists`, `ByteReader`, `WorktreeListInvoker`, `ProfileResolver`, `ProfileRoot`). No generated command is executed.
- States: no run; a run in the session root; a run only in SIBLING. Envelope directory: session root and SIBLING. Production patterns: `src/main/**` and `src/**`.
- Text dimensions: every modelled command; span as operand, in the option name, in an attached value, in a separate value, after `--`, and in an assignment, prefix option, command path, `cd` operand, and redirection; option-like values of `-S`, `-e`, `-f`, and `-l`; literal paths in the session root, SIBLING, and STORE; ordinary texts of AC-4; texts without a span.
- Controls: the reader before the F7 and F8 change must lose refusals in both classes. If it loses none, the generator does not cover the defect and the result is not valid.
- Pass: no lost refusal and no lost store path in any state, and no ordinary text newly refused. List other newly refused texts by class, each with a reason.
- Record in `evidence/regression-testing/`: Timestamp, Command, EXIT_CODE, Output Summary, generator, seed, number of texts, counts per state, lost refusals, lost store paths, newly refused texts. The #1381 record used seed 1381 and 15000 texts; the same size with the added dimensions is suitable.

## 5. Agent Write-Scope Rule U3 (AC-5)

`enforce-ux-agent-write-scope.ps1` exists in `.claude/hooks` and its bundle copy only. Rule U3 compares with `-cmatch`; rule U4 ignores case and trailing dots.

- New patterns, with IgnoreCase and CultureInvariant as in `UxAgentWriteScopeProtectedName`:
  - `/\.dev\.*/ux\.*/[^/]+/approvals\.*/`
  - `/artifacts\.*/orchestration\.*/ux-state\.json\.*$`
- `Resolve-UxAgentWriteScopeTarget` already converts backslashes, so the same patterns serve `C:\...` forms.
- Not matched: `approvals-notes.md`, `myapprovals/`, `ux-state.json.md`.
- U2 is an allow-list and already denies case variants. It does not change.
- The receipt-store comparison is case-sensitive in U3 and U4. AC-5 does not name it; it stays.
- Change the help sentence which states that U2 and U3 compare case-sensitively.
- Tests in `enforce-ux-agent-write-scope.Tests.ps1`: rows for changed case, trailing dots, and both, in POSIX and Windows forms, for an approval path and the run-state file; negative rows for the three names above. Existing tests stay.

## 6. Implementation Handoff (AC-6)

- Cause: `ConvertTo-UxHandoffBlock` reads `$line[0]` for a list item. An empty list or empty object as an item renders no line, so the read fails under strict mode.
- `Test-UxHandoffContent` already refuses a required member that is itself a list with such an item. The gap is one level lower: an object passes when one member is filled, for example `@{ screen = 'Editor'; transitions = @(, @()) }`.
- Change, in `UxHandoffDocument.psm1` only: a private recursive predicate that finds an empty list or empty object as a list item at any depth, called from `Get-UxHandoffInputDefect` for each required member. It returns a text that names the member.
- The caller then gives `HANDOFF_INPUT_INCOMPLETE`, the command prints `UX_HANDOFF_REFUSED: HANDOFF_INPUT_INCOMPLETE: <detail>` with exit code 1, and nothing is written. `UxImplementationHandoff.psm1` (499 lines) does not change.
- `@{ screen = 'Editor'; transitions = @() }` stays valid: `accepts a mapping object with one filled member and an empty list (fixture)` pins it.
- Copies: `.claude/lib/ux-workflow/`, its Claude bundle copy, and `extensions/drm-harness/resources/lib/ux-workflow/`.
- Tests: `UxHandoffDocument.Tests.ps1` (defect text for an empty list and an empty object, one and two levels deep) and `UxImplementationHandoff.Refusal.Tests.ps1`, Context `HANDOFF_INPUT_INCOMPLETE`. Assert that `WriteText` is not called. The skill table already tells the reader to complete the named member, so the skill does not change.

## 7. Documents (AC-8) and CI (AC-9)

- `docs/ux-gated-workflow.md`, `## Limits`, Penpot item: the facts are present, but the first words call the whole live check unverified. State the verified steps first, then that the interrupted write is `unverified pending owner sign-in`. Keep both pinned texts: `unverified pending owner sign-in` and `interrupted write was not exercised live`. An acceptance criterion of #1330 requires the first one. No other copy of this document was found.
- `.dev/active/1330-ux-engineering-handoff-and-distribution/spec.md`: change status sentences only.
  - `## API / CLI Surface`: "(#1327, to be confirmed after its merge)".
  - `## Upstream Contract Dependencies`: the sentence "#1327 is not merged and #1328 is not started", and rows V-3 and V-9. Row V-7 (#1328) has the same state; the git log records all children as merged.
  - `## Constraints & Risks`: "The contracts of #1327 and #1328 are not yet merged".
  - The functions named in V-3 and V-9 exist under the same names (found by search), so both rows can say "Delivered".
- AC-9: the CI result of #1384 was not available. The executor reads it and records each failure as corrected or as caused outside this change.

## 8. Languages and Test Selection

Changed languages: PowerShell; Python and TypeScript in one test list each; Markdown and JSON. All three toolchains are in scope. The cadence record gives `CURRENT` for `pester`, `pytest`, and `jest-extension`: selections at phase gates, full local runs in the final QA loop.

| Step | Selection |
| --- | --- |
| Split | the five `ux-write-boundary-command*` test files, `ux-write-boundary.Parity`, `enforce-ux-write-boundary*` (both runtimes), `cross-tree-helper-identity`, `ux-approve-skill-contract`, the run-only suites of section 2, the placement and push-down Python tests, the Codex-only Jest test |
| F7, F8 | command, structure, PlainForms, ProbeTable, parity, and decision tests of both runtimes, then the comparison |
| AC-5 | `enforce-ux-agent-write-scope.Tests.ps1` and its parity tests |
| AC-6 | `tests/scripts/claude-lib/ux-workflow/*Handoff*` and `UxAcceptance.*` |
| AC-8 | `UxAcceptance.Traceability.Tests.ps1` and document contract tests |

## 9. Write Set

| Action | Files |
| --- | --- |
| Create | WORDS (4 copies); evidence files of this feature |
| Modify, hooks | COMMAND (4), STRUCTURE (4), ENTRY (4), `enforce-ux-agent-write-scope.ps1` (2) |
| Modify, library | `UxHandoffDocument.psm1` (3) |
| Modify, lists and skill | both `core.json`; execution-environment `SKILL.md` (4, by generation where it applies) |
| Modify, documents | `docs/ux-gated-workflow.md`; the #1330 `spec.md` |
| Modify, tests | the test files named in sections 2, 3, 5, and 6 |

Order: split; failing tests; F7 and F8; comparison; AC-5; AC-6; AC-8; final QA. More than three production PowerShell files change, so the PowerShell batch-budget hook applies outside the large path. Unconfirmed: how that hook counts bundle copies. Settle the route before the first edit.

No numeric acceptance criterion is proposed. Numbers in this file describe present files or are marked as estimates.

## Pre-Mortem

- Review checklists: a reviewer can find that the split and the behavior change are mixed. Mitigation: a separate commit for the split, with a passing test record before logic is added.
- Coverage: the new branches in STRUCTURE and the handoff predicate can lack a case. Mitigation: a positive and a negative row for each branch, and a check of changed-line coverage against the baseline.
- Mirror parity: one of four hook copies, three library copies, or four skill copies can be stale. Mitigation: copy after the last edit of each step, run the parity tests and the generator with `-Check`, and compare hashes.
- File size: STRUCTURE or a test file can pass the 500-line parity bound or the repository tiers. Mitigation: no bound is raised; measure after formatting, and put excess test rows in a new test file.
- Test isolation: two readers loaded in one process replace each other's functions and can give a false pass. Mitigation: one process per reader, in-memory seams, no temporary files in tests, and the control run of section 4.
- CI-only behavior: Windows jobs can differ in path form, line ends, and case. Mitigation: synthetic `C:\` rows in Pester, LF in all copies, no dependence on the host file system, and AC-9 handling of the #1384 run.
- Evidence: the comparison can omit the seed, a state, or the control and be rejected. Mitigation: use the field list of section 4 and write only under `evidence/` of this feature.

## Facts Not Confirmed

- All reader results above, including the lost refusals, until tests and the comparison run.
- That the files in `SCRATCH/old-reader` equal the commit that AC-3 names; compare them by hash.
- The #1330 full-suite records named `final-qc-*` and `coverage-comparison.*` were not read, as instructed.
