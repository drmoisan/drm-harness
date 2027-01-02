# hook-reader-joins-lines-after-escaped-backslash (Remediation Plan, Cycle 2)

- **Issue:** #1367
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Work Mode:** full-bug
- **Remediation mode:** design
- **Input:** `remediation-inputs.2027-01-02T03-11.md` (finding F3) and the open work on F1 and F2
- **Requirements source:** `spec.md` in this folder, version 0.6
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

`FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`. `BS`, `LF`, `/int`, and `/plain` have the meaning that `spec.md` gives them. "The reader" is `hook-command-payload.ps1`. "The older join" is today's join of R3. "The first plan" is `plan.2027-01-01T17-01.md`. "The closed plan" is `remediation-plan.2027-01-02T01-37.md`; this plan takes over its open tasks P1-T4 to P2-T6. Both files stay unchanged. "The stop record" is `FEATURE/evidence/other/safety-stop-direct.2027-01-02T03-12.md`.

Tool routes, command-text restrictions, and the batch budget are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Scope

- Scope and comparison use the merge base of `origin/main` and `HEAD`.
- Production change, in four copies of each file. No other production file changes.
  - The reader: `ConvertTo-CommandLineNormalizedText` with its help, `Add-CommandLinePosixRecord`, and `Read-CommandLineInvocationSegment`.
  - `enforce-orchestration-preimplementation-gate-classify.ps1` ("the classify helper"): `Get-OrchestrationGateWrappedPatternIndex`.
  - `test-execution-command-form.ps1` ("the command-form helper"): `Get-TestExecutionCommandRecord` and `Read-TestExecutionPowerShellRecord`.
- The F1 correction and its two test files, `enforce-epic-merge-gate-direct.MainPush.Tests.ps1` and `enforce-epic-merge-gate-direct-main-push.Tests.ps1`, stay as committed.
- **Not writable:** the five files that `spec.md` lists under Existing test files, and every other test file of `main`. If a row of `main` fails, execution stops and reports it.
- No settings, registration, manifest, skill, rule, `CLAUDE.md`, or `AGENTS.md` file changes.
- Governed command text stays in test files and in script files under `SCRATCH`. A live hook refuses it in a command line. A refused step is reported and is not retried in another way.
- **Pester selection** of the task check after the production edit and of the phase gate: the Pester selection under `## Scope Decisions` of the first plan, which covers every consumer of the reader, the two files of the F1 correction, and every other `*.Tests.ps1` under `tests/scripts/` whose text names the classify helper, the command-form helper, or a function that changes in them. `EpicMergeGateDirectPlanner.Observation.Tests.ps1` is added when a later merge of main brings it.
- **pytest selection:** the five push-down contract files that the first plan names under `## Scope Decisions`.

## Design

- The condition that selects the older join becomes true also when the raw text contains `#`. It is a plain substring test, like the one for `<<`.
- The branch for a word-start `#` is removed. Two branches remain: the older join, and the token replacement with R1, R2, and R1 after an unclosed quote, which does not change.
- The help states R1 to R3 as in version 0.6. The reader has 499 lines and may have at most 500.
- **Carried state.** When the older join applies to a text, it also applies to every nested payload and substitution body taken from it, for each of the three triggers: `<<`, `#`, and a backslash directly before CRLF.
  - The trigger test is defined once, in the reader, and runs on the raw text before the first normalization, because the older join removes a CRLF trigger.
  - `ConvertTo-CommandLineNormalizedText` gets an optional switch `-OlderJoin` that selects the older join. `Read-CommandLineInvocationSegment` gets the same optional switch. It stores the switch value or the result of the trigger test in the reader context, and `Add-CommandLinePosixRecord` passes the stored value to the normalizer.
  - A payload can meet a trigger that only its assembled parts form. `Add-CommandLinePosixRecord` therefore gives its children a shallow copy of the context whose value is also true when its own `Text` meets the trigger test. The copy shares the record list, and a sibling payload is not affected.
  - `Get-OrchestrationGateWrappedPatternIndex` follows the same rule: each queued text carries its own value, which is that of its parent or the trigger test on the text, and both normalizer calls use it.
  - `Get-TestExecutionCommandRecord` and `Read-TestExecutionPowerShellRecord` get the same optional switch. The value is the switch or the trigger test on their text; it is passed to the reader, to the reader context, and to the recursion over `ReRead`.
  - Calls without the switch behave as before for a text on its own. No existing caller needs an edit.
- **Why no denial is lost for a text with `#`.** With the carried state, the normalized text and the records of the text and of all its nested payloads equal those of the merge base, and G1 to G4 only add denials. The output holds no backslash before LF or CRLF, so a second application changes nothing. This does not cover a gate that reads one segment again on its own; the next table states the result for each.

### Callers that read a part of a text again

The findings are static. P1-T5 measures the rows that carry no state.

| Caller | Result |
|---|---|
| `Add-CommandLineWrapperExpansion` and the PowerShell adapter `hook-command-payload-powershell.ps1` | They pass on the same context, so the state arrives without an edit |
| `Get-OrchestrationGateWrappedPatternIndex` | Can lose an index, for example in the text of `GC-14`. State carried |
| `Get-TestExecutionCommandRecord`, `ReRead` texts | Can lose a runner that runs after a comment, for example in the text of `GC-15`. State of the whole command text carried. A trigger that only an assembled payload forms is not passed to a `ReRead` text of that payload; P1-T5 compares such texts |
| `Get-OrchestrationCommandTarget`, `Get-BlockedStructuralGitMatch` in both `validate-bash.ps1` | They read one segment of the raw text again. A command that the older join hides is its own segment there and is read. Only a payload without a governed command can give another result. No edit; compared in P1-T5 |
| `Test-OrchestrationGatePosixTextModelled` | A raw text with a backslash before a break is not modelled, so no payload of it is admitted. In the remaining case both readings give one result. No edit |
| `Get-TestExecutionCodeRunner`, `Get-TestExecutionHiddenWrapperMatch`, `enforce-docs-complete-gate-target.ps1`, the G1 and G2 readings | They read literals without a break, whole texts, or readings that only add denials. No edit |
| Every other consumer | Passes the whole text to the reader once. No edit |

### Existing rows that assert text with `#`

All tests were searched for a backslash before a line break and for the reader and its consumers.

| File | Rows | Disposition |
|---|---|---|
| `hook-command-payload.LineContinuation.Tests.ps1` (branch) | `LC-08`, odd runs | Unchanged values, which equal the older join. The title names the older join |
| Same file | `LC-09`, even runs | Value and title change: every run is joined |
| Same file | `LC-10`, hash inside a word, one to four backslashes in a closed single-quoted span | Value and title change: every run is joined |
| Same file | `LC-19` to `LC-21` | Unchanged: already the older join |
| Same file | `LC-14`, idempotency | Follows the changed rows |
| `hook-command-consumers.Issue1367.Tests.ps1` (branch) | `GC-06` with a comment | Unchanged: the older join joins the continuation |
| `enforce-epic-merge-gate-direct.MainPush.Tests.ps1` and `enforce-epic-merge-gate-direct-main-push.Tests.ps1` (branch) | `DP-01`, runs after a comment (texts 6 and 9 of the closed plan) | Unchanged: the push keeps its destination or `--all` after the join, so the first evaluation denies with stage X, as at the merge base |
| `enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, `enforce-pr-author-skill.MultipleCommand.Tests.ps1` (branch) | `DM-01` to `DM-03`, `PA-01` to `PA-03` | Unchanged: no `#` |
| `enforce-epic-merge-gate.MultipleMerge.Tests.ps1`, `enforce-epic-merge-gate-multiple-merge.Tests.ps1` (branch) | `MM-05` and `MM-06` with a comment | Unchanged: no line break in these texts |
| `enforce-docs-complete-gate-compound.Tests.ps1`, `enforce-docs-complete-gate-target.Tests.ps1` (main) | Rows with a comment and a continuation | Unchanged: the reader output equals that of `main` |
| Other tests of `main` with a run before a break | `hook-command-payload.Tests.ps1`, `hook-command-invocation.Issue824.Tests.ps1`, `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | Unchanged: no `#`, and the rules for such text stay as they are |

No row of `main` can contradict this rule, because the reader output for a text with `#` is that of `main`.

### Test identifiers

Each `It` title starts with its ID, and each row runs for the Claude and the Codex copy. Every line break is an escape sequence. Expected reader values are composed as in `LC-19`: no reader call and no regular expression computes them.

| ID | Content |
|---|---|
| `LC-22` | The older join for one to four backslashes before LF in the contexts below |
| `LC-23` | The reader reports one record for `echo a # c BS BS LF git status`, and two records for `echo a BS BS LF git status` |
| `LC-24` | CRLF without a preceding backslash does not select the older join: `echo x CRLF echo a BS BS LF b` is unchanged, and `echo x CRLF echo a BS LF b` loses only the backslash and the LF |
| `LC-25` | The payload of `sh -c 'echo a BS×n'"LF git status"` beside each trigger, with n from one to four, gives one payload record, whose `RawText` holds n-1 backslashes and a space in place of the break. The same for a substitution body, in `echo "$(sh -c 'echo a BS BS''LF git status')"` beside each trigger |
| `LC-26` | The first payload with two backslashes and no trigger gives two payload records, `echo` and `git` |
| `LC-27` | A trigger that only the payload forms reaches the next level: `sh -c "sh -c 'echo a BS BS BS BS'\"LF git status\"LF echo x "'BS'"CRLF b"` gives one record at depth 2, whose `RawText` is `echo a BS`, a space, and `git status` |
| `GC-14` | `Get-OrchestrationGateWrappedPatternIndex`, with the stage-1 patterns of the gate, returns 2 for `sh -c 'npm run BS BS'"LF lint"` beside each trigger |
| `GC-15` | `Get-RunnerName` returns `pytest` for `nice sh -c 'env --foo x BS BS'"LF echo pytest"` beside each trigger |
| `DM-04` | Both texts of the stop record are denied by the leg and by the full gate with the direct prefix. Text 1 has its session on `main`, text 2 on `/int` |
| `DM-05` | The text L1 of `spec.md` is denied by the leg and by the full gate with the direct prefix. Its session is on `main` |

In `LC-25` to `GC-15`, the run stands directly before the closing single quote, a blank stands before the run, and the quoted part after it begins with LF. The blanks between the letters BS and around LF and CRLF are notation only. The triggers are an extra first line `echo '#'`, an extra first line `echo '<<'`, and an extra last line `echo a BS CRLF b`. The last one must not stand first, because its join would hide the command word of the next line.

Contexts of `LC-22`, where the vertical bar marks the place of the run:

1. `echo a # c|echo b`, a comment without an apostrophe. `LC-08` and `LC-09` hold the comment with an apostrophe.
2. `echo \# a|b`, an escaped hash.
3. `echo $# a|b`, a hash after `$`.
4. `echo 'x#y' a|b` and `echo "x#y" a|b`, a hash in a closed quoted span before the run.
5. `echo 'x#y|b'`, a run in the single-quoted span that holds the hash.
6. `echo "x#y|b"`, the same in double quotes.
7. `echo a|b # c`, a hash after the run.
8. `sh -c 'echo a # c|echo b'` and the same payload in double quotes.
9. `echo {} |b # c`, where the output quotes the placeholder.

### Phase 0 — Baseline Capture

- [ ] [P0-T1] Record the static baseline in `FEATURE/evidence/remediation-baseline/powershell-static.<timestamp>.md`
  - Run the formatter and the analyzer directly on every PowerShell file of `## Write Set`, without writing. Record each hash and line count.
  - Run no test suite. Cite `FEATURE/evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md` and `FEATURE/evidence/baseline/changed-file-coverage.2027-01-01T22-25.md` as the Phase 0 baseline of this orchestration. Copy from the first file the line coverage of the `.claude/hooks/` and `.codex/hooks/` copies of the classify helper and the command-form helper, which the second file does not hold.
  - Acceptance: the artifact holds the formatter and analyzer results, one shared hash for each of the three production files, every line count, both citations, and the four added coverage figures.

### Phase 1 — Regression Rows, Correction, and Comparison

- [ ] [P1-T1] [expect-fail] Change the reader rows in `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`
  - Change `LC-09` and `LC-10` as the table above states, add `LC-22` to `LC-27`, and include `LC-22` and `LC-24` in the rows of `LC-14`. `LC-24` and `LC-26` pass before and after the change. Update the file help and the comments that describe the fallback.
  - Acceptance: every ID has all its rows, and the file has at most 500 lines, no formatter change, and no analyzer finding.
- [ ] [P1-T2] [expect-fail] Add the gate rows `DM-04`, `DM-05`, `GC-14`, and `GC-15` to two branch test files in `tests/scripts/claude-hooks/`
  - `DM-04` and `DM-05` go into `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, with the seams and mocks of the file and with one leg row and one full-gate row for each text. Copy the texts from the stop record and from `spec.md` character by character.
  - `GC-14` and `GC-15` go into the preimplementation and test-execution blocks of `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`. Read the stage-1 patterns as `enforce-orchestration-preimplementation-gate-classify.Tests.ps1` does. Update the help of both files.
  - Acceptance: for each runtime, four `DM-04` rows, two `DM-05` rows, and three rows each of `GC-14` and `GC-15`; each file has at most 500 lines, no formatter change, and no analyzer finding.
- [ ] [P1-T3] [expect-fail] Record the failing run in `FEATURE/evidence/regression-testing/fail-before-hash-rule.<timestamp>.md`
  - Run the three files of P1-T1 and P1-T2 before any production change. Record the non-zero launcher exit code and the same value as `ExpectedExitCode:`. List the failing titles of each runtime.
  - With a script under `SCRATCH`, run the texts of `LC-09`, `LC-10`, `LC-22`, `LC-25`, `LC-27`, `GC-14`, `GC-15`, `DM-04`, and `DM-05` against the hook files of the merge base of `origin/main` and `HEAD`. Record that each result equals the expected value of its row and that the `DM-04` and `DM-05` texts are denied.
  - Acceptance: in both runtimes, the failing rows are exactly these: every `LC-09` and `LC-10` row, every `LC-22` and `LC-25` row with two or four backslashes, the `LC-22` rows of context 5 with one or three, the one-record row of `LC-23`, and every `LC-27`, `GC-14`, `GC-15`, `DM-04`, and `DM-05` row. Every other row passes, and the merge base results are as stated. Any other result stops execution and is reported.
- [ ] [P1-T4] Apply the `#` rule and the carried state in `.claude/hooks/hook-command-payload.ps1`, `.claude/hooks/enforce-orchestration-preimplementation-gate-classify.ps1`, `.claude/hooks/test-execution-command-form.ps1`, and their copies
  - Edit as `## Design` states, format, and copy each file byte for byte to its other three paths in `## Write Set`. If the reader would exceed its limit, shorten its comments and add no file.
  - Acceptance: the four copies of each file have one hash; the reader and the classify helper have at most 500 lines and the command-form helper fewer than 700; the help of the reader states R1 to R3 with the nested-text rule, and its branch for a word-start `#` is absent; there is no analyzer finding; every row of the three test files passes; and the task check over both selections has zero failures, with no test of `main` changed.
- [ ] [P1-T5] Repeat the whole comparison of AC-21 and record `FEATURE/evidence/other/decision-comparison.<timestamp>.md`
  - **Sides.** The changed side is the set of hook folders in the worktree after P1-T4, identified by the hashes of the seven files that this item changes. The unfixed side is a copy in which these seven files come from the merge base of `origin/main` and `HEAD`.
  - **Gates.** Both runtimes, for every row of both tables of `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md`, every gate of the further pair set that its section 2 describes, and, where they are not among these, `Get-OrchestrationGateWrappedPatternIndex`, the runner names of the test-execution gate, `Get-OrchestrationCommandTarget`, and `Get-BlockedPatternMatch` of `validate-bash.ps1`. The direct leg is compared by the leg and by the full merge gate. The reader changed after every earlier run, so every comparison is repeated, and no earlier count is cited as a result.
  - **State of the direct leg.** As in `DP-01`, with session roots on `main`, on `/plain`, and on `/int`. Define the replacements for the worktree listing, the session root, and the checkpoint readers after the hook is loaded, in the scope in which the leg resolves them.
  - **Positive controls, direct leg.** Before any comparison, on both sides, in both runtimes, and for each session root, both texts of `DP-04` must be denied by the leg and by the full gate with the direct prefix, and the replaced listing must have been called. `git -C /plain merge x` alone must be admitted.
  - **Positive controls, other gates.** For each function and runtime, on both sides and in the state of that comparison: one governed text for which the function returns its strict value or the gate denies with its own reason, and one text that the gate admits or for which the function returns its other value. For a function that returns a number, a path, an operand, or an index, the strict value is the value that its control text holds. A thrown error is not a control. Record both texts and their results.
  - The harness exits with a non-zero code and compares nothing if one control fails.
  - **Texts of every gate.**
    - The sets and seeds that the stop record names, and the wrapper and specification sets of the earlier comparison, with at least 5000 seeded texts for each function and runtime and runs of one to four backslashes before LF and CRLF.
    - Comment set: each governed and each admissible single command of the gate, before and after a comment that ends in one to four backslashes, in ordered pairs, and in triples with a comment after the first and the second command. Each text is also placed in a single-quoted `sh -c` payload. Comments with an apostrophe and with a closed quoted part are included.
    - Assembled-payload set: each governed and each admissible single command of the gate beside a shell payload built from two adjacent quoted parts, with a run of one to four backslashes at the end of the first part and the break at the start of the second. The second part holds words that could cause a denial. The payload stands under `sh -c`, `nice sh -c`, `pwsh -Command`, and in a substitution body. Each text is built with a comment that ends in one to four backslashes before the command, with each other trigger, with a trigger that only the payload forms, and without a trigger.
  - **Texts of the direct leg, in addition.**
    - Both texts of the stop record and L1, denied on both sides. Probes 1 to 12 of Appendix B of `FEATURE/policy-audit.2027-01-02T01-37.md`: on the unfixed side as the audit records, and on the changed side all twelve denied.
    - Every ordered pair of the single commands below, with each of the 12 separators of G1 and with an even run at the end of a comment, after an option value, and after a redirection target. Single commands: pushes to main from `/int` and `/plain` in the forms `main`, `HEAD:main`, `--all`, and `--mirror`; a push of a branch other than main from each; and merges and pulls in `/int`, in `/plain`, and with an unreadable target, including an allowlisted source and a commit id.
    - Seeds 1367, 1368, and 1369 with 5000 texts each.
  - **Equal reader output.** For every compared text that holds `#`, record that the normalized text and the full record list of `Read-CommandLineInvocationSegment` are equal on both sides, with the count for each set. For the two functions that carry the state themselves, also record equal results. An unequal output fails the task, and so does a lost denial in such a text, unless the next item admits it for a function that reads one segment again.
  - **Lost denials.** List every text that changes from denied to allowed by kind, with its text, its count, and the reason why the denial was incorrect, by the definition that `spec.md` states for AC-21 under Boundaries and invariants.
    - Evaluate each command that a shell runs in such a text alone, in the same state and in its written form: the whole `if` block, loop, negated command, pipeline, or split word, without a comment.
    - A text is admissible as a loss only if its gate admits every such form alone on the unfixed side. Each form is its own kind and is named as a follow-up. Seed the forms: each governed command of the gate in an `if` block, in a loop, after `!`, in a pipeline, and with a split word, after an admissible command whose even run joins words that cause a denial.
    - State the kind in which a worktree-removal gate loses a denial because the join added the words of the next line as a further target path. Preflight counted 24 such pair texts for the epic gate and 24 for the parallel gate; the earlier artifact does not list them.
  - **Newly denied texts.** List every text that changes from allowed to denied by kind, with its count, one example, and the command or rule that causes the denial. Name separately each text in which every command alone is admitted, with the G rule or the plain-break decision that explains it.
  - **Stop condition.** If a text whose governed command runs loses its denial, by that definition, stop, write `FEATURE/evidence/other/safety-stop-comparison.<timestamp>.md`, and report. No text is removed from a set for this reason, and no form is added to the definition.
  - **Limits.** Probes call decision functions only, with an empty `PATH`, and start no governed command, `git`, or `gh`. At most two processes run at a time, each under `nice -n 15`. Scripts and probe texts are files under `SCRATCH`; the earlier harness there may be reused after its controls pass.
  - **Replacement.** The artifact states that it replaces `decision-comparison.2027-01-01T23-55.md` in full. The earlier file stays unchanged.
  - Acceptance: every control passed, normalized text and records are equal for every text with `#`, every set has counts for each function and runtime, every lost and every newly denied text belongs to a kind with a reason, and the stop condition did not occur. A later change of a production file repeats this task.
- [ ] [P1-T6] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.R2-P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, then both selections. Restart after a failure or a rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

### Phase 2 — Final QA and Handoff

- [ ] [P2-T1] Run the final format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Run `Invoke-Formatter` and `Invoke-ScriptAnalyzer` directly on each PowerShell file in `## Write Set` and on the files of the F1 correction, in addition to the repository-wide steps.
  - Acceptance: the hash of each file is equal before and after formatting, and the analyzer reports zero findings. A rewrite or a finding restarts Phase 2 here.
- [ ] [P2-T2] Run the full Pester suite with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md`
  - Use the launcher `pester` suite with `-DurationLimitMinutes 90`. Exit 75 is a queue timeout: record it and run again.
  - Record the pass and fail counts, the repository and per-file line coverage, and the `### Runtime Tiers` evidence fields.
  - Acceptance: zero failures. A failure is fixed and Phase 2 restarts at P2-T1; a fix in a production file first repeats P1-T5 and P1-T6.
- [ ] [P2-T3] Verify the coverage of the changed files and record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read `artifacts/pester/powershell-coverage.xml` of the P2-T2 run. State the baseline, the new figure, and the changed-line coverage for 13 measured copies, with the changed lines taken from the merge base: the nine that the first plan covers, and the `.claude/hooks/` and `.codex/hooks/` copies of the classify helper and the command-form helper.
  - Acceptance: each copy has at least 85% line coverage, no local figure is below its baseline, and every changed executable line is covered. The CI to CI comparison of AC-18 is recorded as pending.
- [ ] [P2-T4] Verify the copies and the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - Compare the copies of each of the seven changed hook files with `cmp`, as AC-17 states. List the changes since the merge base of `origin/main` and `HEAD`, and the uncommitted and untracked files.
  - Acceptance: every `cmp` exits 0, the line limits of AC-17 hold, and outside `FEATURE/` and `.claude/agent-memory/` the list equals the `## Write Set` of the first plan plus the two test files of the F1 correction and the eight copies of the classify helper and the command-form helper. No not-writable file is in the list.
- [ ] [P2-T5] Check off the proven criteria in `FEATURE/spec.md`
  - Acceptance: every open criterion except AC-18 and AC-20 is checked only with passing evidence on disk from this cycle, or, for AC-37, from the recorded failing runs. AC-18 and AC-20 stay open and are reported as pending CI.
- [ ] [P2-T6] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base. Include the `Superseded statements` and `Multi-runtime edge values` rows. Record selector names only.
  - State for F1, F2, and F3 how each required result of both remediation inputs files is met.
  - Acceptance: every item has a PASS or N/A row. A FAIL is fixed, the QA loop is run again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

The rows cover the rule that version 0.6 changes and the criteria that are open in this cycle.

- R-001 | AC-5, AC-39, R3: a hash at a word start gives today's output for odd and even runs | P1-T1, P1-T4 | TEST: LC-08, LC-09
- R-002 | AC-39, R3: a hash inside a word, in single or double quotes, after an escape, or after the run gives today's output | P1-T1, P1-T4 | TEST: LC-10, LC-22
- R-003 | AC-39, R3: a comment with and without an apostrophe gives today's output | P1-T1, P1-T4 | TEST: LC-08, LC-09, LC-22
- R-004 | AC-39, R3: a hash in a shell payload gives today's output | P1-T1, P1-T4 | TEST: LC-22
- R-005 | AC-2, AC-39: the reproduction without a hash is read as two commands, and the same text with a comment as one | P1-T1, P1-T4 | TEST: LC-23, LC-03
- R-006 | AC-39: both stop texts are denied by the leg and by the full gate | P1-T2, P1-T4 | TEST: DM-04
- R-007 | AC-39: the changed rows fail against the code without the rule | P1-T3 | TEST: LC-09, LC-10, LC-22, LC-23, LC-25, LC-27, GC-14, GC-15, DM-04, DM-05
- R-008 | AC-8: the reader is idempotent for the changed rows | P1-T1, P1-T4 | TEST: LC-14
- R-009 | AC-1, AC-3, AC-4, AC-6, AC-9: the rules for other text are unchanged | P1-T4 | TEST: LC-01, LC-02, LC-04, LC-05, LC-06, LC-07, LC-11, LC-12, LC-13, LC-15, LC-17, LC-18
- R-010 | AC-5, R3, R4: text with the heredoc operator or a backslash before CRLF keeps today's output | P1-T4 | TEST: LC-16, LC-19, LC-20, LC-21
- R-011 | AC-7: an apostrophe in a comment or heredoc hides no continued command | P1-T4 | TEST: GC-06
- R-012 | AC-10 to AC-12, AC-14, AC-15: the gate cases and heredoc controls keep their results | P1-T4 | TEST: GC-01, GC-02, GC-03, GC-04, GC-05, GC-07, GC-08, GC-09, GC-10, GC-11, GC-12
- R-013 | AC-22 to AC-30, AC-36: the merge gate rules keep their results, and one plain merge stays admitted | P1-T4 | TEST: MM-01, MM-02, MM-03, MM-04, MM-05, MM-06, MM-07, MM-08, MM-09, GC-13
- R-014 | AC-31, AC-32, AC-38: the direct leg rows keep their results | P1-T4 | TEST: DM-01, DM-02, DM-03, DP-01, DP-02, DP-03, DP-04, A-D1-1
- R-015 | AC-33: the planner fan-in route is unchanged | P1-T4 | TEST: both `enforce-epic-merge-gate-direct-planner.Tests.ps1` files
- R-016 | AC-34, AC-35: the author gate rows keep their results | P1-T4 | TEST: PA-01, PA-02, PA-03
- R-017 | AC-37: the failing runs without the gate rules are recorded | P2-T5 | NO-TEST: the records exist as `fail-before-gate-rules`, `fail-before-direct-rows`, and `fail-before-main-push` evidence
- R-018 | AC-17: the copies are identical, within their limits, and the help states the rules | P1-T4, P2-T4 | TEST: `parse-checks each root and bundled hook and keeps every file within 500 lines`, `test_bundled_claude_payload_contains_all_repo_runtime_contracts`
- R-019 | AC-21: no text whose governed command runs loses its denial, and the normalized text and records are equal for text with a hash | P1-T5 | NO-TEST: a comparison with code that is absent after the change, recorded in `decision-comparison` evidence
- R-020 | AC-16: the full suite passes and no further test of main changes | P2-T2, P2-T4 | NO-TEST: a property of the full run and the branch diff
- R-021 | AC-18: coverage threshold, no drop, and changed-line coverage | P2-T3 | NO-TEST: a measurement of the gate run; the CI comparison is pending
- R-022 | AC-19: no other production or configuration file changes | P2-T4 | NO-TEST: a property of the branch diff
- R-023 | AC-20: required CI checks pass | P2-T5 | NO-TEST: observable only in CI, and owned by the orchestrator
- R-024 | AC-39, R3: a nested payload and a payload in a substitution body follow the older join of the outer text, for each trigger and at the next level | P1-T1, P1-T4 | TEST: LC-25, LC-27
- R-025 | AC-2, R3: without a trigger, a nested payload keeps an even run and its break | P1-T1, P1-T4 | TEST: LC-26
- R-026 | AC-39: the preimplementation classifier and the test-execution records carry the state, for each trigger | P1-T2, P1-T4 | TEST: GC-14, GC-15
- R-027 | AC-39: L1 is denied by the leg and by the full gate | P1-T2, P1-T4 | TEST: DM-05
- PF-001 | AC-5, R4: CRLF without a preceding backslash does not select the older join | P1-T1, P1-T4 | TEST: LC-24

## Write Set

- `.claude/hooks/hook-command-payload.ps1` (modify)
- `.codex/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` (modify)
- `.claude/hooks/enforce-orchestration-preimplementation-gate-classify.ps1` (modify)
- `.codex/hooks/enforce-orchestration-preimplementation-gate-classify.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-classify.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-classify.ps1` (modify)
- `.claude/hooks/test-execution-command-form.ps1` (modify)
- `.codex/hooks/test-execution-command-form.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/test-execution-command-form.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/test-execution-command-form.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` (modify)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could find a branch row that changed without a reason, or a stale sentence about the word-start hash. The row table gives each disposition, and P2-T6 checks superseded statements.
- Coverage: the change removes a branch, so the reader has fewer executable lines and its percentage could fall slightly. The carried state adds lines in two further files, which `GC-14` and `GC-15` cover. P2-T3 compares each copy with its baseline.
- Mirror parity: one of four copies of three files could be missed. P1-T4 compares hashes, the identity and bundle contract tests run in P1-T4 and P1-T6, and P2-T4 runs `cmp`. No fact in the execution-environment brief changes, so no brief update is needed.
- File size: the reader has one spare line. The preflight trial with the carried state had 497 lines, and the further switch needs some of the rest. P1-T4 and the contract test check the limit.
- Test isolation: the new rows use the mocks of their files, and the leak scan runs in P1-T6. The parallel gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix. Jest is not used.
- CI-only behavior: line endings or Windows paths could alter a row. Every break is an escape sequence, paths are text only, and AC-20 stays open until the Windows and Linux jobs pass.
- Evidence: a harness could report a gate that it does not reach, or miss a hidden command because no text has that form. P1-T5 stops on a failing control, its comment set holds each governed command behind comments with one to four backslashes, and it compares the normalized text and the records themselves. A nested payload could be compared only through its outer text; the assembled-payload set and the record lists cover it.
