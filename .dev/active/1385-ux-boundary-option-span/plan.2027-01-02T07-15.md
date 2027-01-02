# ux-boundary-option-span - Plan

- **Issue:** #1385
- **Parent epic:** #1325 (fast-mode child; integration branch `epic/ux-gated-workflow-integration`; `child_ci: integration_only`)
- **Owner:** drmoisan
- **Work Mode:** minor-audit
- **Requirements source:** `## Acceptance Criteria` (AC-1 to AC-9) of `issue.md`. There is no spec.md and no user-story.md.
- **Design source:** `research/2027-01-02T12-25-ux-boundary-option-span-research.md`, with the corrections stated below.
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT

## Scope and Design

Terms: `<FEATURE>` is `.dev/active/1385-ux-boundary-option-span`. SCRATCH is the directory `<session scratchpad>/issue-1385/`; evidence records the literal token `SCRATCH`.
The **four hook folders** are `.claude/hooks`, `.codex/hooks`, and their bundle copies under `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`.
WORDS, COMMAND, STRUCTURE, and ENTRY are `ux-write-boundary-command-words.ps1` (new), `ux-write-boundary-command.ps1`, `ux-write-boundary-command-structure.ps1`, and `enforce-ux-write-boundary.ps1` in each of the four hook folders. ENTRY has one Claude text and one Codex text, each with a bundle copy; the other three have four byte-identical copies.

1. **Split first (AC-1).** WORDS takes the `$script:UxWriteBoundaryCommand*` tables and the functions `Get-UxWriteBoundaryCommandLeaf`, `Resolve-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandUncoveredForm`, and `Read-UxWriteBoundaryCommandPrefix`. COMMAND keeps `Get-UxWriteBoundaryCommandBlindTarget` and `Get-UxWriteBoundaryCommandTarget`. Text is moved, not changed. The parity bound (below 500 lines) applies to WORDS as well and no bound is raised.
2. **F7 (AC-2).** `Test-UxWriteBoundaryCommandSpanOperand` gets two rules, written inline because the purity test of STRUCTURE permits one called command only. The command model does not grow.
   - Name rule: for `cp`, `mv`, and `sed`, each token before `--` that starts with `-` counts when a span stands in its name part. The name part of a long option ends at `=`. The name part of a short cluster ends at its first value letter (`S`, `t` for cp and mv; `e`, `f`, `l`, `i` for sed). Values of value options are not skipped.
   - Old-form rule for `sed`: each span is read as fifteen letters `x`, also after `--`. The command counts when more tokens then match the in-place patterns or the script-option patterns than before.
   - Order for `sed`: the name rule and the in-place part stand before the early return for a command without an in-place option; the script-option part stands after it.
3. **F8 (AC-7) is corrected in this change,** because it needs one or two statements in the same function and AC-3 would otherwise need an exception. When `Get-UxWriteBoundaryCommandBlindTarget` receives `-ExactText`, it returns every target of the exact read it already makes, the placeholder ones included. The callers that pass no `-ExactText` or read only `.Word` do not change. The joined routing statement (F3) becomes the named function `Get-UxWriteBoundaryCommandHiddenResult` in the same task, not in the split.
4. **Comparison (AC-3)** is made at the level of hook decisions against the complete reader set of the commit that AC-3 names. No class is excepted.
5. **File-tool rule U3 (AC-5)** compares with `IgnoreCase` and `CultureInvariant` and permits trailing dots on each fixed segment: `/\.dev\.*/ux\.*/[^/]+/approvals\.*/` and `/artifacts\.*/orchestration\.*/ux-state\.json\.*$`. The receipt-store comparison of this hook is unchanged, and the help text states that.
6. **Handoff writer (AC-6).** An empty list or object that is an item of a list, at any depth of a required member, gives `HANDOFF_INPUT_INCOMPLETE` and exit code 1 before anything is written.
7. **Text (AC-8).** The document states first what was verified live on 2027-01-01 (scoped read, create, property change, SVG export) and then that the interrupted write is open. The tokens `unverified pending owner sign-in` and `interrupted write was not exercised live` stay, because tests and a criterion of #1330 need them.
8. **Corrections of the research.** The generator writes the Claude copy and the Claude bundle copy of the execution-environment brief; only the Codex bundle copy is a byte copy by hand. The exit code of the handoff refusal is proven in `Invoke-UxImplementationHandoff.Tests.ps1`, because the refusal suite tests the decision only. The comparison record goes to `evidence/other/`.

Out of scope: F2, F5, and every command that the model does not hold.

## Execution Rules

- **Stages.** Stage A is Phase 0 and Phase 1. Stage B is `[P2-T1]` and the final QC loop after it. Apart from the Phase 0 baseline, no full test suite runs before the stop point between Phase 1 and Phase 2.
- **Stop point.** After `[P1-T8]` the executor commits Stage A. It starts Phase 2 only when a file `<FEATURE>/evidence/other/stage-b-inputs.<timestamp>.md` exists. The orchestrator of the execution run writes that file; the executor never writes it.
  - When the file does not exist, the executor waits inside its run with a bounded foreground wait from a script file under SCRATCH, at most 9 minutes per call and at most 20 calls. It starts no suite during the wait.
  - When the wait ends without the file, the executor reports that state truthfully and leaves every Phase 2 task unchecked. When the stop hook refuses that report because of the unchecked tasks, the executor starts another wait with the same bounds and then reports again; it never checks a Phase 2 task for this reason.
- **Scope base.** The merge base of `origin/epic/ux-gated-workflow-integration` and `HEAD`. This child opens no pull request, starts no CI run, and pushes nothing to the integration branch.
- **Boundaries.** No edit of the integration worktree, the epic checkpoint, or another worktree. Hook copies are edited, and tools are started, as the `execution-environment` skill states; the batch budget follows the route of the run's own checkpoint.
- **Fixtures** are synthetic and labeled. No approval receipt is created or read. Probe and comparison files exist only under SCRATCH and are created with the Write tool; protected paths do not appear in shell text. A refused action is not performed another way.
- **Reports** name a file instead of quoting a deny prefix that holds the uppercase word for a blocked state.
- **Evidence** uses `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with timestamps from the clock and the fields `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. Suite records add `Duration seconds:`. Final-QC records add `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, and `Head:`. Fail-before records add `ExpectedExitCode:`.
- **Task checks.** Each Phase 1 task runs its named selection once before it is checked, and is committed alone or with its coherent group. The split is a separate commit.

## Implementation Plan

### Phase 0 — Baseline

- [ ] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`.
  - Scope: formatter and analyzer over the existing PowerShell files of the Write Set.
  - Acceptance: the record holds both exit codes, the diagnostic count, and equal tree-state readings (`git status --porcelain` and file hashes) before and after the formatter, or the list of files it would rewrite.
- [ ] [P0-T2] Record the Python and TypeScript static baselines in `<FEATURE>/evidence/baseline/static-python.<timestamp>.md` and `<FEATURE>/evidence/baseline/static-typescript.<timestamp>.md`.
  - Scope: format check, lint, and type check of each language.
  - Acceptance: each record holds three exit codes and the error counts.
- [ ] [P0-T3] Record the `Phase 0 baseline` of the three suites in `<FEATURE>/evidence/baseline/suite-pester.<timestamp>.md`, `suite-pytest.<timestamp>.md`, and `suite-jest-extension.<timestamp>.md` of the same folder.
  - Cited source per suite: `final-qc-pester`, `final-qc-pytest`, or `final-qc-jest-extension`, each with the stamp `2027-01-02T11-54`, in `.dev/active/1330-ux-engineering-handoff-and-distribution/evidence/qa-gates/`.
  - A record is cited only when all three conditions hold: (a) it states exit code 0, zero failures with counts, and repo-wide coverage; (b) the difference between the commit it names as its head and `HEAD` lists no path outside `.dev/`; (c) it, or the coverage-comparison record of the same stamp, states the line coverage of every existing in-scope production file of that suite.
  - Files for (c), pester: COMMAND, STRUCTURE, and ENTRY in `.claude/hooks` and `.codex/hooks`, `.claude/hooks/enforce-ux-agent-write-scope.ps1`, and `.claude/lib/ux-workflow/UxHandoffDocument.psm1`. For pytest and jest-extension: none, because only test lists change.
  - When a condition fails or the record cannot be read, that suite runs once in full, with coverage, as its `Phase 0 baseline`, before any Phase 1 edit.
  - Acceptance: each record states cited or run, the result of each condition, the cited path when one is used, the counts, and the coverage values.

### Phase 1 — Stage A: known work

- [ ] [P1-T1] Move the tables and pure helpers of COMMAND to the new file `.claude/hooks/ux-write-boundary-command-words.ps1` and its copies in the other three hook folders, with every list that names the reader files.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command-words.ps1` | `Resolve-UxWriteBoundaryCommandOperand`
    - Edit: `.claude/hooks/enforce-ux-write-boundary.ps1` | `Add-HookDependencyFailure`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | `$script:Twin`
    - Edit: `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | `$script:IdenticalHelpers`
    - Edit: `tests/scripts/dev_tools/test_ux_epic_pack_manifest_placement.py` | `EXPECTED_PATHS`
    - Test: `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` | `publishes every path of the Codex-only expected list`
  - Loading: ENTRY loads WORDS directly before COMMAND through the same dependency guard, on both runtimes.
  - Lists: both `pack-manifests/core.json` files; the parity suite (twin list, both manifest row lists, brief tokens, help); `EXPECTED_PATHS` and the path count (one more) of the Jest suite; `$boundaryHelp` of `ux-approve-skill-contract.Tests.ps1`; the two sentences of the execution-environment brief that name the reader files and that count the twin files of the parity suite (five after the split) (source, generator run, Codex bundle copy); the dot-source lines of the five reader suites, two places in the structure suite.
  - The purity context of `ux-write-boundary-command.Tests.ps1` also covers WORDS. The `.NOTES` text of STRUCTURE names WORDS as the owner of the word lists. The help block of WORDS carries every statement that its `$boundaryHelp` row requires, the section `Uncovered classes` and the limit statement included.
  - Task check: the five reader suites, the parity suite, both decision suites with their `Targets` files, `cross-tree-helper-identity`, `ux-approve-skill-contract`, `hook-dependency-guard-completeness`, the placement test, `test_execution_environment_brief_contracts.py`, the Codex manifest check, and the Jest suite.
  - Acceptance: all pass; the diff of existing tests holds only load lines, list entries, the count, help text of the parity suite, and the added purity subject; each function and table in WORDS is text-identical to the one removed from COMMAND; the change is one commit of its own. Record: `<FEATURE>/evidence/regression-testing/split-no-change.<timestamp>.md`.
- [ ] [P1-T2] [expect-fail] Add the failing rows for F7 and F8, and the admitted rows, to the reader suites and to the decision suites `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`.
  - Context:
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `decides <Position> as <Expected>`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `gives a record and no target for <Form>`
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `$script:AdmittedRow`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `$script:AdmittedRow`
    - Match: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
  - Structure rows, counted: a span before `t` in a cp and an mv cluster, in a long option name, before `i` of sed, in `-eSPANi`, in a sed option-like token after `--`, and in the option-like token after a separate `-S`. Not counted: a span attached to `-S` or `-e`, and a span as the script of `sed -n`.
  - Decision rows on both runtimes: cp, mv, and sed with a span in the option name are refused with the not-derivable code for a governed path during a run, and with the receipt-store code for a STORE path with and without a run.
  - New decision test on both runtimes: `denies a literal operand in a sibling worktree beside a span`, with a run only in the sibling worktree.
  - PlainForms: rows with a modelled command or redirection move to the new test `gives a record and the exact targets for <Form>` with their exact operands; rows for which the exact read gives no target stay (the command word is or holds a span, a prefix word with an unmodelled option stands before the span, or the redirection target is a live substitution). The reason (F8, AC-7) stands in the suite; no row is removed.
  - Admitted rows on both runtimes: `sed -n SPAN FILE` and `sed -eSPAN FILE`, beside the existing rows for a commit with heredoc message and `Co-Authored-By` trailer, a pull-request body, and grep.
  - Acceptance: the run fails for exactly the new F7 and F8 rows and the PlainForms rows moved for F8; every admitted row and every unchanged row passes. Record with the named expected failures: `<FEATURE>/evidence/regression-testing/fail-before-option-span.<timestamp>.md`.
- [ ] [P1-T3] Implement the F7 rules in `.claude/hooks/ux-write-boundary-command-structure.ps1` and the F8 return with the named routing function in `.claude/hooks/ux-write-boundary-command.ps1`, and in their copies in the other three hook folders.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Test-UxWriteBoundaryCommandSpanOperand`
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandBlindTarget`
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandHiddenResult`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` | `states <Item> in the help block`
  - Help texts: remove the limit that an option name hidden in a span is not read; state both rules; correct the sentences of COMMAND, STRUCTURE, and ENTRY that say a hidden text gives no target. The required help tokens of `ux-approve-skill-contract.Tests.ps1` stay.
  - Task check: the selection of `[P1-T2]`, the parity suite, both `Targets` suites, and `ux-approve-skill-contract`.
  - Acceptance: every row of `[P1-T2]` passes; the four copies of each file are byte-identical (ENTRY: each text with its bundle copy); COMMAND and STRUCTURE stay below 500 lines; no reader suite row outside the named PlainForms move changes.
- [ ] [P1-T4] Verify by a generated comparison that no refusal of the old reader is lost, and record it in `<FEATURE>/evidence/other/reader-comparison.<timestamp>.md`.
  - Old set: ENTRY and every reader file from the commit that AC-3 names, for both runtimes, checked by hash against that commit, with an old library only where it differs from the worktree and ENTRY loads it. Files and generator are under SCRATCH.
  - Input: seed 1385 and 15000 texts over cp, mv, sed, the other modelled commands, redirections, spans in every token position, option-like values, STORE and governed operands, sibling-worktree operands, and the ordinary texts of AC-4. One process per reader.
  - States: no run, a run in the session root, and a run only in the sibling worktree; each from two working directories.
  - Controls: the reader of the split commit of `[P1-T1]`, taken from git, must show lost refusals in the F7 class and in the F8 class; otherwise the comparison proves nothing and the generator is corrected.
  - Acceptance: for both runtimes, zero lost refusals and zero lost STORE paths, with no excepted class. The record states generator, seed, number, per-state results, control results, and each class of newly refused texts with its reason; no ordinary text of AC-4 is in such a class. A loss returns the work to `[P1-T3]`, and this task runs again.
- [ ] [P1-T5] Make rule U3 of `.claude/hooks/enforce-ux-agent-write-scope.ps1` and its bundle copy recognize protected paths regardless of case and trailing dots, after the failing rows exist.
  - Context:
    - Edit: `.claude/hooks/enforce-ux-agent-write-scope.ps1` | `Get-UxAgentWriteScopeProtectedTargetDecision`
    - Edit: `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` | `denies <Agent> a write to <Protected> (U3)`
    - Match: `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` | `keeps a path that only resembles a protected path outside U3`
    - Test: `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` | `keeps the bundle copy of the hook byte-identical`
  - Rows, synthetic and labeled: changed case in each fixed segment, one and two trailing dots, and both together, for the approval path and the run-state file, in Windows and POSIX form. Negative rows: `approvals-notes.md`, a folder `myapprovals`, and `ux-state.json.md`.
  - The help sentence on ordinal comparison is corrected; it states that the receipt-store comparison is unchanged.
  - Acceptance: the new positive rows fail before the edit, recorded in `<FEATURE>/evidence/regression-testing/fail-before-u3.<timestamp>.md`; afterwards the whole suite passes.
- [ ] [P1-T6] Refuse an empty list or object inside a list in `.claude/lib/ux-workflow/UxHandoffDocument.psm1` and its two copies, after the failing rows exist.
  - Context:
    - Edit: `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `Get-UxHandoffInputDefect`
    - Edit: `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` | `Get-UxHandoffInputDefect`
    - Edit: `tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Refusal.Tests.ps1` | `refuses an input whose member <Member> is <Case> (fixture)`
    - Edit: `tests/scripts/claude-lib/ux-workflow/Invoke-UxImplementationHandoff.Tests.ps1` | `refusal`
    - Match: `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `ConvertTo-UxHandoffBlock`
    - Test: `tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Parity.Tests.ps1` | `writer file <Case> is byte-identical in each copy`
  - Copies: `.claude/lib/ux-workflow/`, its Claude bundle copy, and `extensions/drm-harness/resources/lib/ux-workflow/`. The check is one private recursive predicate.
  - Rows: a list that holds an empty list, a list that holds an empty object, and one nested case, each in an object beside a filled member, because a list that stands directly as the member is refused already. The row `accepts a mapping object with one filled member and an empty list (fixture)` stays unchanged.
  - Acceptance: the new rows fail before the edit, recorded in `<FEATURE>/evidence/regression-testing/fail-before-handoff.<timestamp>.md`; afterwards the command gives exit code 1, a line that starts with `UX_HANDOFF_REFUSED: HANDOFF_INPUT_INCOMPLETE: `, no exception, and zero write calls; the `ux-workflow` handoff suites pass.
- [ ] [P1-T7] Correct the present-state text in `docs/ux-gated-workflow.md` and in the spec of #1330.
  - Document: the Penpot item of `## Limits`, in the order of design item 7. The traceability table does not change.
  - Spec `.dev/active/1330-ux-engineering-handoff-and-distribution/spec.md`: the sentences in `## API / CLI Surface`, `## Upstream Contract Dependencies` (rows V-3, V-7, and V-9 included), and `## Constraints & Risks` that say #1327 or #1328 is not merged or is to be confirmed now state that both are merged. `## Acceptance Criteria` does not change.
  - Task check: `UxAcceptance.Traceability.Tests.ps1`.
  - Acceptance: the suite passes, with `limits state <Case>` and `limits state the present behavior of <Case>`; a reading of both files finds no remaining sentence that calls #1327 or #1328 unmerged; the diff of the spec holds no line of its acceptance criteria.
- [ ] [P1-T8] [phase-gate] Run the Phase 1 gate and commit Stage A. Record: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Static stages: format, lint, and type check for the changed PowerShell, Python, and TypeScript files.
  - Unit stage: the union of the selections of `[P1-T1]` to `[P1-T7]`, plus:
    - Pester: `ux-hooks.Registration`, `hook-dependency-failure.Claude`, `hook-dependency-failure.Codex`, `PreToolUseDispatch.Parity`, `enforcement-hooks-no-python-invocation`, `test-name-uniqueness`, `ux-implementation-handoff-skill-contract`, `ux-skills-and-agents-contract`, the `UxAcceptance.*` suites, and `HarnessGeneration.RepoGate`;
    - pytest: the Claude and the Codex push-down resource contract and pack-manifest completeness tests, `test_push_down_pack_manifest_dependency_closure.py`, and `test_codex_core_manifest_closure.py`;
    - Jest: `push-down-bundle-manifest-completeness.test.ts`.
  - Acceptance: every stage passes in one pass with no expected failure left, no file is rewritten by the formatter, and the tree is clean after the commit. The stop point follows.

### Phase 2 — Stage B and final QC

- [ ] [P2-T1] Settle every row of the newest `<FEATURE>/evidence/other/stage-b-inputs.<timestamp>.md` and record the results in `<FEATURE>/evidence/other/stage-b-results.<timestamp>.md`.
  - Precondition: the inputs file exists. It holds one row per finding (source, text, and disposition: correct here, or cause outside this change with the reason), or the line `FINDINGS: none`. Sources are the CI run of pull request #1384 and a separate review of that whole pull request.
  - A behavior finding gets a failing test first, with its fail-before run in the results row. Each changed path gets a test selection, which runs after the change. Copies, manifests, and generated files of a changed path are updated with it.
  - The results record lists each changed path; the scope check of `[P2-T7]` accepts those paths as covered by this task. A change to a reader file or ENTRY repeats the comparison of `[P1-T4]` on the new tree.
  - A finding that needs a design decision, or that changes an acceptance criterion, is recorded and reported, not implemented.
  - Acceptance: each input row has exactly one result row with the disposition, the changed paths, and the test result, or the cause and its evidence; with `FINDINGS: none` the record states that line and no path changes. The result is committed.
- [ ] [P2-T2] Run format, lint, and type check for each language on the resulting tree and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md`, `final-qc-static-python.<timestamp>.md`, and `final-qc-static-typescript.<timestamp>.md`.
  - Acceptance: every exit code is 0 with zero errors; tree state and file hashes before and after each formatter are equal. PowerShell has no type check. A failure or a rewrite restarts the loop at this task.
- [ ] [P2-T3] Run the full Pester suite once with coverage and record `<FEATURE>/evidence/qa-gates/final-qc-pester.<timestamp>.md`.
  - Acceptance: exit code 0, zero failures, and the counts and repo-wide line coverage are stated. A correction restarts the loop at `[P2-T2]`.
- [ ] [P2-T4] Run the full pytest suite once with coverage and record `<FEATURE>/evidence/qa-gates/final-qc-pytest.<timestamp>.md`.
  - Acceptance: exit code 0, zero failures, and the counts and line and branch coverage are stated. A correction restarts the loop at `[P2-T2]`.
- [ ] [P2-T5] Run the full extension Jest suite once with coverage and record `<FEATURE>/evidence/qa-gates/final-qc-jest-extension.<timestamp>.md`.
  - Acceptance: exit code 0, zero failures, and the counts and line and branch coverage are stated. A correction restarts the loop at `[P2-T2]`.
- [ ] [P2-T6] Compare coverage with the `Phase 0 baseline` and record `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md`.
  - Subjects: the repo-wide values of each suite; each production file of condition (c) in `[P0-T3]`; WORDS in `.claude/hooks` and `.codex/hooks`; and each production file that `[P2-T1]` changed.
  - Acceptance: each subject has at least 85% line coverage, and Python and TypeScript have at least 75% branch coverage; no changed line that was covered is now uncovered; the new WORDS file is judged on the threshold and on the coverage of the lines moved from COMMAND. No coverage exclusion is added.
- [ ] [P2-T7] Verify the scope and check off AC-1 to AC-9 in `issue.md`. Record: `<FEATURE>/evidence/qa-gates/scope-and-criteria.<timestamp>.md`.
  - Scope: the name list of the diff from the scope base to `HEAD`, together with `git status --porcelain`, holds only paths of `## Write Set` and changed paths that the results record of `[P2-T1]` lists.
  - Acceptance: no other path; no changed acceptance criterion text in any file; the record names the evidence of each criterion; a criterion without passing evidence stays unchecked and is reported.
- [ ] [P2-T8] Do the self-review against the three review checklists and record `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Templates: those that `resolve_policy_audit_template_asset` returns for the selectors `template`, `code-review-template`, and `feature-audit-template`.
  - Mandatory rows: `Superseded statements` (help texts, brief, docs, and spec after the split, F7, F8, and U3) and `Multi-runtime edge values` (Claude and Codex decisions, Windows and POSIX forms, empty values).
  - Acceptance: each row has a result with evidence, and no row is FAIL. A correction restarts the loop at `[P2-T2]`.

## Requirement Test Inventory

- R-001 | AC-1: WORDS has four byte-identical copies below 500 lines, is loaded on both runtimes, and is in the manifests | P1-T1 | TEST: ux-write-boundary.Parity.Tests.ps1, the `$script:Twin` and manifest rows
- R-002 | AC-1: the Codex-only install publishes the new file | P1-T1 | TEST: publishes every path of the Codex-only expected list
- R-003 | AC-1: the split alone changes no result | P1-T1 | TEST: the five reader suites and both decision suites, unchanged apart from load lines
- R-004 | AC-2: a span in an option name of cp, mv, or sed is counted | P1-T2, P1-T3 | TEST: decides <Position> as <Expected>
- R-005 | AC-2: a governed path is refused during a run on both runtimes | P1-T2, P1-T3 | TEST: denies <Form> <StateCase> with <Code>, not-derivable rows
- R-006 | AC-2: a STORE path is refused with and without a run on both runtimes | P1-T2, P1-T3 | TEST: denies <Form> <StateCase> with <Code>, receipt-store rows
- R-007 | AC-3: no lost refusal and no lost STORE path against the old reader | P1-T4 | NO-TEST: needs the files of an earlier commit and 15000 generated texts; evidence is evidence/other/reader-comparison
- R-008 | AC-4: commit with trailer, pull-request body, and read-only command stay admitted on both runtimes | P1-T2, P1-T3 | TEST: gives no output during a run for <Form>
- R-009 | AC-5: U3 recognizes changed case and trailing dots in Windows and POSIX form | P1-T5 | TEST: denies <Agent> a write to <Protected> (U3)
- R-010 | AC-5: names that only resemble a protected path are not U3 | P1-T5 | TEST: keeps a path that only resembles a protected path outside U3
- R-011 | AC-6: a list with an empty list or object is an incomplete input | P1-T6 | TEST: refuses an input whose member <Member> is <Case> (fixture)
- R-012 | AC-6: exit code 1, named refusal line, no exception, nothing written | P1-T6 | TEST: the new rows in context refusal of Invoke-UxImplementationHandoff.Tests.ps1
- R-013 | AC-7: a literal sibling-worktree operand beside a span is refused | P1-T2, P1-T3 | TEST: denies a literal operand in a sibling worktree beside a span
- R-014 | AC-7: the exact targets are returned beside the record | P1-T2, P1-T3 | TEST: gives a record and the exact targets for <Form>
- R-015 | AC-8: the document states the live check and the open part | P1-T7 | TEST: limits state the present behavior of <Case>
- R-016 | AC-8: the spec of #1330 states the merge of #1327 and its criteria do not change | P1-T7 | NO-TEST: status prose of one feature folder; evidence is the diff reading in scope-and-criteria
- R-017 | AC-9: each CI failure of pull request #1384 is corrected or its outside cause is recorded | P2-T1 | NO-TEST: the failures are known only from the inputs file; evidence is stage-b-results with a named test per behavior finding

## Write Set

- `.claude/hooks/ux-write-boundary-command-words.ps1` (create)
- `.codex/hooks/ux-write-boundary-command-words.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-words.ps1` (create)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-words.ps1` (create)
- `.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `.claude/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1` (modify)
- `.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` (modify)
- `.claude/hooks/enforce-ux-agent-write-scope.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-agent-write-scope.ps1` (modify)
- `.claude/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1` (modify)
- `tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1` (modify)
- `tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Refusal.Tests.ps1` (modify)
- `tests/scripts/claude-lib/ux-workflow/Invoke-UxImplementationHandoff.Tests.ps1` (modify)
- `tests/scripts/dev_tools/test_ux_epic_pack_manifest_placement.py` (modify)
- `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` (modify)
- `docs/ux-gated-workflow.md` (modify)
- `.dev/active/1330-ux-engineering-handoff-and-distribution/spec.md` (modify)
- `.dev/active/1385-ux-boundary-option-span/**` (create)
- `.dev/potential/promoted/2027-01-02-ux-boundary-option-span.md` (create)

## Pre-Mortem

- Review checklists: a help text, the brief, or a document could still state the old limit or the old file list; `[P1-T1]`, `[P1-T3]`, and `[P1-T7]` change them, and the row `Superseded statements` of `[P2-T8]` checks them.
- Coverage: the split moves covered lines out of COMMAND and can lower its percentage; `[P2-T6]` judges moved lines and WORDS separately, and no exclusion is added.
- Mirror parity: a hook copy, a manifest row, or a brief copy could be missed; the split changes the brief sentence that names the reader files, so `[P1-T1]` updates all four brief copies and the parity suite compares the hook copies.
- File size: COMMAND stands at the parity bound, and STRUCTURE grows by the two rules; the split comes first, each file stays below 500 lines, no bound is raised, and no test file passes 700 lines.
- Test isolation: all new rows are in-memory and labeled; the final QC uses one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and one Jest run with its normal parallel workers, each repeated only after a correction.
- CI-only behavior: this child starts no CI run, so Windows path forms are tested as synthetic texts on Linux, and failures of the CI run of pull request #1384 enter through `[P2-T1]`.
- Evidence: a cited suite baseline could be stale or incomplete, and a comparison without a loss in its controls proves nothing; `[P0-T3]` falls back to a full run per suite, and `[P1-T4]` requires both controls.
