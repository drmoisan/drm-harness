# ux-boundary-heredoc-operand (Remediation Plan, cycle 1)

- **Issue:** #1381
- **Parent (optional):** epic #1325
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T08-02
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit
- **Remediation-Mode:** proportionate

## Scope and Design

The source of this cycle is finding F1 of `remediation-inputs.2027-01-02T08-02.md` in `<FEATURE>` = `.dev/active/1381-ux-boundary-heredoc-operand`. F2, F3, and F4 are out of scope. The terms SPAN(x), STORE, STRUCT, CMD, and **four locations**, and the execution rules (fixtures, refused calls, `SCRATCH`, scope base), are those of `plan.2027-01-02T01-49.md`, the **original plan**.

**Defect.** `Get-UxWriteBoundaryCommandTarget` discards the blind result when the helper counts a span, the command word holds no `$`, and the blind texts give no record. The exact read then continues and its record has no `Word`, so STORE is not recognized.

**When the blind texts give no record although a command word was read** (derived by reading CMD, STRUCT, and the scanner):

| Position | Can the blind record be missing? |
|---|---|
| Output redirection operand, each operator form | No. Each live output operator gives a record in every blind text. |
| Operand of `rm`, `mv`, `cp`, `tee`, `touch`, `mkdir` | Only when the word is not read at the command position: a quoted command path with a blank, such as `"/opt/fixture tools/rm"`, is split. |
| File of `sed` | Also when the in-place option is in another blind command than `sed`: after a span, or after a quoted script that holds a separator, such as `'s\|a\|b\|'`. |
| Command word that holds a span | Handled today by `-SpanWord`. |
| Several commands in one text | Each unit is decided on its own, so the same conditions apply to a later unit. |

**Correction.** The rule is general, not a test for `sed`: when the helper counts a span and no prefix word with an option that is not modelled was read, the blind result with its words is returned, and one record is added when it has none. `-SpanWord` is therefore true when `$prefix.Word` is null and the command word either holds a span or holds no `$`. A command word with an ordinary variable and no span keeps its present result without an added record.

**Stated limit that stays.** After `sudo -s` and similar prefixes no command word is read, so nothing shows that a write command receives the span. An added record would refuse `sudo -s fixture-tool SPAN(x)`. When a modelled name does stand after the option, the blind texts already give a record and the words.

**AC-6.** No rerun. The change acts only on a text with a counted span. Where the exact read already gave a variable record, the refused flag stays true. The flag can change in one form only: a span as the `cp` source after a quoted command path with a blank, which changes from not refused to refused, as AC-1 requires. The latest `refusal-rate.*.md` states that each population holds one command with a message heredoc, which both readers refuse already, so the recorded counts cannot change.

Runtime tier: `pester=CURRENT`. This fast-mode child starts no CI run, so the local full run of Phase 2 is the evidence for the merged head.

## Implementation Plan

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PowerShell static baseline for the `.claude/hooks` and `.codex/hooks` copies of CMD and the three test files of `## Write Set` in `<FEATURE>/evidence/remediation-baseline/static-powershell.<timestamp>.md`, with the non-writing format comparison and the analyzer run of [P0-T1] of the original plan.
  - Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the count of files that differ and the finding count. It cites the latest `<FEATURE>/evidence/baseline/pester.*.md` as the `Phase 0 baseline` of this cycle; no test suite is run. Type checking is not applicable.

### Phase 1 — Correction of F1

- [x] [P1-T1] [expect-fail] Add the reader rows to `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1`, `Context 'message heredoc and live substitution operands'`, before the hook edit. Each row has a unique `Form` label, and no existing row changes.
  - Context:
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `Context 'message heredoc and live substitution operands'`
    - Match: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the store path as a word for <Form>`
  - Fail before, rows of `returns the store path as a word for <Form>` (7):
    - `sed SPAN(s/a/b/) -i SPAN(STORE)`
    - `sed -e SPAN(s/a/b/) -i SPAN(STORE)`
    - `sed s/a/b/ SPAN(STORE) -i`
    - `sed 's|a|b|' -i SPAN(STORE)`
    - `"/opt/fixture tools/rm" SPAN(STORE)`
    - `git commit -m SPAN(fixture note) && sed s/a/b/ SPAN(STORE) -i`
    - `sudo -s fixture-tool SPAN(fixture note); sed s/a/b/ SPAN(STORE) -i`
  - Fail before, rows of `gives a record and no target for <Form>` (2), each span with the body `src/main/fixture.ts`: `sed s/a/b/` SPAN `-i`, and `"/opt/fixture tools/cp"` SPAN `docs/fixture.md`.
  - Fail before, the new case `adds one record that names the message heredoc when the blind texts give none`: `sed s/a/b/` SPAN `-i` gives exactly one unresolvable record, with the `Command` value `message-heredoc`, the kind `substitution`, and an empty operand.
  - Pass before, rows of `returns the store path as a word for <Form>`, which guard the positions that work today: `sed -i s/a/b/ SPAN(STORE)`; `cp SPAN(STORE) -t docs/out`; `mv SPAN(docs/fixture.md) -t SPAN(STORE)`; `rm SPAN(docs/fixture.md) -f SPAN(STORE)`; and SPAN(STORE) after `2>>`, `>&`, `&>`, `&>>`, and `3<>`.
  - Pass before, rows of `keeps the exact target of <Form>`: `sed -e SPAN(s/a/b/) -i src/main/fixture.ts` and `sed SPAN(s/a/b/) -i src/main/fixture.ts`.
  - Pass before, a row of `keeps <Form> without a record`: the limit `sudo -s fixture-tool SPAN(fixture note)`, with an empty uncovered list.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.R1-P1-T1.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and by name exactly the 10 failing cases on each of the two copies; every other case of the file passes. A planned row with another result is reported, and no row is removed or reworded to match.
- [x] [P1-T2] [expect-fail] Add three forms to the `$storeWrite` list of the `hidden write operands` block in `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` and `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1`, before the hook edit: `sed s/a/b/ SPAN(STORE) -i`, `sed 's|a|b|' -i SPAN(STORE)`, and `"/opt/fixture tools/rm" SPAN(STORE)`.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Claude): hidden write operands'`
    - Edit: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `Describe 'enforce-ux-write-boundary.ps1 (Codex): hidden write operands'`
    - Test: `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
    - Test: `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | `denies <Form> <StateCase> with <Code>`
  - Behavior: the list expands each form to `denies <Form> <StateCase> with <Code>` with a run and without a run, with the code `UX_BOUNDARY_RECEIPT_STORE_WRITE`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.R1-P1-T2.<timestamp>.md` records a non-zero `EXIT_CODE:`, the same `ExpectedExitCode:`, and exactly 6 failing cases per runtime by name; every other case of both files passes.
- [x] [P1-T3] Correct `Get-UxWriteBoundaryCommandTarget` in `.claude/hooks/ux-write-boundary-command.ps1` as **Correction** states and byte-copy the file to the other three of the four locations.
  - Context:
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`
    - Edit: `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandBlindTarget`
    - Match: `.claude/hooks/ux-write-boundary-command-structure.ps1` | `Test-UxWriteBoundaryCommandSpanOperand`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `returns the store path as a word for <Form>`
  - Code: the condition of `-SpanWord` changes in place, and the blind result is returned whenever `$prefix.Word` is null or it holds a record. In `Get-UxWriteBoundaryCommandBlindTarget` the `Command` label of the added record changes from `command word` to `message-heredoc`, which is exact for a command word and for an operand. No other condition changes, and STRUCT is not edited.
  - Help, in place and without added lines: the `Text entry` paragraph of `.NOTES` states that the records of an unresolvable text come from the three blind texts, and that one record is added when rule M counts a span of a command whose word was read and those texts give none. The `Rule M` paragraph of STRUCT stays exact and is not changed.
  - Existing tests: all unchanged. No test asserts the old label. `reads a plain text fail closed when the command word of a resolved structure holds a variable` and the no-output cases for a variable as the command word keep their results, because no record is added for a word without a span.
  - Acceptance: every case of the three test files of [P1-T1] and [P1-T2] passes, recorded in `<FEATURE>/evidence/regression-testing/pass-after.R1.<timestamp>.md`; the four copies of CMD have equal hashes, and each has at most 499 lines.
- [x] [P1-T4] [phase-gate] Run the remediation gate: stages 1 to 6 with the unit stage in coverage mode, and record `<FEATURE>/evidence/qa-gates/remediation-gate.R1.<timestamp>.md`.
  - Union: the Pester, pytest, and Jest lists of [P1-T9] of the original plan, unchanged. They hold the three edited test files and, under `tests/scripts/claude-runtime/`, `enforcement-hooks-no-python-invocation.Tests.ps1` and `test-name-uniqueness.Tests.ps1`.
  - Acceptance: one clean pass with zero failures; the artifact records the union, the selection rule, and the line coverage of CMD and STRUCT in `.claude/hooks` and `.codex/hooks`, each at least 85%, with every executable line that [P1-T3] changed covered.

### Phase 2 — Final QC Loop

A failure or a file rewrite in [P2-T2] or [P2-T3] restarts the loop at [P2-T2]. No Python or TypeScript file changes in this cycle, so no full pytest or Jest run is planned.

This phase was repeated on 2027-01-02T08-46 (UTC) after the integration sync that merged issue #1328; the repeated run wrote a new evidence file for each task.

- [x] [P2-T1] Fetch `origin/epic/ux-gated-workflow-integration` and merge it into the item branch when it holds commits that `HEAD` does not hold; otherwise record that it has not moved. Record `<FEATURE>/evidence/other/integration-sync.R1.<timestamp>.md`.
  - After a merge: the pytest and Jest files of the test selection of the merged paths run through the launcher, in the sync-check form; the merged Pester files are covered by [P2-T3]. A merge conflict in a file of `## Write Set` is reported and stops the task.
  - Acceptance: the artifact carries the four required fields and states moved or not moved; after this task `git merge-base --is-ancestor origin/epic/ux-gated-workflow-integration HEAD` exits 0, and each selected file passes.
- [x] [P2-T2] Run PoshQC format, analyze, and `Invoke-PoshQCLeakScan` for the PowerShell files of `## Write Set` and record `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` with each step's command, exit code, and finding count.
  - Acceptance: the SHA-256 of each file and `git status --porcelain` are identical before and after the format step, the analyzer reports zero findings, the leak scan exits 0, and type checking is recorded as not applicable.
- [x] [P2-T3] Run one full `pester` launcher run on the final tree and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md` with a comparison to the latest `pester.*.md` under `<FEATURE>/evidence/baseline/`.
  - Acceptance: zero failures; the artifact carries the four required fields, `Head:`, `Pass type: full`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, pass and fail counts, and repo-wide line coverage.
  - Comparison: the artifact states baseline, post-change, and changed-line coverage for CMD and STRUCT in both hook trees. Each is at least 85% with no drop, repo-wide coverage does not drop, and there is no new failing test. A repo-wide drop that comes only from files merged by [P2-T1] is listed by file and reported.
- [x] [P2-T4] Verify the scope of this cycle and check off AC-1 and AC-3 in `<FEATURE>/issue.md`, recording `<FEATURE>/evidence/other/scope-and-ac.R1.<timestamp>.md`.
  - Method: `git diff --name-status` against the result of `git merge-base origin/epic/ux-gated-workflow-integration HEAD`, together with `git status --porcelain`.
  - Acceptance: every listed path is covered by `## Write Set` below or by that of the original plan; no copy of `enforce-ux-write-boundary.ps1`, `ux-write-boundary-command-scan.ps1`, `ux-write-boundary-policy.ps1`, or `hook-command-scanner.ps1` is listed; the four copies of CMD have equal hashes; the criterion text of `issue.md` is unchanged and only the two checkboxes change; and the artifact names the test that proves each of AC-1 and AC-3.
- [x] [P2-T5] Resolve the audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the scope base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item, including the `Superseded statements` and `Multi-runtime edge values` rows and the selector names without returned paths.
  - Acceptance: no FAIL row; a FAIL row is fixed, the loop is re-run from [P2-T2], and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-1, AC-3: sed with the in-place option after a span or after a quoted separator gives the store path as a word | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-002 | AC-1, AC-3: a modelled command named by a quoted path with a blank gives the store path as a word | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-003 | AC-1: a later command of one text is decided on its own, also after an admitted span and after a stated limit | P1-T1, P1-T3 | TEST: returns the store path as a word for <Form>
- R-004 | AC-1: a governed path in such a span gives only records of the kind substitution and no target | P1-T1, P1-T3 | TEST: gives a record and no target for <Form>
- R-005 | The added record names the message heredoc and is the only record | P1-T1, P1-T3 | TEST: adds one record that names the message heredoc when the blind texts give none
- R-006 | AC-3: the store path is refused with and without a run on both runtimes | P1-T2, P1-T3 | TEST: denies <Form> <StateCase> with <Code>
- R-007 | AC-1, AC-2: the target directory of cp and mv, a second span after an option, and each redirection form keep their words | P1-T1 | TEST: returns the store path as a word for <Form>
- R-008 | Unchanged: the sed script before the in-place option is not counted, and the exact target stays | P1-T1 | TEST: keeps the exact target of <Form>
- R-009 | Unchanged limit: a tool that is not modelled after sudo -s with a span gives no record | P1-T1 | TEST: keeps <Form> without a record
- R-010 | Unchanged: sed -n with a span as its script and every commit-message row give no record | P1-T3 | TEST: keeps <Form> without a record
- R-011 | Unchanged: a command word with a variable and no span gets no added record | P1-T3 | TEST: gives no output during a run for <Form> behind a variable as the command word
- R-012 | AC-7: the four copies of CMD are byte-identical | P1-T3 | TEST: AC-41 has one hash for <Twin> in every location
- R-013 | AC-7: each copy of CMD has at most 499 lines | P1-T3 | TEST: keeps <Twin> below 500 lines
- R-014 | The Text entry paragraph states the added record | P1-T3 | NO-TEST: explanatory help prose; evidence is the diff read in self-review.<timestamp>.md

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

- Review checklists: a correction for the three reported texts alone would leave the quoted-separator and quoted-path forms open; the correction is a general rule with a row for each form, and [P2-T5] walks the three templates.
- Coverage: no executable line is added, and the changed lines run in the rows of [P1-T1]; [P1-T4] and [P2-T3] read the per-file figures. PowerShell has no branch gate.
- Mirror parity: [P1-T3] copies CMD to the four locations in the same task, and the parity, identity, and resource contract tests are in the gate union. No fact of the execution-environment brief changes, so no brief task is needed.
- File size: CMD has 499 lines and `keeps <Twin> below 500 lines` allows no more, so the code and the help change in place. The three test files stay below 500 lines.
- Test isolation: the new cases call pure functions or the existing in-memory seams and write no file and no global state. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run over the contract files, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: this child starts no CI run; both hook test folders run on Linux in `poshqc / PowerShell hook suites (Linux)` for the integration pull request, and the fixtures use forward slashes and line feeds written in the strings.
- Evidence: both fail-before artifacts are written before the hook edit, the new files carry their own write time, and no earlier evidence file is edited.
