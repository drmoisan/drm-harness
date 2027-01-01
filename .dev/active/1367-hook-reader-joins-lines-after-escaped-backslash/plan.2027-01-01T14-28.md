# hook-reader-joins-lines-after-escaped-backslash (Plan)

- **Issue:** #1367
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 1.1 (revised for spec version 0.3 after execution stopped at P1-T4)
- **Work Mode:** full-bug
- **Requirements source:** `spec.md` in this folder, version 0.3 (AC-1 to AC-21)
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

Notation follows the spec: `BS` is one backslash, `LF` a line feed, and a "run" is the backslashes directly before a line break. `FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`.

Tool routes, launchers, the batch budget, and command-text restrictions are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. A missing required artifact blocks completion.

## Scope Decisions

- **PowerShell** is the only language that changes. It gets the static and Pester baselines, the phase gate, and the final QA loop with coverage.
- **Python** has no changed file, so it has no static or coverage baseline and no local full run. The mirror contract tests read the changed hook copies, so the following files are the pytest selection of the task check, the phase gate, and the final QA loop. CI runs the full pytest suite. All five are under `tests/scripts/dev_tools/`:
  - `test_push_down_claude_resource_contracts.py`
  - `test_push_down_codex_and_agents_resource_contracts.py`
  - `test_push_down_claude_pack_manifest_completeness.py`
  - `test_push_down_codex_and_agents_pack_manifest_completeness.py`
  - `test_push_down_pack_manifest_dependency_closure.py`
- **State at this revision.** The Phase 0 evidence stays valid, because no production file has changed. Both new test files are committed for spec version 0.2. P1-T1 to P1-T3 are open again: the two files are edited, not recreated, and the failing run is repeated.

## Design

`ConvertTo-CommandLineNormalizedText` in `.claude/hooks/hook-command-payload.ps1` keeps its name, parameters, output type, and `{}` loop. The one statement that assigns `$text` is replaced. The reference form below is the measured candidate "heredoc as today"; it may be restyled for the analyzer without a behavior change.

```powershell
$join = '(?<!\\)((?:\\\\)*)\\\r?\n'
$text = if ($CommandText.Contains('<<')) {
    [regex]::Replace($CommandText, '\\\r?\n', ' ')
} elseif ([regex]::IsMatch($CommandText, '(?:^|[\s;&|()])#')) {
    [regex]::Replace($CommandText, $join, '$1 ')
} else {
    [regex]::Replace($CommandText, "(?<literal>'[^']*')|(?:[^'""\\]|\\[\s\S])+|""(?:[^""\\]|\\[\s\S])*""|['""][\s\S]*", {
            param($match)
            if ($match.Groups['literal'].Success) { return $match.Value }
            return [regex]::Replace($match.Value, $join, '$1 ')
        })
}
```

- The first branch is R3 for text that holds `<<`: today's join, unchanged and with precedence over the other branches. The second branch is the R3 whole-text fallback for a word-start `#`.
- The third branch is quote-aware: `literal` is R2, and the last alternative is the R3 unclosed-quote case.
- The `.DESCRIPTION` states R1 to R3 in place of the old sentence. Code and help together add at most 16 net lines.
- No other production file changes; every gate receives the fix through this function.

### Existing tests that assert joined lines

Each is **unchanged**, because its assertion holds under the new rules. All are under `tests/scripts/claude-hooks/` unless stated otherwise.

| Test | Reason it is unaffected |
|---|---|
| `hook-command-payload.Tests.ps1` `PY-17` | One backslash |
| `hook-command-invocation.Issue824.Tests.ps1` `IV-19` | One backslash |
| `enforce-promotion-mcp-only.Issue824.Tests.ps1` `PM-12`, `PM-13`, `PM-23` | One backslash, unquoted or in a double-quoted payload |
| `EpicMergeGateReview.Cases.Helpers.ps1` `line-continuation-review-pending`, run by `enforce-epic-merge-gate.ReviewGuard.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1` | One backslash |
| `enforce-docs-complete-gate-target.Tests.ps1` and `enforce-docs-complete-gate-compound.Tests.ps1`, continuation rows | One backslash; the comment rows use the fallback, which joins as today |
| `enforce-orchestration-preimplementation-gate.Classification.Cases.ps1` `ED-92`, run by `enforce-orchestration-preimplementation-gate.Classification.Tests.ps1` and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classification.Tests.ps1` | Expects a hit, which stands |
| `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1`, commit row with two backslashes | Expects a denial, which stands |

These files, the two new files, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, and `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` form the **Pester selection**. A `.Cases.ps1` or `.Helpers.ps1` file is selected through the test files that run it.

### Test rules for the two new files

- Every `It` title starts with the ID given below and runs for each runtime listed. Every line break is composed as an escape sequence in the string.
- Files that hold governed commands are written with the Write or Edit tool, because live hooks deny such text in a Bash command. No test or command uses the parallel gate's abandon option.
- Each `Describe` dot-sources its hook in `BeforeAll`, then registers its mocks. The direct and review rows dot-source `enforce-epic-merge-gate.ps1`, which loads both helper files and the mocked seams. No test reads a live checkpoint, the environment, `git`, or `gh`, and none creates a file.
- The IDs marked `[expect-fail]` in P1-T1 and P1-T2 must fail on the unfixed reader in every row. The unmarked IDs are controls and must pass both before and after the fix. If a control does not hold on the unfixed reader, the executor stops and reports it. It does not alter the assertion.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the PowerShell static baseline in `FEATURE/evidence/baseline/powershell-static.<timestamp>.md`
  - Run the format check and the analyzer on the unmodified tree. Record the files the formatter would change and the analyzer finding count, and leave the tree unmodified.
- [x] [P0-T2] Capture the Pester `Phase 0 baseline` in `FEATURE/evidence/baseline/`, under the file name of the source that applies
  - Resolve it with `Invoke-TestCadence.ps1 baseline`. An earlier resolution returned `local-fallback` with `BASELINE_NO_GREEN_RUN`, so resolve it again now. If the result is `ci-merge-base`, that evidence is the baseline. If it is still `local-fallback`, run the full local Pester suite once and record the reason code.
  - Record `FEATURE/evidence/baseline/ci-baseline.pester.<timestamp>.md` or `FEATURE/evidence/baseline/pester-full.<timestamp>.md`. It states the pass and fail counts, the repo-wide line coverage, the line coverage of `.claude/hooks/hook-command-payload.ps1` and `.codex/hooks/hook-command-payload.ps1`, and the elapsed seconds.

### Phase 1 — Regression Tests and Fix

- [x] [P1-T1] [expect-fail] Edit the reader tests in `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`
  - Change `LC-08`, `LC-09`, `LC-14`, `LC-15`, and `LC-16`, add `LC-19`, and update the file help to the new R3. The other IDs stay as committed.
  - Load `hook-command-invocation.ps1` from `.claude/hooks` and `.codex/hooks`. Call `ConvertTo-CommandLineNormalizedText` for text and `Read-CommandLineInvocationSegment` for records. Run rows cover one to four backslashes with LF and with CRLF where the ID concerns runs.
  - `LC-01` joins an odd unquoted run and keeps the other backslashes.
  - `LC-02` `[expect-fail]` returns an even unquoted run and its break unchanged.
  - `LC-03` `[expect-fail]` reports the line after an even unquoted run as its own record.
  - `LC-04` joins an odd run inside double quotes.
  - `LC-05` `[expect-fail]` returns an even run inside double quotes unchanged.
  - `LC-06` `[expect-fail]` returns a closed single-quoted span unchanged for every run.
  - `LC-07` joins an odd run after a single quote inside double quotes, and after an escaped single quote. Each text also holds a later single-quoted word, so a reader that opened a span would fail.
  - `LC-08` joins an odd run in text without `<<` under each `#` trigger, outside and inside single quotes. The triggers are `#` at the text start and after whitespace, `;`, `&`, `|`, `(`, and `)`. Rows include a trigger inside quotes, a trigger after the run, and the end of a comment.
  - `LC-09` `[expect-fail]` returns an even run unchanged for the same triggers and positions. No row of `LC-08` or `LC-09` holds `<<`.
  - `LC-10` `[expect-fail]` keeps a single-quoted span unchanged when `#` is only inside a word.
  - `LC-11` joins an odd run after an unclosed single quote and after an unclosed double quote.
  - `LC-12` `[expect-fail]` returns an even run unchanged after each unclosed quote.
  - `LC-13` `[expect-fail]` keeps a closed single-quoted span unchanged when an unclosed quote follows it.
  - `LC-14` returns the same text when applied to its own output, for every row of `LC-01`, `LC-02`, `LC-04` to `LC-13`, and `LC-19`.
  - `LC-15` returns literal expected values for null, empty, text without a backslash before a break, a standalone `{}`, `{}` directly before and one blank before a one-backslash continuation, and `{}` one blank before a two-backslash run in text that holds `<<`.
  - `LC-16` (control) reads a quoted-delimiter heredoc whose last body line ends in two backslashes as today: for the text with `git status` after the terminator there is exactly one record, it is headed by `cat`, and it is `Unbalanced`.
  - `LC-17` joins a one-backslash continuation in a single-quoted `sh -c` payload when the payload is expanded.
  - `LC-18` `[expect-fail]` reports the line after a two-backslash run in a single-quoted `sh -c` payload as its own record.
  - `LC-19` (control) returns today's join for text that holds `<<`, for runs of one to four backslashes before LF and before CRLF. The expected value of each row is composed in the row as the text before the run, the run without its last backslash, one space, and the text after the break; the row builder in the file already composes it this way, and no call of the reader and no regular expression computes it.
    - Contexts outside and inside single quotes: after a heredoc with a quoted and with an unquoted delimiter, a here-string, `<<` inside double quotes, and a shift in `$((1 << 2))`; each of the first two also with a word-start `#` in the text.
    - Further contexts: in the body of each heredoc, directly after each delimiter word, and before the `<<`.
  - Acceptance: the file has `LC-01` to `LC-19`, at most 500 lines, and no formatter change or analyzer finding.
- [x] [P1-T2] [expect-fail] Edit the gate tests in `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`
  - Add `GC-11` and `GC-12` and update the file help. `GC-01` to `GC-10` stay as committed, with one `Describe` per gate in the gate table below.
  - `GC-01` `[expect-fail]` recognizes the governed command after `echo a BS BS LF`, for the first eight gates.
  - `GC-02` recognizes the same command with one continuation inside it, for the first nine gates.
  - `GC-03` does not recognize the ungoverned text `echo a BS BS LF git status`, for the first nine gates.
  - `GC-04` `[expect-fail]` finds one `merge` command in `echo a BS BS LF git -C /tmp/x merge child`.
  - `GC-05` `[expect-fail]` binds no number for `gh pr merge --merge --body xBS BS LF 42`. No blank separates `x` and the run.
  - `GC-06` keeps recognizing `gh pr BS LF merge 12 --merge --body 'x'` after a heredoc whose body holds an apostrophe, and after a comment that holds an apostrophe. The later `'x'` makes a reader without the fallback treat the continuation as quoted.
  - `GC-07` `[expect-fail]` recognizes `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` at the Poetry gate, and the same text with `pytest tests` at the test-execution gate.
  - `GC-08` keeps recognizing `gh pr merge 12 --merge` after the heredoc of `LC-16`.
  - `GC-09` binds 42 for `gh pr merge 42 BS LF --merge` and binds no number for `gh pr view 42`.
  - `GC-10` keeps recognizing `pwsh -NoProfile -Command "poetry BS LF install"` at the Poetry gate.
  - `GC-11` (control) denies the two Poetry texts of the heredoc control table, and `GC-12` (control) denies its promotion text.
  - Acceptance: every gate and runtime in both tables has its rows, and the file has at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T3] Record a new failing run of the two edited test files against the unfixed reader in `FEATURE/evidence/regression-testing/fail-before.<timestamp>.md`
  - Run only the two files, before any production edit. Record the failing and passing titles from the shard results and `ExpectedExitCode:` equal to the non-zero launcher exit code. The earlier record stays as history and is not the evidence for this task.
  - Acceptance: every row of every `[expect-fail]` ID fails on an assertion, not on a load or mock error, and every unmarked ID passes. An `[expect-fail]` row that passes is corrected in the tests and the run is repeated. A control that fails on its assertion stops execution and is reported.
- [x] [P1-T4] Apply the fix to `ConvertTo-CommandLineNormalizedText` in `.claude/hooks/hook-command-payload.ps1` and its three copies
  - Edit the `.claude/hooks/` file as `## Design` states, format it, then copy it byte for byte to the other three paths in `## Write Set`.
  - Acceptance: the four files have one hash and at most 500 lines each, the help states R1 to R3, every `LC-` and `GC-` test passes, and the task check over the Pester selection and the pytest selection has zero failures.
- [ ] [P1-T5] Compare the gate decisions of the unfixed and the fixed reader and record `FEATURE/evidence/other/reader-comparison.<timestamp>.md`
  - Commit P1-T4 first. The fixed side is the committed `.claude/hooks` and `.codex/hooks` files; the unfixed side is a copy of them and of `.claude/lib` under `SCRATCH`, with the reader from the merge base of `origin/main` and `HEAD`.
  - Cover the decision functions of the gate table, and the allow-side consumers in the consumer table below, in each runtime listed.
  - Texts: every text of both case tables of the spec; the three seeded sets and the 34 wrapper forms of `FEATURE/evidence/other/reader-variant-measurement.2027-01-01T20-23.md` with the same seeds; and seeded texts built from the forms that each allow-side consumer admits, with runs of one to four backslashes before LF and CRLF. Each function gets at least 5000 seeded texts per runtime. Record seeds and counts.
  - Owner limit on load: at most 2 probe processes run at a time, each started with `nice -n 15` and lasting about one minute, unless a reliable result needs longer. Split a larger set by seed over successive processes.
  - Probes call decision functions only and never run a governed command, `git`, or `gh`. Probe text lives in files under `SCRATCH`.
  - List every text that loses a denial, with its function, runtime, kind, and the reason why the denial is incorrect. For a helper function, also state the result of its gate's decision function. Decide whether the governed command runs by reading the text under the dash, bash, and PowerShell rules that the evidence files record as measured. A command is governed when its gate denies it on its own in the same state; a command that the gate admits on its own, such as an allowlisted command on the second line, is not.
  - For the spec's "three backslashes" kind, record `env BS BS LF git worktree BS BS BS LF remove /tmp/x` and its cause: the even run on the earlier line makes the later line its own command, whose subcommand then starts with a backslash.
  - Acceptance: every listed function and runtime has recorded counts, and no text whose governed command runs loses its denial. Otherwise execution stops and is reported. A later change to the reader repeats this task.
- [ ] [P1-T6] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, then the union of the Pester and pytest selections. Restart after any failure or rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

#### Gate table for P1-T2

| Gate | Runtimes | Governed second line | Decision function | Mocked seams |
|---|---|---|---|---|
| `enforce-pr-author-skill` | Claude | `gh pr create` | `Invoke-PrAuthorSkillDecision` denies | Those of `enforce-pr-author-skill.Issue824.Tests.ps1`, including `Get-PrAuthorCheckpointContent` and `Get-PrContextArtifactExistence` |
| `enforce-orchestration-preimplementation-gate` | both | `git -C /tmp/x commit -m x` | `Test-ImplementationCommand` is true | `Get-EpicScopeCheckpointText` and the baseline seams |
| `enforce-epic-merge-gate` | both | `gh pr merge 12 --merge` | `Test-EpicMergeGateCommandInScope` is true | `Invoke-DocsOnlyGhExe`, `Invoke-DocsOnlyGitExe`, and the baseline seams |
| `enforce-epic-worktree-removal-gate` | both | `git worktree` removal of `/tmp/x` | `Invoke-EpicWorktreeRemovalGateDecision` (Claude) or `Invoke-CodexWorktreeRemovalDecision` with empty `-EpicCheckpointRaw` (Codex) denies | Those of `enforce-epic-worktree-removal-gate.Issue824.Tests.ps1` and of its Codex counterpart `enforce-epic-worktree-removal-gate-issue824.Tests.ps1` |
| `enforce-parallel-worktree-removal-gate` | Claude | `git worktree` removal of `/tmp/x` | `Invoke-ParallelWorktreeRemovalGateDecision` denies | Those of `enforce-parallel-worktree-removal-gate.Issue824.Tests.ps1` |
| `enforce-worktree-poetry-venv` | both | `poetry install` | `Get-WorktreePoetryVenvDenyReason` with `-Cwd '/repo'` and `-VirtualEnv '/outside/.venv'` returns a reason | None; all inputs are parameters |
| `enforce-test-execution-policy` | both | `pytest tests` | `Get-TestExecutionRunnerMatch` returns `pytest` for a form of `Get-TestExecutionCommandRecord` | None |
| `enforce-promotion-mcp-only` | both | `gh -R o/r issue create` | `Get-PromotionBypassReason` returns a reason | None |
| `enforce-epic-merge-gate-direct` | both | `git -C /tmp/x merge child` | `Get-EpicMergeGateDirectGitWord` with `-Subcommand 'merge'` returns one match | As `enforce-epic-merge-gate` |
| `enforce-epic-merge-gate-review` | both | Full texts of `GC-05` and `GC-09` | `Get-EpicMergeGateReviewBoundPrNumber` | As `enforce-epic-merge-gate` |

#### Heredoc control table for P1-T2

A run directly follows the preceding word or delimiter, and the operator of the third text is attached to `create`. Each row uses the decision function and seams of its gate above.

| ID | Gate | Runtimes | Full text |
|---|---|---|---|
| `GC-11` | `enforce-worktree-poetry-venv` | both | `poetry install <<'EOF'BS BS LF x LF EOF BS` |
| `GC-11` | `enforce-worktree-poetry-venv` | both | `poetry install <<EOF BS BS LF x LF EOF BS` |
| `GC-12` | `enforce-promotion-mcp-only` | both | `gh issue create<<-"EOF" LF x BS BS LF EOF` |

#### Consumer table for P1-T5

| Consumer | Runtimes | Function | A denial is lost when |
|---|---|---|---|
| `enforce-pr-author-command-allowlist.ps1` | Claude | `Get-PrAuthorCommandAllowlistReason` | A reason becomes null |
| `enforce-epic-merge-gate-review.ps1` | both | `Get-EpicMergeGateReviewBoundPrNumber`, `Test-EpicMergeGateReviewMergeText`, `Test-EpicMergeGateReviewGraphqlReadOnly` | A number appears or differs, merge text becomes false, or read-only becomes true |
| `enforce-epic-merge-gate-command.ps1`, `enforce-epic-merge-gate-direct.ps1` | both | `Get-EpicMergeGateSelectorPrNumber`, `Get-EpicMergeGateDirectShapeOperand` | A number or an operand appears, disappears, or differs |
| `enforce-orchestration-preimplementation-gate-operands.ps1` | both | `Get-OrchestrationGateCommandTargetOperand` | An unresolved result becomes resolved, or a path of the governed command itself disappears |
| `enforce-docs-complete-gate-target.ps1` | Claude | `Test-DocsCompleteGateMergeCandidate`, `Get-DocsCompleteGateMergeTarget` | A candidate becomes false, or an unresolved target becomes resolved or a resolved one differs |
| `enforce-orchestration-preimplementation-gate-commands.ps1` | both | `Test-OrchestrationGateInvocationConfirmed` for each pattern index | True becomes false |
| `enforce-orchestration-preimplementation-gate-classify.ps1` | both | `Get-OrchestrationGateSupplementalPatternIndex`, `Get-OrchestrationGateWrappedPatternIndex` | A pattern index disappears |

### Phase 2 — Final QA and Handoff

- [ ] [P2-T1] Run the final PowerShell format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Acceptance: the formatter changes no file, shown by equal hashes before and after the step for the six files in `## Write Set`, and the analyzer reports zero findings. A rewrite or finding restarts Phase 2 at this task.
- [ ] [P2-T2] Run the full Pester suite with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md`
  - Record the pass and fail counts, repo-wide and per-file line coverage, and the `### Runtime Tiers` evidence fields. Acceptance: zero failures. A failure is fixed and Phase 2 restarts at P2-T1.
- [ ] [P2-T3] Run the pytest selection on the final tree and record `FEATURE/evidence/qa-gates/pytest-contracts.<timestamp>.md`
  - Acceptance: zero failures in the five files listed in `## Scope Decisions`. A failure is fixed and Phase 2 restarts at P2-T1.
- [ ] [P2-T4] Verify the coverage of the changed function and record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read the figures of the P2-T2 run from `artifacts/pester/powershell-coverage.xml` for both measured copies, and state baseline, post-change, and changed-line coverage.
  - Acceptance: each copy has at least 85% line coverage, and every changed executable line of `ConvertTo-CommandLineNormalizedText` is covered. With a local baseline there is no per-file or repo-wide drop. With a CI baseline the drop comparison is made CI to CI at S9 and is recorded as pending.
- [ ] [P2-T5] Verify the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - List the committed changes since the merge base of `origin/main` and `HEAD`, and the uncommitted and untracked files. Acceptance: outside `FEATURE/` and `.claude/agent-memory/`, the combined list is exactly the six files in `## Write Set`, and no existing test file is in it.
- [ ] [P2-T6] Check off the verified criteria AC-1 to AC-19 and AC-21 in `FEATURE/spec.md`
  - Acceptance: each checked criterion has passing evidence on disk. AC-20 stays unchecked and is reported to the orchestrator as pending CI. An AC-18 drop comparison that is pending CI keeps AC-18 unchecked with the same report.
- [ ] [P2-T7] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base. Include the `Superseded statements` and `Multi-runtime edge values` rows, and record selector names only.
  - Acceptance: every checklist item has a PASS or N/A row. A FAIL is fixed, the QA loop is run again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-1, R1, R4: odd unquoted runs join with LF and with CRLF | P1-T1, P1-T4 | TEST: LC-01
- R-002 | AC-2, R1: even unquoted runs are unchanged and end the command | P1-T1, P1-T4 | TEST: LC-02, LC-03
- R-003 | AC-3, R1: runs inside double quotes follow the same rule | P1-T1, P1-T4 | TEST: LC-04, LC-05
- R-004 | AC-4, R2: a closed single-quoted span is unchanged | P1-T1, P1-T4 | TEST: LC-06
- R-005 | AC-4, R2: a quoted or escaped single quote opens no span | P1-T1, P1-T4 | TEST: LC-07
- R-006 | AC-5, R3: without `<<`, every word-start `#` applies R1 to the whole text, also inside single quotes | P1-T1, P1-T4 | TEST: LC-08, LC-09
- R-007 | AC-5: `#` inside a word is not a trigger | P1-T1, P1-T4 | TEST: LC-10
- R-008 | AC-6, R3: R1 applies after an unclosed quote | P1-T1, P1-T4 | TEST: LC-11, LC-12
- R-009 | AC-6: a closed span before an unclosed quote is unchanged | P1-T1, P1-T4 | TEST: LC-13
- R-010 | AC-7: an apostrophe in a heredoc body or comment does not hide a continued governed command | P1-T2, P1-T4 | TEST: GC-06
- R-011 | AC-8: the function is idempotent | P1-T1, P1-T4 | TEST: LC-14
- R-012 | AC-9: null, empty, no-break, and `{}` output is unchanged | P1-T1, P1-T4 | TEST: LC-15
- R-013 | AC-10: each measured gate recognizes the governed second line | P1-T2, P1-T4 | TEST: GC-01
- R-014 | AC-11: the direct merge is recognized in both runtimes | P1-T2, P1-T4 | TEST: GC-04
- R-015 | AC-12: the review binding returns no number in both runtimes | P1-T2, P1-T4 | TEST: GC-05
- R-016 | AC-13: the gate cases fail before the fix and the run is recorded | P1-T3 | TEST: GC-01, GC-04, GC-05
- R-017 | AC-14, R5: single-quoted PowerShell payloads are recognized | P1-T2, P1-T4 | TEST: GC-07
- R-018 | R5: a continuation in a double-quoted PowerShell or POSIX shell payload is joined | P1-T2, P1-T4 | TEST: GC-10, PM-23
- R-019 | AC-15: one-backslash continuations stay recognized and the ungoverned control does not match | P1-T2, P1-T4 | TEST: GC-02, GC-03, GC-09
- R-020 | Invariant: a quoted-delimiter heredoc whose last body line ends in an escaped backslash reads as today, and a governed command after it stays recognized | P1-T1, P1-T2, P1-T4 | TEST: LC-16, GC-08
- R-021 | Nested shell payloads follow R1 when expanded | P1-T1, P1-T4 | TEST: LC-17, LC-18
- R-022 | AC-16: the existing suite passes with no existing test file changed | P2-T2, P2-T5 | NO-TEST: a property of the full run and the branch diff, recorded in `pester-full` and `change-scope` evidence
- R-023 | AC-17: the copies are identical and have at most 500 lines | P1-T4 | TEST: `keeps the Claude and Codex copies of <Helper> byte-identical`, `test_bundled_claude_payload_contains_all_repo_runtime_contracts`, `parse-checks each root and bundled hook and keeps every file within 500 lines`
- R-024 | AC-17: the help states R1 to R3 | P1-T4, P2-T7 | NO-TEST: help prose has no executable behavior; the self-review records the inspection
- R-025 | AC-18: line coverage threshold, no drop, and changed-line coverage | P2-T4 | NO-TEST: a measurement of the gate run, recorded in `coverage-delta` evidence
- R-026 | AC-19: no production file changes outside the listed copies | P2-T5 | NO-TEST: a property of the branch diff, recorded in `change-scope` evidence
- R-027 | AC-20: required CI checks pass on the pull request head | P2-T6 | NO-TEST: observable only in CI; pending for the orchestrator
- R-028 | AC-5, R3, R5: text that holds `<<` keeps today's join for every run length, break, quoting, and with a word-start `#` also present | P1-T1, P1-T4 | TEST: LC-19
- R-029 | AC-15: each heredoc control text is denied with the unfixed and with the fixed reader in both runtimes | P1-T2, P1-T3, P1-T4 | TEST: GC-11, GC-12
- R-030 | AC-21: no text whose governed command runs loses its denial, and each lost kind is listed with its reason | P1-T5 | NO-TEST: a comparison with the unfixed reader, which is absent after the fix; recorded in `reader-comparison` evidence

## Write Set

- `.claude/hooks/hook-command-payload.ps1` (modify)
- `.codex/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` (create)
- `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` (create)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could report the unchanged join in text that holds `<<`, or a remaining fallback reading, as a gap. The spec requires the first in R3 and lists both under Follow-ups as out of scope, and P2-T7 cites those sections.
- Coverage: the `<<` branch, the `#` branch, or the unclosed-quote alternative could stay uncovered in one runtime. LC-08 to LC-13 and LC-19 run each branch in both runtimes, and P2-T4 reads every changed line.
- Mirror parity: a copy could be missed or differ. P1-T4 copies the formatted file and compares hashes, and the identity and bundle contract tests run in P1-T6, P2-T2, and P2-T3. No fact in the execution-environment brief changes, so no brief update is needed.
- File size: the Codex contract test fails above 500 lines and the file has 484. The change adds at most 16 net lines including help, and P1-T4 checks the count.
- Test isolation: a gate test could read a live checkpoint or the main checkout. Mocks are registered after dot-sourcing in each `Describe`, the leak scan runs in P1-T6, and the parallel gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix. Jest is not used.
- CI-only behavior: checkout line endings or Windows paths could alter a case. Every break is an escape sequence, no fixture file is used, paths are only text, and AC-20 stays pending until the Windows and Linux jobs pass.
- Evidence: a case that was already denied would prove nothing. P1-T3 requires every marked ID to fail and every control to pass on the unfixed reader, and the spellings are those the spec lists as admitted today. A correct denial could also be lost where no test looks; P1-T5 compares both readers and stops execution on such a loss.
