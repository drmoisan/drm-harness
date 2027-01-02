# hook-reader-joins-lines-after-escaped-backslash (Remediation Plan, Cycle 3)

- **Issue:** #1367
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Work Mode:** full-bug
- **Remediation mode:** design
- **Input:** `remediation-inputs.2027-01-02T06-50.md` (finding F3 and the open work on F1 and F2)
- **Requirements source:** `spec.md` in this folder, version 0.7
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

`FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`. `SCRATCH-CACHE` is the durable scratch store of this issue outside the repository, whose path the delegation gives. `BS`, `LF`, `/int`, and `/plain` have the meaning that `spec.md` gives them. "The older join" is today's join of R3. A "trigger" is one of its three conditions: `#`, `<<`, or a backslash directly before CRLF. "The stop record" is `FEATURE/evidence/other/safety-stop-direct.2027-01-02T03-12.md`. "The limit record" is `FEATURE/evidence/other/preflight-limit.2027-01-02T06-35.md`. "The first plan" is `plan.2027-01-01T17-01.md`. "The closed plan" is `remediation-plan.2027-01-02T01-37.md`. The earlier plans stay unchanged, and this plan takes over their open tasks.

Tool routes, command-text restrictions, and the batch budget are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Scope

- Scope and comparison use the merge base of `origin/main` and `HEAD`.
- Production change: 20 copies, which are four copies of each of five files. Short names used below:
  - "the reader": `hook-command-payload.ps1`
  - "the classify helper": `enforce-orchestration-preimplementation-gate-classify.ps1`
  - "the command-form helper": `test-execution-command-form.ps1`
  - "the targets file": `enforce-orchestration-preimplementation-gate-targets.ps1`
  - `validate-bash.ps1`, whose Claude and Codex copies differ
- The correction of F1 and its two test files stay as committed: `enforce-epic-merge-gate-direct.MainPush.Tests.ps1` and `enforce-epic-merge-gate-direct-main-push.Tests.ps1`.
- **Not writable:** the five files that `spec.md` lists under Existing test files, and every other test file of `main`. If a row of `main` fails, execution stops and reports it. No settings, registration, manifest, skill, rule, `CLAUDE.md`, or `AGENTS.md` file changes.
- **Stop rule.** If a correct denial is lost, the executor stops, writes the safety-stop artifact of P1-T6, and reports. It designs no correction. The orchestrator then changes to fallback B of `spec.md`, which is not planned here.
- Governed command text stays in test files and in script files under `SCRATCH`. A refused step is reported and is not retried in another way.
- **Test commands.** Every Pester run is `env -u VIRTUAL_ENV poetry -C <absolute worktree> run sh <absolute worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 45`, with `-TestPath` and the files for a selection. Exit 75 is a queue timeout: record it and run again. At most two heavy processes run at a time in total. No integration or golden lane runs locally.
- **Pester selection** of P1-T4 and P1-T8, as the union of:
  - the Pester selection under `## Scope Decisions` of the first plan, with `EpicMergeGateDirectPlanner.Observation.Tests.ps1`, which is now on the branch, and the two test files of F1;
  - every other `*.Tests.ps1` under `tests/scripts/` whose text names one of the five production files, a function that changes in them, or `Get-BashBlockReason`. Among them are all `validate-bash*` tests of both runtimes, all `enforce-orchestration-preimplementation-gate*` tests, `test-execution-command-form.Tests.ps1`, the dispatch, dependency-failure, and schema tests, and the tests in `claude-lib/`, `claude-runtime/`, `harness/`, and `powershell/PoshQC/` that name them. The executor finds them by search and lists them.
- **pytest selection:** the five push-down contract files that the first plan names under `## Scope Decisions`.

## Design

The measured copy is `SCRATCH-CACHE/pf-r3-keep/znew`, with its edit scripts beside it. Its five files are the design, and the executor invents no other one.

- **Reader.**
  - `$script:CommandLineOlderJoinPattern` holds the trigger test, once, for all files. It runs on raw text, because the older join removes a CRLF trigger.
  - `ConvertTo-CommandLineNormalizedText` gets the optional switch `-OlderJoin`. It uses the older join when the switch is set or the text meets the test. The branch for a word-start `#` is removed. The help states R1 to R3.
  - `Read-CommandLineInvocationSegment` keeps its parameters and stores the result of the test in the reader context. `Add-CommandLinePosixRecord` passes the stored value to the normalizer.
  - `Add-CommandLineWrapperExpansion` gives each payload a shallow copy of the context. Its value is that of the parent or the test on the payload. This covers POSIX, PowerShell, and encoded payloads. A sibling payload is not affected.
- **Classify helper.** In `Get-OrchestrationGateWrappedPatternIndex`, each queued text carries its own value: that of its parent, or the test on the text.
- **Command-form helper.** `Get-TestExecutionCommandRecord` and `Read-TestExecutionPowerShellRecord` get the optional switch. The new function `Read-TestExecutionOlderJoinRecord` normalizes with the switch, builds the reader context with the older join, and calls `Add-CommandLinePosixRecord`. The recursion over `ReRead` uses the older join when the switch is set, the text meets the test, or the joined tokens of any record meet it.
- **Segment readers.** `Get-BlockedPatternMatch` and `Get-OrchestrationCommandTarget` put the prefix `#` LF before the segment that they read again when the whole command meets the test.
- **Why no denial is lost for a text with a trigger.** The reader output and the records equal those of the merge base, and G1 to G4 only add denials. The limit record measured this, and P1-T6 repeats it on the committed code.
- No other caller needs an edit: every other consumer reads the whole text once, a literal without a break, or a form that only adds denials.

### Disposition of existing tests

| Tests | Disposition |
|---|---|
| `LC-09` and `LC-10` in the branch file `hook-command-payload.LineContinuation.Tests.ps1` | Values and titles change: with a hash, every run is joined |
| `LC-08`, `LC-14`, `LC-19` to `LC-21` there | Values unchanged. The title of `LC-08` names the older join, and `LC-14` follows the changed rows |
| `GC-`, `DM-`, `DP-`, `MM-`, and `PA-` rows of the branch files | Unchanged. `DP-01` texts with a comment keep their first denial, as at the merge base |
| `PY-02` in `hook-command-payload.Tests.ps1` (main) | Unchanged and must pass: the parameter list stays `CommandText,MaxDepth` |
| `validate-bash*` tests, `hook-command-consumers.Issue824.Tests.ps1`, and the dispatch and dependency tests that name `validate-bash.ps1` (main, both runtimes) | Unchanged: no command in them has a backslash before a break |
| `enforce-orchestration-preimplementation-gate-targets.Tests.ps1` and its `Parity` and `PathNotLocal` files, `C1bCoverage`, and the cleanup and foreign tests (main) | Unchanged: same reason. The parity file requires four equal copies, at most 500 lines, and no line over 120 characters |
| `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`, `hook-command-invocation.Issue824.Tests.ps1` (main) | Unchanged: their texts with a run hold no trigger, and the rules for such text stay |
| `enforce-docs-complete-gate-compound.Tests.ps1`, `enforce-docs-complete-gate-target.Tests.ps1` (main) | Unchanged: rows with a comment get the output of `main` |

### Test identifiers

Each `It` title starts with its ID, and each row runs for the Claude and the Codex copy. Every line break is an escape sequence. Expected values are written out; no reader call and no regular expression computes them. Blanks around BS, LF, and CRLF are notation only, except where a blank is stated. A run stands directly before a closing quote, and one blank stands before the run. The three triggers are a first line `echo '#'`, a first line `echo '<<'`, and a last line `echo a BS CRLF b`.

| ID | Content |
|---|---|
| `LC-22` | The older join for one to four backslashes before LF in the nine contexts below |
| `LC-23` | One record for `echo a # c BS BS LF git status`, and two records for `echo a BS BS LF git status` |
| `LC-24` | CRLF without a preceding backslash is no trigger: `echo x CRLF echo a BS BS LF b` is unchanged, and `echo x CRLF echo a BS LF b` loses only the backslash and the LF |
| `LC-25` | The payload of `sh -c 'echo a BS×n'"LF git status"` beside each trigger, n from one to four, gives one payload record, whose `RawText` holds n-1 backslashes and a space in place of the break. The same for the body in `echo "$(sh -c 'echo a BS BS''LF git status')"` beside each trigger |
| `LC-26` | The first payload of `LC-25` with two backslashes and no trigger gives two payload records, `echo` and `git` |
| `LC-27` | A trigger that only the payload forms reaches the next level: `sh -c "sh -c 'echo a BS BS BS BS'\"LF git status\"LF echo x "'BS'"CRLF b"` gives one record at depth 2, whose `RawText` is `echo a BS`, a space, and `git status` |
| `LC-28` | `pwsh -EncodedCommand` with the Base64 form of `sh -c 'echo a BS BS LF git status'` beside each trigger gives one record at depth 2, with the same `RawText` as `LC-27` |
| `GC-14` | `Get-OrchestrationGateWrappedPatternIndex`, with the stage-1 patterns of the gate, returns 2 for `sh -c 'npm run BS BS'"LF lint"` beside each trigger |
| `GC-15` | `Get-RunnerName` returns `pytest` for `nice sh -c 'env --foo x BS BS'"LF echo pytest"` beside each trigger |
| `GC-16` | `Get-RunnerName` returns `pytest` for `pwsh -EncodedCommand` with `nice sh -c 'env --foo x BS BS LF echo pytest'` beside the `#` and the `<<` trigger. There is no CRLF row, because such a trigger inside an encoded payload does not show in the tokens (R3) |
| `GC-17` | `Get-BlockedPatternMatch` returns `git push --force` for `sh -c 'git -C BS BS'"LF--force" --force` beside each trigger |
| `GC-18` | `Get-OrchestrationCommandTarget`, session root `/session`, does not resolve `sh -c 'git -C BS BS'"LF --amend"` beside each trigger. Reason `target-unresolvable`, and the detail starts with `wrapper-git`. A blank follows LF |
| `GC-19` | The texts of `GC-17` and `GC-18` without a trigger return `$null` and the session root |
| `DM-04` | Both texts of the stop record are denied by the leg and by the full gate with the direct prefix. Text 1 has its session on `main`, text 2 on `/int` |
| `DM-05` | The text L1 of `spec.md` is denied by the leg and by the full gate with the direct prefix. Its session is on `main` |

Contexts of `LC-22`, where the vertical bar marks the place of the run:

1. `echo a # c|echo b`, a comment without an apostrophe. `LC-08` and `LC-09` hold one with an apostrophe.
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
  - Run the formatter and the analyzer directly on every PowerShell file of `## Write Set`, without writing. Record each hash and line count. Run no test suite.
  - Cite `FEATURE/evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md` as the Phase 0 baseline for all changed files. It is the CI run on the present merge base. Copy from it the line coverage of the 17 measured copies: the `.claude/hooks/` and `.codex/hooks/` copies of the five production files, of `enforce-epic-merge-gate-command.ps1`, `enforce-epic-merge-gate-direct.ps1`, and `enforce-epic-merge-gate.ps1`, and `.claude/hooks/enforce-pr-author-skill.ps1`.
  - Acceptance: the artifact holds both tool results, every line count, one shared hash for each of the four files that are identical in all directories, one hash for each `validate-bash.ps1` pair, the citation, and 17 coverage figures.

### Phase 1 — Regression Rows, Correction, and Comparison

- [ ] [P1-T1] [expect-fail] Change the reader rows in `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`
  - Change `LC-09` and `LC-10`, add `LC-22` to `LC-28`, and include `LC-22` and `LC-24` in the rows of `LC-14`. Update the file help and the comments that describe the fallback.
  - Acceptance: every ID has all its rows, and the file has at most 500 lines, no formatter change, and no analyzer finding.
- [ ] [P1-T2] [expect-fail] Add the gate rows to two branch test files in `tests/scripts/claude-hooks/`
  - `DM-04` and `DM-05` go into `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, with the seams and mocks of the file. Copy the texts from the stop record and from `spec.md` character by character.
  - `GC-14` to `GC-19` go into `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`: `GC-14` and `GC-18` into the preimplementation block, `GC-15` and `GC-16` into the test-execution block, and `GC-17` into a new block that loads `validate-bash.ps1` of each runtime with the baseline isolation of the file. Each half of `GC-19` stands beside its row. Read the stage-1 patterns as `enforce-orchestration-preimplementation-gate-classify.Tests.ps1` does. Update the help of both files.
  - Acceptance: for each runtime, four `DM-04` rows, two rows each of `DM-05`, `GC-16`, and `GC-19`, and three rows each of `GC-14`, `GC-15`, `GC-17`, and `GC-18`; each file has at most 500 lines, no formatter change, and no analyzer finding.
- [ ] [P1-T3] [expect-fail] Record the failing run in `FEATURE/evidence/regression-testing/fail-before-older-join.<timestamp>.md`
  - Run the three test files before any production change. Record the non-zero exit code, the same value as `ExpectedExitCode:`, and the failing titles of each runtime.
  - With a script under `SCRATCH`, run the texts of every row that must fail against the hook files of the merge base of `origin/main` and `HEAD`.
  - Acceptance: in both runtimes, the failing rows are exactly these: every `LC-09` and `LC-10` row; every `LC-22` and `LC-25` row with two or four backslashes; the `LC-22` rows of context 5 with one or three; the one-record row of `LC-23`; and every `LC-27`, `LC-28`, `GC-14` to `GC-18`, `DM-04`, and `DM-05` row. Every other row passes. At the merge base, each text gives the expected value of its row. Any other result stops execution and is reported.
- [ ] [P1-T4] Apply the measured design in `.claude/hooks/hook-command-payload.ps1`, in the four other files named under `## Scope`, and in all their copies in `## Write Set`
  - Apply the changes of `## Design`, format, and copy each file byte for byte to its other paths. The Claude `validate-bash.ps1` goes only to the Claude bundle, and the Codex one only to the Codex bundle. The reader has no spare line: shorten a comment if needed, and add no file.
  - Acceptance:
    - `cmp` exits 0 for every pair that AC-17 states, and each file equals the measured copy, or the record explains each difference as a comment or a layout change.
    - The reader, the classify helper, the targets file, and both `validate-bash.ps1` have at most 500 lines, and the command-form helper fewer than 700. The formatter changes nothing, and the analyzer reports nothing.
    - Every row of the three test files passes, and the task check over both selections has zero failures, with no test of `main` changed.
- [ ] [P1-T5] Commit `.claude/hooks/hook-command-payload.ps1` and every other changed file of `## Write Set` outside `FEATURE/` on the feature branch
  - Use the commit conventions of the repository. The message does not close the issue. Do not push.
  - Acceptance: `git status --porcelain` lists no file of `## Write Set` outside `FEATURE/`, and the commit holds the 20 copies and the three test files. The next artifact names the commit by the hashes of the nine changed hook file names.
- [ ] [P1-T6] Run the whole comparison of AC-21 on the committed code and record `FEATURE/evidence/other/decision-comparison.<timestamp>.md`
  - **Sides.** The changed side is the set of committed hook folders after P1-T5. The unfixed side is a copy in which the nine changed file names come from the merge base of `origin/main` and `HEAD`: the five of this plan, the three merge gate files, and `enforce-pr-author-skill.ps1`.
  - **Gates.** Both runtimes, for every row of both tables of `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md`, every gate of the further pair set in its section 2, `Get-OrchestrationGateWrappedPatternIndex`, the runner names of the test-execution gate, `Get-OrchestrationCommandTarget`, and `Get-BlockedPatternMatch`. The direct leg is compared by the leg and by the full merge gate. No earlier count is cited as a result.
  - **State of the direct leg.** As in `DP-01`, with session roots on `main`, on `/plain`, and on `/int`. Define the replacements for the worktree listing, the session root, and the checkpoint readers after the hook is loaded, in the scope in which the leg resolves them.
  - **Controls of the direct leg.** On both sides, in both runtimes, and for each session root, both texts of `DP-04` are denied by the leg and by the full merge gate with the direct prefix, and the replaced listing was called. `git -C /plain merge x` alone is admitted.
  - **Controls of every other gate.** For each function and runtime, on both sides and in the state of that comparison: one governed text with the strict value or a denial with the gate's own reason, and one text with the other value.
    - Full merge gate: its own evidence reason for a merge of 12, and one plain merge of 99 admitted.
    - Runner names: `pytest tests` gives `pytest`, and `git status` gives none.
    - A function that returns a number, a path, an operand, or an index returns the value that its control text holds. A thrown error is not a control.
    - Record both texts and both results. If one control of any gate fails, the harness exits with a non-zero code and compares nothing.
  - **Texts of every gate.**
    - The sets and seeds that the stop record names, and the wrapper and specification sets of the earlier comparison, with at least 5000 seeded texts for each function and runtime, and runs of one to four backslashes before LF and CRLF.
    - Comment set: each governed and each admissible single command of the gate, before and after a comment that ends in one to four backslashes, in ordered pairs, and in triples with a comment after the first and the second command. Each text also stands in a single-quoted `sh -c` payload. Comments with an apostrophe and with a closed quoted part are included.
    - Assembled-payload set: each of these commands beside a shell payload built from two adjacent quoted parts, with a run of one to four backslashes at the end of the first part and the break at the start of the second. The second part holds words that could cause a denial. The payload stands under `sh -c`, `nice sh -c`, `pwsh -Command`, and in a substitution body, also with `--force` or `--hard` after the closing quote. Each text is built with a comment that ends in one to four backslashes before the command, with each other trigger, with a trigger that only the payload forms, and without a trigger.
    - Encoded set: each payload of the two sets above under `pwsh -EncodedCommand`, with each trigger inside and outside the encoded part, and without a trigger.
  - **Further texts of the direct leg.**
    - Both texts of the stop record and L1, denied on both sides. Probes 1 to 12 of Appendix B of `FEATURE/policy-audit.2027-01-02T01-37.md`: on the unfixed side as the audit records, and on the changed side all denied.
    - Every ordered pair of the single commands below, with each of the 12 separators of G1 and with an even run at the end of a comment, after an option value, and after a redirection target. Single commands: pushes to main from `/int` and `/plain` in the forms `main`, `HEAD:main`, `--all`, and `--mirror`; a push of another branch from each; and merges and pulls in `/int`, in `/plain`, and with an unreadable target, including an allowlisted source and a commit id.
    - Seeds 1367, 1368, and 1369 with 5000 texts each.
  - **Equal output for texts with a trigger.** For every text whose raw form holds a trigger, the normalized text and the full record list of `Read-CommandLineInvocationSegment` are equal on both sides, with the count for each set. A difference fails the task.
  - **Lost denials.** List every text that changes from denied to allowed by kind, with its text, its count, and the reason why the denial was incorrect, by the definition of `spec.md` under Boundaries and invariants.
    - Evaluate each command that a shell runs in such a text alone, in the same state and in its written form, without a comment. A loss is admissible only if its gate admits every such form alone on the unfixed side. Each form is its own kind and is named as a follow-up.
    - Seed the forms: each governed command in an `if` block, in a loop, after `!`, in a pipeline, and with a split word, after an admissible command whose even run joins words that cause a denial. The accepted `if` block case of `spec.md` is its own kind.
    - State the kind in which a worktree-removal gate loses a denial because the join added the words of the next line as a further target path.
  - **Newly denied texts.** List them by kind, with the count, one example, and the command or rule that causes the denial. Name separately each text in which every command alone is admitted.
  - **Stop condition.** If a text whose governed command runs loses its denial, by that definition, or a text with a trigger loses a denial that is not admissible, stop and write `FEATURE/evidence/other/safety-stop-comparison.<timestamp>.md`. No text is removed from a set, and no form is added to the definition.
  - **Limits.** Probes call decision functions only, with an empty `PATH`, and start no governed command, `git`, or `gh`. Each process runs under `nice -n 15`. Scripts are under `SCRATCH`, large data is under `SCRATCH-CACHE`, and the artifact names both by token. The earlier harness may be reused after its controls pass. Preflight does not repeat this task and may cite the limit record.
  - Acceptance: every control passed, the output is equal for every text with a trigger, every set has counts for each function and runtime, every lost and newly denied text belongs to a kind with a reason, the artifact states that it replaces the comparison of 2027-01-01T23-55 in full, and the stop condition did not occur. A later change of a production file repeats P1-T4 to P1-T6.
- [ ] [P1-T7] Add a dated correction note to `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md` and to each other evidence file that relies on its direct rows
  - The files are `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md` (its `Result:` line, the two `direct` rows, and the note on full direct decisions), `FEATURE/evidence/other/multi-merge-and-crlf-measurement.2027-01-01T21-56.md` (its `Output Summary:`), and `FEATURE/evidence/qa-gates/self-review.2027-01-02T00-55.md` (the row for AC-21 and AC-36, and the implementation audit row). Search `FEATURE/evidence/` for other files with such a claim, and treat them in the same way.
  - The note stands at the start of the file. It gives the date, names the statement that has no basis, gives the reason, and points to the stop record and the artifact of P1-T6.
  - Acceptance: each file starts with its note, `git diff HEAD` shows only added lines in them, and the handoff report tells the orchestrator to correct the same claim in the pull request body and to state the accepted `if` block case there.
- [ ] [P1-T8] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.R3-P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, then both selections. Restart after a failure or a rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

### Phase 2 — Final QA and Handoff

- [ ] [P2-T1] Run the final format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Run `Invoke-Formatter` and `Invoke-ScriptAnalyzer` directly on each PowerShell file in `## Write Set` and on the two test files of F1, in addition to the repository-wide steps.
  - Acceptance: each hash is equal before and after formatting, and the analyzer reports zero findings. A rewrite or a finding restarts Phase 2 here.
- [ ] [P2-T2] Run the full Pester suite with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md`
  - Record the pass and fail counts, the repository and per-file line coverage, and the `### Runtime Tiers` evidence fields.
  - Acceptance: zero failures. A failure is fixed and Phase 2 restarts at P2-T1; a fix in a production file first repeats P1-T4 to P1-T6 and P1-T8.
- [ ] [P2-T3] Run the pytest selection and record `FEATURE/evidence/qa-gates/pytest-contracts.<timestamp>.md`
  - Acceptance: zero failures in the five files. No Python file changes, so no Python coverage is due.
- [ ] [P2-T4] Verify the coverage of the changed files and record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read `artifacts/pester/powershell-coverage.xml` of the P2-T2 run. For each of the 17 measured copies, state the baseline of P0-T1, the new figure, and the changed-line coverage against the merge base.
  - Acceptance: each copy has at least 85% line coverage, no local figure is below its baseline, and every changed executable line is covered. The CI to CI comparison of AC-18 is recorded as pending.
- [ ] [P2-T5] Verify the copies and the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - Compare the 34 copies of the nine file names with `cmp`, as AC-17 states. List the changes since the merge base of `origin/main` and `HEAD`, and the uncommitted and untracked files.
  - Acceptance: every `cmp` exits 0, the line limits of AC-17 hold, and outside `FEATURE/` and `.claude/agent-memory/` the list equals the `## Write Set` of the first plan, the two test files of F1, and the 16 copies of the other four production files of this plan. No not-writable file is in the list.
- [ ] [P2-T6] Check off the proven criteria in `FEATURE/spec.md`
  - Acceptance: every open criterion except AC-18 and AC-20 is checked only with passing evidence on disk from this cycle, or, for AC-37, from the recorded failing runs. AC-18 and AC-20 stay open and are reported as pending CI.
- [ ] [P2-T7] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Walk the templates `template`, `code-review-template`, and `feature-audit-template`, resolved through `resolve_policy_audit_template_asset`, against the branch diff from the merge base. Include the `Superseded statements` and `Multi-runtime edge values` rows, and record selector names only.
  - State for F1, F2, and F3 how each required result of the three remediation inputs files is met.
  - Acceptance: every item has a PASS or N/A row. A FAIL is fixed, the QA loop is run again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-5, AC-39, R3: a hash gives today's output at a word start, in a word, in quotes, after an escape, in a comment, in a payload, and after the run | P1-T1, P1-T4 | TEST: LC-08, LC-09, LC-10, LC-22
- R-002 | AC-2, AC-39: the reproduction is read as two commands, and the same text with a comment as one | P1-T1, P1-T4 | TEST: LC-03, LC-23
- R-003 | AC-5, R4: CRLF without a preceding backslash is no trigger | P1-T1, P1-T4 | TEST: LC-24
- R-004 | AC-39, R3: a payload and a substitution body follow the outer text, for each trigger and at the next level | P1-T1, P1-T4 | TEST: LC-25, LC-27
- R-005 | AC-2, R3: without a trigger, a nested payload keeps an even run and its break | P1-T1, P1-T4 | TEST: LC-26
- R-006 | AC-39, R3: a payload inside an encoded payload follows a trigger of the encoded payload | P1-T1, P1-T4 | TEST: LC-28
- R-007 | AC-39, R3: the preimplementation classifier carries the state | P1-T2, P1-T4 | TEST: GC-14
- R-008 | AC-39, R3: the test-execution records carry the state of the whole command and of a trigger that only a payload holds | P1-T2, P1-T4 | TEST: GC-15, GC-16
- R-009 | AC-39, R3: the two segment readers follow the whole command | P1-T2, P1-T4 | TEST: GC-17, GC-18
- R-010 | R3: without a trigger, the two segment readers read the segment on its own | P1-T2, P1-T4 | TEST: GC-19
- R-011 | AC-39: both stop texts and L1 are denied by the leg and by the full gate | P1-T2, P1-T4 | TEST: DM-04, DM-05
- R-012 | AC-39: the changed rows fail against the code without the rule | P1-T3 | TEST: LC-09, LC-10, LC-22, LC-23, LC-25, LC-27, LC-28, GC-14, GC-15, GC-16, GC-17, GC-18, DM-04, DM-05
- R-013 | AC-8: the reader is idempotent | P1-T1, P1-T4 | TEST: LC-14
- R-014 | AC-1 to AC-6, AC-9: the rules for other text and for heredoc and CRLF text are unchanged | P1-T4 | TEST: LC-01, LC-02, LC-04, LC-05, LC-06, LC-07, LC-11, LC-12, LC-13, LC-15, LC-16, LC-17, LC-18, LC-19, LC-20, LC-21
- R-015 | Boundaries: the invocation reader keeps its parameters | P1-T4 | TEST: PY-02
- R-016 | AC-7, AC-10 to AC-12, AC-14, AC-15: the gate cases and controls keep their results | P1-T4 | TEST: GC-01, GC-02, GC-03, GC-04, GC-05, GC-06, GC-07, GC-08, GC-09, GC-10, GC-11, GC-12
- R-017 | AC-22 to AC-30, AC-36: the merge gate rules keep their results, and one plain merge stays admitted | P1-T4 | TEST: MM-01, MM-02, MM-03, MM-04, MM-05, MM-06, MM-07, MM-08, MM-09, GC-13
- R-018 | AC-31, AC-32, AC-38: the direct leg rows keep their results | P1-T4 | TEST: DM-01, DM-02, DM-03, DP-01, DP-02, DP-03, DP-04, A-D1-1
- R-019 | AC-33: the planner fan-in route is unchanged | P1-T4 | TEST: both `enforce-epic-merge-gate-direct-planner.Tests.ps1` files
- R-020 | AC-34, AC-35: the author gate rows keep their results | P1-T4 | TEST: PA-01, PA-02, PA-03
- R-021 | AC-17: the copies are identical and within their limits, and the help states the rules | P1-T4, P2-T5 | TEST: `parse-checks each root and bundled hook and keeps every file within 500 lines`, `test_bundled_claude_payload_contains_all_repo_runtime_contracts`
- R-022 | AC-21: no text whose governed command runs loses its denial | P1-T6 | NO-TEST: a comparison with code that is absent after the change, recorded in `decision-comparison` evidence
- R-023 | AC-16, AC-19: the full suite passes, and no further test, production, or configuration file changes | P2-T2, P2-T5 | NO-TEST: a property of the full run and the branch diff
- R-024 | AC-18, AC-20: coverage and the required CI checks | P2-T4, P2-T6 | NO-TEST: a measurement of the gate run, and results that only CI shows
- R-025 | AC-13, AC-37: the failing runs of the earlier rules are recorded | P2-T6 | NO-TEST: the records exist as `fail-before`, `fail-before-gate-rules`, `fail-before-direct-rows`, and `fail-before-main-push` evidence
- R-026 | Inputs, Corrected Statements: each evidence file that relies on the direct rows has a note | P1-T7 | NO-TEST: a documentation change, checked by its diff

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
- `.claude/hooks/validate-bash.ps1` (modify)
- `.codex/hooks/validate-bash.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-bash.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/validate-bash.ps1` (modify)
- `.claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1` (modify)
- `.codex/hooks/enforce-orchestration-preimplementation-gate-targets.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-targets.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` (modify)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could find a branch row that changed without a reason, a stale sentence about the word-start hash, or a claim that still relies on the direct rows. The disposition table, P1-T7, and P2-T7 cover these.
- Coverage: the reader loses a branch, and four files gain lines. `LC-28` and `GC-14` to `GC-19` run each new line. P2-T4 compares all 17 measured copies.
- Mirror parity: one of 20 copies could be missed, or a `validate-bash.ps1` copy could go to the wrong runtime. P1-T4 and P2-T5 run `cmp`, and the identity and bundle contract tests run in P1-T4, P1-T8, and P2-T3.
- File size: the reader is at its limit in the measured design. P1-T4 and the contract test check it, and only a comment may be shortened.
- Test isolation: the new `GC-17` block loads a hook that the file did not load before. It uses the baseline isolation of the file, and the leak scan runs in P1-T8. The parallel gate is one `Invoke-PoshQCParallelTest` run, and pytest runs with `-n auto`. Jest is not used.
- CI-only behavior: line endings or Windows paths could alter a row. Every break is an escape sequence, and paths are text only. AC-20 stays open until the Windows and Linux jobs pass.
- Evidence: a harness could again report a gate that it does not reach. P1-T6 stops on a failing control, for the leg, the full merge gate, and every other function. No Pester suite has run on the measured copy, so P1-T4 is the first full check of `main` tests against it.
