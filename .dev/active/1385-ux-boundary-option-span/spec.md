# ux-boundary-option-span (Spec)

- **Issue:** #1385
- **Parent epic:** #1325 (integration branch `epic/ux-gated-workflow-integration`)
- **Branch:** `bug/ux-boundary-option-span-1385`
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Work Mode:** full-bug (changed from minor-audit; this file is the only source of the acceptance criteria)
- **Research:** `research/2027-01-02T12-25-ux-boundary-option-span-research.md`, with the corrections in `## Scope and Design` of `plan.2027-01-02T07-15.md`

## Context

The reader of the UX write boundary derives write targets from a command text. The correction of #1381 made it read the word `"$(cat <<'WORD' ... WORD )"` (the span) more exactly. One side effect is a lost refusal: a span inside an option name of `cp`, `mv`, or `sed` now gives no record (finding F7). A second finding, F8, is that a counted span removes the exact targets of the literal operands beside it. This item corrects both, and makes four smaller corrections of the same epic with them.

Terms used below:

| Term | Meaning |
| --- | --- |
| SPAN(x) | the span with the body x |
| STORE | a path under the approval receipt store |
| PATH | a governed path |
| SIBLING | another worktree of the repository |
| Old reader | the reader set of commit 4e067b323f3284ad7cd7f720ebba74cb9d900e29, before #1381 |
| COMMAND, STRUCTURE, SCAN | `ux-write-boundary-command.ps1`, `ux-write-boundary-command-structure.ps1`, `ux-write-boundary-command-scan.ps1` |
| WORDS | `ux-write-boundary-command-words.ps1` (new) |
| ENTRY | `enforce-ux-write-boundary.ps1`, one Claude text and one Codex text |

COMMAND, STRUCTURE, SCAN, and WORDS have four byte-identical copies: `.claude/hooks`, `.codex/hooks`, and the bundle copy of each. Each ENTRY text has one bundle copy.

## Repro & Evidence

    cp a b -SPAN(r)tSTORE
    sed -SPAN(n)i s/a/b/ PATH

- Expected: both are refused, as before #1381.
- Observed on the integration branch: no record and no refusal. The STORE form is not refused with or without an active run.
- Source: findings F7 and F8 in `.dev/active/1381-ux-boundary-heredoc-operand/code-review.2027-01-02T09-52.md`.

## Decision MS-10

MS-10 is a decision of the main session. It is not an owner directive.

1. Split the reader files first, before logic is added.
2. Do not grow the command model: no new command and no new option is modelled.
3. Lose no refusal and no STORE path against the old reader, with no excepted class.
4. Keep ordinary commits admitted.

## Scope & Non-Goals

In scope: the split, F7, F8, the file-tool rule of the UX agent write-scope hook, the implementation handoff writer, the two document corrections, and the CI findings of pull request #1384.

Out of scope:

- F2, F5, and F3 beyond the one named function that replaces the joined routing statement.
- Every command that the model does not hold.
- The files that belong to sibling item #1386. This item does not edit `ux-write-boundary-policy.ps1` in any copy, the Codex routing attestation hook, the `ux-design` and `ux-orchestrate` skills, or `docs/ux-gated-workflow.md` outside the UX-12 (Penpot) bullet of `## Limits`.
- A pull request. None is opened for this child; the branch merges into the integration branch, and pull request #1384 delivers the result to `main`.

## Root Cause Analysis

- **F7.** STRUCTURE writes a span as `$` characters. The option patterns of `cp`, `mv`, and `sed` accept letters only, so the token is not recognized as a target-directory, in-place, or script option. `Test-UxWriteBoundaryCommandSpanOperand` skips option tokens and returns false. The old reader wrote the span as the letter `x`, which the patterns accept.
- **F8.** `Get-UxWriteBoundaryCommandBlindTarget` returns an empty target list. The remaining record is decided against the session root, so a literal operand in a SIBLING that has its own run is not refused.
- **Write-scope rule U3.** It compares case-sensitively and does not permit trailing dots. Rule U4 of the same hook ignores both.
- **Handoff writer.** `ConvertTo-UxHandoffBlock` reads the first rendered line of a list item. An empty list or object renders no line, so the read fails with an exception.

## Proposed Fix

### D1. Split (AC-1)

- WORDS takes the `$script:UxWriteBoundaryCommand*` tables and the functions `Get-UxWriteBoundaryCommandLeaf`, `Resolve-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandOperand`, `Get-UxWriteBoundaryCommandUncoveredForm`, and `Read-UxWriteBoundaryCommandPrefix`.
- COMMAND keeps `Get-UxWriteBoundaryCommandBlindTarget` and `Get-UxWriteBoundaryCommandTarget`.
- ENTRY loads WORDS directly before COMMAND through the same dependency guard, on both runtimes.
- Text is moved, not changed. The split is a commit of its own. The bound of the parity test (below 500 lines) applies to WORDS and is not raised.
- Every list that names the sibling files names WORDS: both `pack-manifests/core.json` files, the parity and contract suites, the Codex-only install test, and the execution-environment brief.

### D2. F7 (AC-2)

`Test-UxWriteBoundaryCommandSpanOperand` gets two rules, written inline because the purity test of STRUCTURE permits one called function only.

1. **Name rule, `cp`, `mv`, and `sed`.** Each token before `--` that starts with `-` counts when a span stands in its name part. The name part of a long option ends at `=`. The name part of a short cluster ends at its first value letter: `S` or `t` for `cp` and `mv`; `e`, `f`, `l`, or `i` for `sed`. The value of a value option is not skipped.
2. **Old-form rule, `sed` only.** Each span is read as fifteen letters `x`, also after `--`. The command counts when more tokens then match the in-place or the script-option patterns than before. The old reader refused forms such as `-eSPANi` in this way, and MS-10 permits no lost refusal.
3. **Order for `sed`.** The name rule and the in-place part of rule 2 stand before the early return for a command without an in-place option. The script-option part stands after it.

Admitted as before: `sed -n SPAN FILE`, `sed -e SPAN FILE`, `sed -eSPAN FILE`, `grep SPAN FILE`, a commit, and a pull request body.

### D3. F8 (AC-7)

AC-7 is decided: F8 is corrected in this item. The change is one or two statements in the same function, and AC-3 would otherwise need an exception, which MS-10 does not permit.

- With `-ExactText`, `Get-UxWriteBoundaryCommandBlindTarget` returns every target of the exact read that it already makes, including targets that hold the placeholder.
- Callers that pass no `-ExactText` or read only `.Word` do not change.
- The joined routing statement becomes the function `Get-UxWriteBoundaryCommandHiddenResult`, in the same step and not in the split.
- A refusal can now start with the code of an exact target in place of `UX_BOUNDARY_TARGET_NOT_DERIVABLE`.
- `gives a record and no target for <Form>` asserts a target count of 0. Rows whose exact read gives targets move to `gives a record and the exact targets for <Form>`. No row is removed.

### D4. Write-scope rule U3 (AC-5)

- Patterns, compared with `IgnoreCase` and `CultureInvariant`: `/\.dev\.*/ux\.*/[^/]+/approvals\.*/` and `/artifacts\.*/orchestration\.*/ux-state\.json\.*$`.
- Not matched: `approvals-notes.md`, a folder `myapprovals`, and `ux-state.json.md`.
- The receipt-store comparison of this hook does not change. The help text states that.

### D5. Handoff writer (AC-6)

`Get-UxHandoffInputDefect` in `UxHandoffDocument.psm1` finds an empty list or object that is a list item at any depth of a required member. The command then prints `UX_HANDOFF_REFUSED: HANDOFF_INPUT_INCOMPLETE: <detail>`, ends with exit code 1, and writes nothing. An object with one filled member and an empty list stays valid.

### D6. Documents (AC-8)

- The Penpot bullet of `## Limits` states first what was verified live on 2027-01-01 (scoped read, create, property change, SVG export), and then that the interrupted write is open. The texts `unverified pending owner sign-in` and `interrupted write was not exercised live` stay.
- The #1330 spec states that #1327 is merged. Sentences with the same stale status for #1328 are corrected with it. Its acceptance criteria do not change.

### D7. CI findings (AC-9)

- Input known now: CI run 53295636367 of pull request #1384 at 6d4355ccad512488bfb8745d783ce4eb06350b5b finished with 36 checks passed, 0 failed, and 6 skipped, Windows jobs included. That run shows no failure to correct.
- The result applies to that commit only. A later run of #1384 that shows a failure is handled as AC-9 states.

## Verification of AC-3

### Comparison states

Sibling item #1386 merges into the integration branch first. It removes one refusal on purpose: a target that cannot be derived is no longer refused when all four gates (G1 to G4) are approved and current. The receipt store stays refused in every state. The final comparison is made on a tree that contains #1386 and covers these states:

| State | Texts compared | Pass condition |
| --- | --- | --- |
| No run | all | no lost refusal, no lost STORE path |
| A run whose gates are not all approved | all | no lost refusal, no lost STORE path |
| A run with all four gates approved | STORE paths only | no lost STORE path |

- The third state is limited to STORE paths because every other difference there can come from #1386. This is a limit of the compared state, not an excepted class of texts: each generated text is compared in the first two states.
- The second state is made with a run in the session root and with a run only in SIBLING. Every state is read from both working directories.

### Method

- The hook decision is compared, not the parser record, for both runtimes. One process loads one reader. No generated command is executed.
- The old set is ENTRY and every reader file of the commit that AC-3 names, checked by hash against that commit. An old library is used only where it differs from the worktree and ENTRY loads it.
- The generator uses seed 1385 and 15000 texts. It covers the modelled commands, redirections, spans in every token position, option-like values, operands under STORE, PATH, and SIBLING, and the ordinary texts of AC-4.
- **Control:** the reader of the split commit must lose refusals in the F7 class and in the F8 class. If it does not, the generator does not cover the defect and the result is not valid.
- A lost refusal or a lost STORE path returns the work to D2 or D3, and the comparison runs again. It also runs again after a later change to a reader file or ENTRY.

### Record

`evidence/other/reader-comparison.<timestamp>.md` states the generator, the seed, the number of texts, the commit of each reader, the counts of each state, the control results, and the lost refusals and lost STORE paths. It also states the price of the change in two parts.

1. **Newly refused forms.** Each form that the old reader admits and the new reader refuses is listed with its reason. No ordinary text of AC-4 may be in this list. Forms expected from the design, to be confirmed by the run:

   | Form | Reason |
   | --- | --- |
   | `sed -SPAN(n) s/a/b/ FILE`, read-only | the option name cannot be read and can hold the in-place option |
   | `cp -SPAN(v) a b` and the `mv` form | the option name cannot be read and can hold a target directory |

2. **Refusal rate.** The count of #1381 is repeated with the old reader and the new reader on the same population of recorded commands. The model is `.dev/active/1381-ux-boundary-heredoc-operand/evidence/other/refusal-rate.2027-01-02T07-28.md`.
   - Stated: the population limit, the commands read, refused by the old reader, refused by the new reader, newly refused by cause and command class, no longer refused, and newly refused `git commit` commands.
   - Reference value of #1381: the reader of #1381 refused 2561 and the old reader 2550 of 21226 commands. A new population is not directly comparable with it; the conclusion compares readers on one population only.
   - The record holds counts and command shapes only, and no transcript text. Hashes and scripts stay in the scratch directory and are deleted after the record. The #1381 scripts were deleted, so the measurement script is written again.

## Assumptions, Constraints, Dependencies

- #1386 merges first. This branch takes the integration branch in before the final comparison and the final QA loop.
- AC-2 is read together with #1386: a PATH form that cannot be derived is refused while a run is active and its gates are not all approved. The STORE form is refused in every state.
- Hook files are changed in all copies in the same step. Generated files are written by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; the Codex bundle copy of the execution-environment brief is copied by hand. No coverage exclusion is added.

## Test Strategy

- Failing tests come first for F7, F8, U3, and the handoff writer, with a fail-before record for each.
- **F7:** position rows in the structure suite, counted and not counted; decision rows on both runtimes for PATH during a run and for STORE with and without a run.
- **F8:** `denies a literal operand in a sibling worktree beside a span` on both runtimes, and the exact-target rows of the PlainForms suite.
- **AC-4:** admitted rows on both runtimes, before and after the change.
- **AC-5:** synthetic Windows and POSIX rows for changed case, trailing dots, and both, with negative rows.
- **AC-6:** defect text, refusal decision, exit code, and zero write calls, for an empty list, an empty object, and a nested case.
- **AC-1:** the existing suites pass after the split with changes to load lines, file lists, and the checks that now include WORDS only.
- Fixtures are in memory and labeled. No test uses a temporary file, and no approval receipt is created or read.

## Acceptance Criteria

- [ ] AC-1: The reader files are split by responsibility before logic is added. Each part keeps its four byte-identical copies, is loaded by the hooks on both runtimes, is listed in the manifests and parity checks that list its siblings, and stays within the line bound of its parity test without raising that bound. The split alone changes no result.
- [ ] AC-2: A `cp`, `mv`, or `sed` command with a span in an option name is unreadable and goes through rules Q and S. It is refused with a governed path while a run is active, and with a path under the approval receipt store with and without a run, on both runtimes. Failing tests come first.
- [ ] AC-3: Over generated texts, the hook decision of the new reader is compared with the decision of the reader before #1381 (commit 4e067b323f3284ad7cd7f720ebba74cb9d900e29). No refusal is lost and no approval-store path is lost, with no excepted class. The record states the generator, the seed, the number of texts, and the result. If F8 is not corrected, its texts are the one difference that AC-7 names.
- [ ] AC-4: Ordinary commands stay admitted: a commit with a here-document message and a Co-Authored-By line, a pull request body, and a read-only command with a span.
- [ ] AC-5: The file-tool rule of the UX agent write-scope hook recognizes an approval path and the run-state file without regard to letter case and trailing dots, in the same way as the command rule of that hook. Tests use synthetic Windows and POSIX path forms.
- [ ] AC-6: The implementation handoff writer refuses a list that holds an empty list or an empty object with its named refusal line and exit code. It no longer ends with an exception, and it writes nothing.
- [ ] AC-7: Finding F8 of #1381 (a counted span removes the exact targets of literal operands beside it, so a removal in a sibling worktree with its own run is not refused) is corrected if the change is small and in the same function. Otherwise it is recorded as a follow-up with the reason.
- [ ] AC-8: `docs/ux-gated-workflow.md` states what was verified live in the Penpot scenario and what is open, and the #1330 spec states that #1327 is merged. No acceptance criterion is changed.
- [ ] AC-9: Failures that the CI run of pull request #1384 shows, Windows jobs included, are corrected, or their cause outside this change is recorded.

## Risks & Mitigations

- **The split hides a behavior change.** The split has its own commit and a passing record before logic is added.
- **More commands are refused during a run.** The record lists the newly refused forms and the refusal rate; AC-4 rows guard ordinary commands.
- **Differences caused by #1386 are read as losses of this item, or the reverse.** The comparison states separate them.
- **A copy is stale.** The parity suites and the generator with `-Check` run after the last edit of each step.
