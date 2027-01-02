# ux-boundary-heredoc-operand (Remediation Plan, cycle 2)

- **Issue:** #1381
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T09-05
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit
- **Remediation-Mode:** proportionate

## Scope and Design

The source of this cycle is finding F6 of `remediation-inputs.2027-01-02T09-05.md` in `<FEATURE>` = `.dev/active/1381-ux-boundary-heredoc-operand`. F2, F3, F4, and F5 are out of scope, and the `## Do Not Do` list of the inputs applies. SPAN(x), STORE, STRUCT, CMD, **four locations**, and the execution rules are those of `plan.2027-01-02T01-49.md`, the **original plan**. `FAR` is `/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json`, the absolute fixture path that STORE resolves to.

**Property.** For a text of plain forms that this branch reads blind, every receipt-store path that the exact reader of the merge base finds as a target is still recognized, with and without a run.

**How each form of a target path keeps its recognition:**

| Form beside a counted span | Before this cycle | Kept by |
|---|---|---|
| Separate word; separate `-t` value; `~/`; relative path or dot segments without a blank, a separator, or a bracket | kept | a word of the blind texts, resolved against cwd and profile path by the entry hook |
| `-tSTORE`, `-ftSTORE`, `--target-directory=STORE`, `--target=STORE`, whole option quoted | lost after a span | part 1 and part 2 |
| `-t"STORE"`, `--target-directory="STORE"` | kept | a word of blind text 2, where a quote is a separator |
| The same option before the span | kept | the operand of the blind record |
| Quoted path with a blank, `;`, `&`, a pipe, `<`, `>`, or a parenthesis before its dot segments | lost | part 2 |
| Quoted path written with backslashes; backslash-blank pair before dot segments | lost | part 2 |
| Quoted path with an apostrophe, for example in the profile folder | lost when that segment stays in the resolved path | part 2 |
| Quoted path with `$`, a square bracket, a brace, `*`, or `?` | no target at the merge base | not applicable |
| `>`, `>>`, `2>`, `>&`, `&>`, `&>>`, `3<>` with an unquoted path | kept | a word; the split includes `&`, `<`, and `>` |
| The same operators with one of the quoted paths above | lost | part 2 |
| Command behind `env -C`, `sudo -D`, and other modelled prefixes | as its operand form | parts 1 and 2; the prefix does not change an absolute or `~/` operand |
| Later command in the same text | as its operand form | parts 1 and 2; part 2 reads the whole text |
| A store folder followed by a span, `STORE-folder/`SPAN | kept unless quoted with a blank | a word, or part 2 |
| An option letter in a span, `-`SPAN(r)`tSTORE`, beside a counted span | lost | part 2 |

**Correction, two parts, both in `Get-UxWriteBoundaryCommandBlindTarget`.**

1. Word loop: a word of the form `-tVALUE` (a short cluster that ends in t, as the parser reads it) or `--name=VALUE` also adds VALUE. The whole word stays. This is the candidate of the inputs. It is needed for texts where no exact read names the option, such as `cp $(echo docs/a.md) --target-directory=STORE`.
2. Exact operands: a new optional string parameter `ExactText` receives the converted text of a resolved structure. Each quoted run of 15 or more `$` becomes a word of 15 `x`, which is the placeholder form of the merge-base reader. The text is read once through the existing `-Segment` path, and the operand of each target and each unresolvable record is added to `Word`, without a trailing `$(` that the attached-substitution rule appended. This gives the merge-base targets by construction, so the property does not depend on a list of spellings.

The calls of `Get-UxWriteBoundaryCommandTarget` for a counted span, for a `$` command word, and for the words of a substitution record pass the text. The call for a text outside the plain forms does not. Part 2 never adds a target, a record, or an uncovered form. Part 1 alone would leave the quoted and backslash rows open, and part 2 alone would leave the substitution text open.

**Side effect, stated in the help text.** A text that has a record and only reads a store path through such an option or operand is refused as well. This is the fail-closed direction and equals the present effect of a separate word.

**Outside the property.** A span inside an option name of `cp`, `mv`, or `sed`, with no counted span in the text, is not read blind: `cp docs/a.md docs/b.md -`SPAN(r)`tSTORE` and `sed -`SPAN(n)`i s/a/b/ STORE`. The merge base matched the option only because its placeholder letter fits the cluster pattern. Rule M already states that an option name hidden in a span is not read, and counting it would change the positions of decision MS-6. [P1-T4] counts this form apart.

**AC-6.** No rerun. The measurement counts a command as refused when its result holds an unresolvable record. This cycle changes only `Word`, so the flag of no command can change.

Runtime tier: `pester=CURRENT`. This fast-mode child starts no CI run, so the local full run of Phase 2 is the evidence for the merged head.

## Implementation Plan

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PowerShell static baseline for the `.claude/hooks` and `.codex/hooks` copies of CMD and the three test files of `## Write Set` in `<FEATURE>/evidence/remediation-baseline/static-powershell.<timestamp>.md`, with the non-writing format comparison and the analyzer run of [P0-T1] of the original plan.
  - Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the count of files that differ and the finding count. It cites the latest `<FEATURE>/evidence/baseline/pester.*.md` as the `Phase 0 baseline` of this cycle; no test suite is run. Type checking is not applicable.

### Phase 1 — Correction of F6

- [x] [P1-T1] [expect-fail] Add the reader rows to `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`, `Context 'message heredoc and live substitution operands'`, before the hook edit. Each row has a unique `Form` label, and no existing row changes.
  - Context:
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `Context 'message heredoc and live substitution operands'`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandBlindTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the store path as a word for <Form>`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the exact operand as a word for <Form>`
  - Fail before, rows of `returns the store path as a word for <Form>` (9):
    - the seven texts of F6: `cp SPAN(docs/a.md) -tSTORE`; `cp SPAN(docs/a.md) --target-directory=STORE`; `cp docs/b.md SPAN(docs/a.md) --target=STORE`; `cp SPAN(docs/a.md) "--target-directory=STORE"`; `mv SPAN(docs/a.md) --target-directory=STORE`; `mv SPAN(docs/a.md) -ftSTORE`; `cp > SPAN(docs/o) -tSTORE`
    - `cp $(echo docs/a.md) --target-directory=STORE`
    - `env -C docs/out cp SPAN(docs/a.md) -tSTORE`
  - Fail before, rows of the new case `returns the exact operand as a word for <Form>` (13). The case asserts at least one unresolvable record and that `Word` contains the row's `Expected` text, which is the written path without quotes and with a backslash-blank pair as a blank:
    - `rm SPAN(docs/a.md)` followed by each of: `"/synthetic dir/..FAR"`; `'/synthetic;dir/..FAR'`; `'/synthetic(dir)/..FAR'`; FAR in single quotes with each `/` as a backslash; `/synthetic\ dir/..FAR`; `2>> "/synthetic dir/..FAR"`; `"docs/fixture dir/../../../..FAR"`; `"~/a b/../.drm-harness/ux-approval/fixture.json"`
    - `rm SPAN(docs/a.md); touch "/synthetic dir/..FAR"`
    - `cp SPAN(docs/a.md) --target-directory="/synthetic dir/..FAR"`
    - `cp SPAN(docs/a.md) -`SPAN(r)`tSTORE`, with STORE as `Expected`
    - `rm "/synthetic dir/..` plus the folder of FAR with its closing `/` and quote, directly followed by SPAN(fixture.json), with that folder path and 15 `x` as `Expected`
    - `echo fixture > ` and the same quoted folder path, directly followed by `$(echo fixture.json)`, with that folder path as `Expected`
  - Pass before, rows of `returns the store path as a word for <Form>` (5): `cp SPAN(docs/a.md) -t STORE`; `cp SPAN(docs/a.md) -t"STORE"`; `rm SPAN(docs/a.md) 2>STORE`; `sudo -D docs/out rm SPAN(docs/a.md) STORE`; `rm SPAN(docs/a.md); touch STORE`.
  - Pass before, a row of `keeps <Form> without a record`: `grep SPAN(rm src) --file=STORE`, with an empty uncovered list.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.R2-P1-T1.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and by name exactly the 22 failing cases on each of the two copies; every other case of the file passes. A planned row with another result is reported, and no row is removed or reworded to match.
- [x] [P1-T2] [expect-fail] Add five forms to the `$storeWrite` list of the `hidden write operands` block in `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`, before the hook edit.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Claude): hidden write operands'`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Codex): hidden write operands'`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
  - Fail before (4): `cp SPAN(docs/a.md) --target-directory=STORE`; `mv SPAN(docs/a.md) -ftSTORE`; `cp $(echo docs/a.md) --target-directory=STORE`; `rm SPAN(docs/a.md) "/synthetic dir/..FAR"`.
  - Pass before (1): `cp --target-directory=STORE SPAN(docs/a.md)`. This row stands here and not in the reader suite, because its path is recognized through the record operand and not through `Word`.
  - Behavior: the list expands each form to a case with a run and a case without a run, with the code `UX_BOUNDARY_RECEIPT_STORE_WRITE`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.R2-P1-T2.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and exactly 8 failing cases per runtime by name; every other case of both files passes.
- [x] [P1-T3] Apply both parts of **Correction** in `.claude/hooks/ux-write-boundary-command.ps1` and byte-copy the file to the other three of the four locations.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandBlindTarget`
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Match: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Read-UxWriteBoundaryCommandStructure`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the exact operand as a word for <Form>`
  - Before the edit, write the current four reader files to `SCRATCH` for [P1-T4] as the **uncorrected reader**.
  - Code: `Word` keeps its order and gets each further word once. The `-Segment` read of part 2 passes no `-FailClosed`. No condition of a record, a target, or an uncovered form changes, and STRUCT is not edited.
  - Help, in place: the `Text entry` paragraph of `.NOTES` and the `.OUTPUTS` text of `Get-UxWriteBoundaryCommandTarget` state that `Word` holds the words of the blind texts, the value of each attached `-t` or `--name=` option, and the operands of the exact read, and that a store path which the text only reads in one of these places is refused as well.
  - Size: CMD has 499 lines and may not grow. The correction adds three code lines and three help lines, and each of them replaces a line by joining two adjacent short statements, for example the two about `$changes`. No help statement is lost.
  - Existing tests: all unchanged. `returns the words of the blind texts for <Form>` holds a text outside the plain forms without an option value and a text without a record. The mock cases of `Context 'plain texts'` assert targets and records only.
  - Acceptance: every case of the three test files of [P1-T1] and [P1-T2] passes, recorded in `<FEATURE>/evidence/regression-testing/pass-after.R2.<timestamp>.md`; the four copies of CMD have equal hashes, and each has at most 499 lines.
- [x] [P1-T4] Compare the merge-base reader, the uncorrected reader, and the corrected reader over generated synthetic texts and record `<FEATURE>/evidence/other/reader-comparison.R2.<timestamp>.md`.
  - Method: the merge-base versions of `hook-command-scanner.ps1`, the files it dot-sources, the scan file, STRUCT, and CMD are `git show` output files in `SCRATCH`; the script is created there with the Write tool. Each reader runs in its own process over the same texts from a fixed seed. No generated command is executed. Recognition means that `Get-UxWriteBoundaryEntryTarget` returns a path under the store root.
  - Dimensions: each modelled command and each redirection operator of the table; span position and count, a substitution, or neither; each option spelling; each path form of the table, with `~/`, absolute, and relative spelling; unquoted, single-quoted, and double-quoted; prefix words with and without a directory option; an earlier or later command; three profile paths (plain, with a blank, with an apostrophe).
  - Sizes: at least 6000 texts with a span and at least 4000 without one.
  - Acceptance, every text except the form reported apart below: 0 texts in which the merge-base reader has a store target and the corrected reader gives no store recognition.
  - Acceptance, control: on the same texts the uncorrected reader loses more than 0 paths in the attached-option class and more than 0 in the quoted-operand class, so the comparison can detect both losses.
  - Acceptance, all texts, uncorrected against corrected: targets, records, and uncovered forms are equal, and `Word` only gains entries. This covers the texts without a span; their known differences from the merge base come from the corrections H1, H2, and H3 and are reported as a count.
  - Report apart, by count: texts with a span inside an option name of `cp`, `mv`, or `sed` and no counted span, as **Outside the property** states. The generator marks each such text when it builds it, before any reader runs.
  - Acceptance, record: the artifact carries the four required fields, the seed, the dimensions, and counts and shapes only. It records that the script, the reader files, and the outputs in `SCRATCH` are deleted.
- [ ] [P1-T5] [phase-gate] Run the remediation gate: stages 1 to 6 with the unit stage in coverage mode, and record `<FEATURE>/evidence/qa-gates/remediation-gate.R2.<timestamp>.md`.
  - Union: the union of [P1-T4] of `remediation-plan.2027-01-02T08-02.md`, which is the Pester, pytest, and Jest lists of [P1-T9] of the original plan, unchanged. They hold the three edited test files and, under `tests/scripts/claude-runtime/`, `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`.
  - Acceptance: one clean pass with zero failures; the artifact records the union, the selection rule, and the line coverage of CMD and STRUCT in `.claude/hooks` and `.codex/hooks`, each at least 85%, with every executable line that [P1-T3] changed covered.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T2] or [P2-T3] restarts the loop at [P2-T2]. No Python or TypeScript file changes in this cycle, so no full pytest or Jest run is planned.

- [ ] [P2-T1] Fetch `origin/epic/ux-gated-workflow-integration` and merge it into the item branch when it holds commits that `HEAD` does not hold; otherwise record that it has not moved. Record `<FEATURE>/evidence/other/integration-sync.R2.<timestamp>.md`.
  - After a merge: the pytest and Jest files of the test selection of the merged paths run through the launcher, in the sync-check form; the merged Pester files are covered by [P2-T3]. `tests/scripts/dev_tools/test_potential_to_issue.py` and `tests/scripts/dev_tools/test_new_active_feature_folder.py` are left out of that selection, because the command hook refuses a command text that names them; they are not run another way, and the artifact states the omission and the reason. A merge conflict in a file of `## Write Set` is reported and stops the task.
  - Acceptance: the artifact carries the four required fields and states moved or not moved; after this task `git merge-base --is-ancestor origin/epic/ux-gated-workflow-integration HEAD` exits 0, and each selected file passes.
- [ ] [P2-T2] Run PoshQC format, analyze, and `Invoke-PoshQCLeakScan` for the PowerShell files of `## Write Set` and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with each step's command, exit code, and finding count.
  - Acceptance: the SHA-256 of each file and `git status --porcelain` are identical before and after the format step, the analyzer reports zero findings, the leak scan exits 0, and type checking is recorded as not applicable.
- [ ] [P2-T3] Run one full `pester` launcher run on the final tree and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md` with a comparison to the latest `pester.*.md` under `<FEATURE>/evidence/baseline/`.
  - Acceptance: zero failures; the artifact carries the four required fields, `Head:`, `Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, pass and fail counts, and repo-wide line coverage.
  - Comparison: the artifact states baseline, post-change, and changed-line coverage for CMD and STRUCT in both hook trees. Each is at least 85% with no drop, repo-wide coverage does not drop, and there is no new failing test. A repo-wide drop that comes only from merged files of the integration branch is listed by file and reported.
- [ ] [P2-T4] Verify the scope of this cycle and the proof of AC-1, AC-3, AC-6, and AC-7 in `<FEATURE>/issue.md`, recording `<FEATURE>/evidence/other/scope-and-ac.R2.<timestamp>.md`.
  - Method: `git diff --name-status` against the result of `git merge-base origin/epic/ux-gated-workflow-integration HEAD`, together with `git status --porcelain`.
  - Acceptance: every listed path is covered by `## Write Set` below or by that of the original plan; no copy of `enforce-ux-write-boundary.ps1`, `ux-write-boundary-command-scan.ps1`, `ux-write-boundary-policy.ps1`, or `hook-command-scanner.ps1` is listed; the four copies of CMD have equal hashes; the criterion text is unchanged and each of the four criteria is checked; and the artifact names the test or evidence file that proves each of them.
- [ ] [P2-T5] Resolve the audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item, including the `Superseded statements` and `Multi-runtime edge values` rows and the selector names without returned paths.
  - Acceptance: no FAIL row; a FAIL row is fixed, the loop is re-run from [P2-T2], and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | F6: the value of an attached, clustered, inline, or abbreviated target directory after a span is a word | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-002 | F6: the same after a live substitution | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-003 | F6, AC-3: a cp and an mv text with an attached target directory are refused with and without a run on both runtimes | P1-T2, P1-T3 | TEST: denies <Form> <StateCase> with <Code>
- R-004 | The option before the span stays refused | P1-T2 | TEST: denies <Form> <StateCase> with <Code>
- R-005 | Property: a quoted operand with a blank, a separator, a parenthesis, or backslashes is a word as written | P1-T1, P1-T3 | TEST: returns the exact operand as a word for <Form>
- R-006 | Property: a backslash-blank pair, a tilde path, and a relative path with dot segments | P1-T1, P1-T3 | TEST: returns the exact operand as a word for <Form>
- R-007 | Property: a redirection with a descriptor, a later command, and an inline option with a quoted value | P1-T1, P1-T3 | TEST: returns the exact operand as a word for <Form>
- R-008 | Property: a store folder followed by a span or by an attached substitution, and an option letter in a span | P1-T1, P1-T3 | TEST: returns the exact operand as a word for <Form>
- R-009 | Property: a command behind a prefix word with a directory option | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-010 | Forms that work today stay: separate and quoted option values, a descriptor redirection, a later command | P1-T1 | TEST: returns the store path as a word for <Form>
- R-011 | Unchanged: an option value of a command that is not modelled gives no record | P1-T1, P1-T3 | TEST: keeps <Form> without a record
- R-012 | Unchanged: the words of a text outside the plain forms without an option value | P1-T3 | TEST: returns the words of the blind texts for <Form>
- R-013 | No store path of the merge base is lost, no record is removed, and only words are added | P1-T4 | NO-TEST: a comparison with files of the merge base that no unit test may read; evidence is reader-comparison.R2.<timestamp>.md
- R-014 | AC-7: the four copies of CMD are byte-identical | P1-T3 | TEST: AC-41 has one hash for <Twin> in every location
- R-015 | Each copy of CMD has at most 499 lines | P1-T3 | TEST: keeps <Twin> below 500 lines
- R-016 | The help text states the further words and the side effect | P1-T3 | NO-TEST: explanatory help prose; evidence is the diff read in self-review.<timestamp>.md

## Write Set

- `.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (modify)
- `.dev/active/1381-ux-boundary-heredoc-operand/**` (modify)

## Pre-Mortem

- Review checklists: F1 and F6 were two losses of the same kind, so the correction reads the merge-base targets again instead of listing spellings, [P1-T4] measures the property with a control, and [P2-T5] walks the three templates.
- Coverage: the added and changed lines run in the rows of [P1-T1]; [P1-T5] and [P2-T3] read the per-file figures. PowerShell has no branch gate.
- Mirror parity: [P1-T3] copies CMD to the four locations in the same task, and the parity, identity, and resource contract tests are in the gate union. No fact of the execution-environment brief changes, so no brief task is needed.
- File size: CMD has 499 lines and `keeps <Twin> below 500 lines` allows no more, so each added line replaces one. The three test files stay below 500 lines; the larger growth is about 35 lines in the reader suite.
- Test isolation: the new cases call pure functions or the existing in-memory seams and write no file and no global state. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run over the contract files, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: this child starts no CI run; both hook test folders run on Linux in `poshqc / PowerShell hook suites (Linux)` for the integration pull request. Fixture paths use forward slashes, except the one row whose subject is a path written with backslashes, which is compared as text.
- Evidence: both fail-before artifacts are written before the hook edit, the comparison artifact holds counts and no host path, the new files carry their own write time, and no earlier evidence file is edited.
