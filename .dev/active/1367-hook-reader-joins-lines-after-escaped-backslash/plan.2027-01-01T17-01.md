# hook-reader-joins-lines-after-escaped-backslash (Plan)

- **Issue:** #1367
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Draft
- **Version:** 2.0 (supersedes `plan.2027-01-01T14-28.md`, which stays unchanged as history)
- **Work Mode:** full-bug
- **Requirements source:** `spec.md` in this folder, version 0.4 (AC-1 to AC-37)
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

Notation follows the spec: `BS`, `LF`, `CRLF`, "run", "today". `FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`. "The measurement" is `FEATURE/evidence/other/multi-merge-and-crlf-measurement.2027-01-01T21-56.md`. "The old plan" is the superseded plan.

Tool routes, launchers, the batch budget, and command-text restrictions are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. A missing required artifact blocks completion.

## Base

This work is committed and pushed. It is the starting state and is not repeated.

- The static baseline, the CI Pester baseline, and the tier record are under `FEATURE/evidence/baseline/`. They describe the merge base and stay valid.
- The reader fix for LF is in all four copies. Both branch test files exist: `LC-01` to `LC-19` and `GC-01` to `GC-12`.
- `FEATURE/evidence/regression-testing/fail-before.2027-01-01T20-46.md` is the recorded failing run for AC-13. `FEATURE/evidence/other/task-check.P1-T4.2027-01-01T20-58.md` is the last green check.

## Scope Decisions

- **PowerShell** is the only language that changes. It gets the phase gate and the final QA loop with coverage.
- **Python** has no changed file, so CI runs the full pytest suite. The **pytest selection** is these five files under `tests/scripts/dev_tools/`, which read the changed copies: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, and `test_push_down_pack_manifest_dependency_closure.py`.
- **Pester selection** of every task check after a production edit, and of the phase gate. It is the union of:
  - the six branch test files of `## Write Set`;
  - under `tests/scripts/claude-hooks/`: `enforce-epic-merge-gate*.Tests.ps1`, `EpicMergeGateDirectPlanner.Observation.Tests.ps1`, `enforce-docs-complete-gate*.Tests.ps1`, `enforce-pr-author-*.Tests.ps1`, and `hook-command-*.Tests.ps1`;
  - under `tests/scripts/codex-hooks/`: `enforce-epic-merge-gate*.Tests.ps1`, `hook-command-*.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, and `legacy-codex-hook-contracts.Tests.ps1`;
  - every other `*.Tests.ps1` under `tests/scripts/` whose text names one of the five changed files, or names `hook-command-invocation.ps1`, and every test of the preimplementation gate. The executor finds them by search and lists them in the task check.
- **Not writable:** `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`, `EpicMergeGateDirectPlanner.Cases.Helpers.ps1`, `EpicMergeGateDirectPlanner.Observation.Tests.ps1`, and `hook-command-parser.AcceptanceCases.Tests.ps1` in the same folder, and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`. If one of them fails, execution stops and is reported. The #1331 route is not weakened.
- **Disposition of other existing tests.** If an existing test outside that list asserts that a text G1 to G4 deny is admitted, only the expected value of that row is updated, and the test, the text, the rule, and the reason are recorded in the task check. A failure of any other kind is a defect in the change and is fixed in the production code.
- **Wording in commands.** A live hook refuses a Bash command line that contains merge or pull request wording. Such text stays in files written with the Write or Edit tool, including commit messages, probe text, and search patterns. A refused step is never retried another way; it is reported.
- No settings, permission, registration, manifest, dependency list, skill, rule, `CLAUDE.md`, or `AGENTS.md` file changes.

## Design

- **Reader (R3, R4).** In `ConvertTo-CommandLineNormalizedText`, the condition that selects today's join becomes true also when a backslash stands directly before CRLF in the raw text. Nothing else in the function body changes. The `.DESCRIPTION` states R1 to R3 as in spec version 0.4. The file has 498 lines and may have at most 500.
- **G1 and G2.** New function `Get-EpicMergeGateMultipleActionDecision` and two script patterns in `enforce-epic-merge-gate-command.ps1`. The reference form is under `## Measured code` of the measurement. Three differences are required:
  - it returns the G2 reason when the merge cannot be read, and the G1 reason when the count is above one; the measured form returned one reason;
  - each reason has the prefix that the spec states and tells the reader to submit each merge as its own command (G1) or to write the merge plainly (G2);
  - the patterns stand after `$script:EpicMergeGateMutationNames`, which they read.
- **Call sites of G1 and G2.** The review guard keeps its own reasons, so each call follows it.
  - Claude gate, `Invoke-EpicMergeGateDecision`: at the end of the out-of-scope branch before its allow, and in scope after the shape, review, and regeneration decisions and before every later allow. The file has 500 lines. Each added line is offset in the same file by compacting a statement or comment without a behavior change.
  - Codex gate, `Invoke-CodexEpicMergeDecision`: after the review shape decision and before the out-of-scope return. The file has 475 lines.
- **G3.** In `Get-EpicMergeGateDirectMergeDecision`, after the unchanged first evaluation: when the leg does not apply and the text holds more than one `git merge` or `git pull`, evaluate each further one alone, and the first that applies decides. The measurement holds the reference form, with one required difference:
  - a merge or pull that has the same target as the first evaluated one is skipped. Two have the same target only when both targets are unreadable, or when both are readable and their ordered lists of raw `-C` values are equal by ordinal comparison; two empty lists are equal. Every other pair is evaluated, also when the two paths could resolve to one folder. A target is unreadable when `Get-EpicMergeGateDirectTargetRoot` returns `$null`. It is called with one fixed, rooted placeholder session root, only to test readability; the path it returns is never compared. The comparison calls no seam.
  - The skip never changes the result: equal raw lists resolve to one target under every session root, and two unreadable targets take the same stage T path. The first evaluation already judged every merge in the text against that target. Resolved placeholder paths cannot show this: under a shallow root, `../int` and `/int` both give `/int`, but under `/a/b/c` the first gives `/a/b/int`.
  - Reason: entry `A-SW-30` of `tests/fixtures/epic_merge_gate_direct/decision-table.json` holds two allowlisted merges of one target and asserts one listing call and one session root call. The measured form repeats both calls and would fail that row.
- **G4.** New function `Get-PrAuthorMultipleCommandReason` in `enforce-pr-author-skill.ps1`, called when `Get-PrAuthorBypassReason` returns nothing. The measurement holds the reference form. The reason says that each command must be submitted on its own, and the help block lists the new case.
- Reference forms may be restyled for the analyzer without a behavior change. No helper file is added.

### Test identifiers

Every `It` title starts with its ID. Every line break is an escape sequence. Each `Describe` dot-sources its hook in `BeforeAll` and then registers its mocks. Every `gh`, `git`, session root, target resolver, allowance, and checkpoint reader is mocked; no test starts a governed command, reads live state, or creates a file. `both` means the Claude and the Codex copy.

| ID | File | Content | Runtimes |
|---|---|---|---|
| `LC-20` | branch reader tests | Today's output for every text with a backslash directly before CRLF, for runs of one to four, unquoted, in double quotes, in single quotes, with a word-start `#`, and after an unclosed quote | both |
| `LC-21` | branch reader tests | Today's output for texts that mix runs before LF and before CRLF, in both orders and in the contexts of `LC-20` | both |
| `GC-13` | branch gate tests | `Test-ImplementationCommand` is true for P8 | both |
| `MM-01` | merge gate tests | Two actions of every kind of AC-22, with 99 proven | both |
| `MM-02` | merge gate tests | Merges of 99 and 12 in both orders with each of the 12 separators of G1 | both |
| `MM-03` | merge gate tests | Two merges in each wrapped form of G1 | both |
| `MM-04` | merge gate tests | A merge with a `--disable-auto` command in both orders | both |
| `MM-05` | merge gate tests | The remaining G1 rows of Commands newly denied, including two proven merges | both |
| `MM-06` | merge gate tests | The three G2 texts of AC-30, with the G2 prefix | both |
| `MM-07` | merge gate tests | N1, N3, N4, M1, and M3 are denied | both |
| `MM-08` | merge gate tests | Control: every merge gate row of Commands that stay admitted | both |
| `MM-09` | merge gate tests | Control: under `review_mode` concurrent, two merges keep the `REVIEW_GATE_` reason | both |
| `DM-01` | direct tests | Each G3 text of Commands newly denied, and the collision row `git -C ../int merge x; git -C /int merge --no-ff <sha>` with session root `/a/b/c`, and the unreadable row `git -C /plain merge x; git -C $B merge y` with session root `/int`, is denied with the reason prefix of the direct leg, by the leg and by the full gate | both |
| `DM-02` | direct tests | Control: each direct leg row that stays admitted; the leg does not apply and the full gate admits | both |
| `DM-03` | direct tests | Control: two merges of one target, and the two unreadable targets of `git -C $A merge x; git -C $B merge y` with a session root on a feature branch, make one listing call and one session root call | both |
| `PA-01` | author tests | Each G4 text, also with `BS BS LF`, is denied with the G4 prefix when the first command alone is admitted | Claude |
| `PA-02` | author tests | Control: each row that stays admitted, and each single command used in `PA-01` on its own | Claude |
| `PA-03` | author tests | A G4 pair whose second command is not structural is counted by its words and denied | Claude |

`MM-01` to `MM-05` assert the G1 prefix and that the reason says each merge must be its own command. Where G2 also applies, the spec accepts either prefix, and the row names the prefix observed. The session state is an epic checkpoint that records pull request 99 as green and nothing for 12.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the baseline figures of the changed files in `FEATURE/evidence/baseline/changed-file-coverage.<timestamp>.md`
  - Take them from `FEATURE/evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md`; run no suite. Cover the measured `.claude/hooks/` and `.codex/hooks/` copies of the five changed files.
  - Acceptance: the artifact names the source `ci-merge-base`, the repo-wide line coverage, and one line-coverage figure for each of the nine measured copies, and cites the reused static baseline and tier record.

### Phase 1 — Regression Tests and Fix

- [x] [P1-T1] [expect-fail] Extend the CRLF cases in `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` and `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`
  - Move the CRLF rows of `LC-01` to `LC-13` and `LC-18` into `LC-20` with today's output as the expected value. Those IDs keep their LF rows. Add `LC-21` and `GC-13`, include `LC-20` and `LC-21` in the idempotency rows of `LC-14`, and keep the CRLF row without a backslash in `LC-15`. Update the file help.
  - The expected value of each row is composed as in `LC-19`: no reader call and no regular expression computes it.
  - Acceptance: each context of `LC-20` has rows for one to four backslashes, and both files have at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T2] [expect-fail] Create the Claude merge gate tests `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` and update the contradicting rows
  - Write `MM-01` to `MM-09` against `Invoke-EpicMergeGateDecision`, with the mocks of `enforce-epic-merge-gate.ReviewGuard.Tests.ps1`.
  - Six rows of `Get-EpicMergeGateReviewShapeRow` in `tests/scripts/claude-hooks/EpicMergeGateReview.Cases.Helpers.ps1` assert that two merges are admitted without the review key: `nokey-chain-semicolon`, `nokey-chain-and`, `nokey-chain-or`, `nokey-chain-background`, `nokey-chain-newline`, and `nokey-chain-second-bare`. Change only their expected value, to `EPIC_MERGE_GATE_MULTIPLE_ACTIONS`. The Claude and Codex review suites both run them.
  - `RG-GATE-TOKEN-LEADS-EVERY-DENY` in `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` asserts a `REVIEW_GATE_` reason for every denied row. Change only its row selection, to rows whose expected code starts with `REVIEW_GATE_`, so that it covers the same rows as today.
  - Acceptance: every ID has its rows, the six rows and the selection are the only edits to existing tests, and the new file has at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T3] [expect-fail] Create the Codex merge gate tests `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1`
  - Write `MM-01` to `MM-09` against `Invoke-CodexEpicMergeDecision`, with the mocks of `tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1`. An allow is `$null`.
  - Acceptance: the texts equal those of P1-T2 for each ID, and the file has at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T4] [expect-fail] Create the direct leg tests `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`
  - Write `DM-01` to `DM-03` with one `Describe` for each runtime copy, and the seams of the `enforce-epic-merge-gate-direct.Tests.ps1` file of that runtime. The mocked listing holds a worktree on a feature branch and one on a fast-mode integration branch.
  - All full-gate rows are in this file, not in the `MM-` files. Each `Describe` dot-sources the `enforce-epic-merge-gate.ps1` of its runtime, which loads the leg, and calls `Invoke-EpicMergeGateDecision` or `Invoke-CodexEpicMergeDecision`.
  - The listing of the `DM-01` collision row holds `/a/b/c` and `/a/b/int` on feature branches and `/int` on the integration branch, so the first merge alone is not denied and the second alone is.
  - Acceptance: every ID has its rows for both copies, the collision row has a leg row and a full-gate row for each copy, and the file has at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T5] [expect-fail] Create the author gate tests `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1`
  - Write `PA-01` to `PA-03` against `Invoke-PrAuthorSkillDecision`, with the mocks of the `allowed commands` context of `enforce-pr-author-skill.Tests.ps1`, so that the first command of each pair is admitted alone.
  - Acceptance: every ID has its rows, and the file has at most 500 lines and no formatter change or analyzer finding.
- [x] [P1-T6] Record the failing run in `FEATURE/evidence/regression-testing/fail-before-gate-rules.<timestamp>.md`
  - Run the two extended files, the four new files, and the two review suites before any production edit of this plan. Record `ExpectedExitCode:` equal to the non-zero launcher exit code.
  - List the failing titles for each ID. List as named controls every row that already passes, including each pair that today's code denies.
  - Acceptance: for G1, G2, G3, and G4, and for the even runs of `LC-20`, `LC-21`, and for `GC-13`, at least one row fails, and every failure is on an assertion. All four `DM-01` collision rows fail. `MM-08`, `MM-09`, `DM-02`, `DM-03`, and `PA-02` pass in full. A control that fails on its assertion stops execution and is reported.
- [x] [P1-T7] Apply the CRLF rule to `ConvertTo-CommandLineNormalizedText` in `.claude/hooks/hook-command-payload.ps1` and its three copies
  - Edit as `## Design` states, format, then copy the file byte for byte to the other three paths in `## Write Set`.
  - Acceptance: the four files have one hash and at most 500 lines, the help states R1 to R3, every `LC-` and `GC-` test passes, and the task check over both selections fails only for named rows of `MM-`, `DM-`, `PA-`, and the six rows of P1-T2.
- [x] [P1-T8] Apply G1 and G2 in `.claude/hooks/enforce-epic-merge-gate-command.ps1` and its three copies, and in `.claude/hooks/enforce-epic-merge-gate.ps1`, `.codex/hooks/enforce-epic-merge-gate.ps1`, and their bundle copies
  - Add the function and patterns to the command helper, and the calls to both gates, as `## Design` states. Copy the helper to all four directories and each gate to its own bundle.
  - Apply the disposition rule to any further `nokey-` row that fails. A row whose text meets the G2 condition of the spec, such as a subcommand held in a variable, takes the expected value `EPIC_MERGE_GATE_UNREADABLE_ACTION`. Any other failing row is a defect in the change.
  - Acceptance: the helper copies have one hash, each gate equals its bundle copy, both gates have at most 500 lines, every `MM-` test and both review suites pass, and the task check over both selections fails only for named rows of `DM-01` (leg and full gate), `PA-01`, and `PA-03`.
- [x] [P1-T9] Apply G3 in `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and its three copies
  - Skip a further merge or pull only when both targets are unreadable, or both are readable and their ordered raw `-C` lists are equal by ordinal comparison, as `## Design` states. Evaluate every other one.
  - Acceptance: the four files have one hash and fewer than 700 lines, every `DM-` test passes, including the four `DM-01` collision rows, every row of both direct decision tables passes with its recorded call counts, the #1331 tests pass unchanged, and the task check over both selections fails only for named rows of `PA-01` and `PA-03`.
- [x] [P1-T10] Apply G4 in `.claude/hooks/enforce-pr-author-skill.ps1` and its Claude bundle copy
  - Acceptance: both files have one hash and at most 500 lines, every `PA-` test passes, and the task check over both selections has zero failures.
- [x] [P1-T11] Compare the decisions of today's code and the final code and record `FEATURE/evidence/other/decision-comparison.<timestamp>.md`
  - Commit the tasks above first. The final side is the committed hook files. The unfixed side is a copy of them under `SCRATCH` in which the five changed files come from the merge base of `origin/main` and `HEAD`. Both runtimes are compared.
  - Functions: the gate table and the consumer table of the old plan (headings `Gate table for P1-T2` and `Consumer table for P1-T5`), and the full decisions of the merge gate and the direct leg in both runtimes and of the author gate on Claude.
  - Texts: every text of the spec tables; the seeded sets, seeds, and wrapper forms of `FEATURE/evidence/other/reader-variant-measurement.2027-01-01T20-23.md`; the sets named in section 1 of the measurement; the single commands; and pairs of commands with each of the 12 separators. Each function gets at least 5000 seeded texts per runtime, with runs of one to four backslashes before LF and CRLF. Record seeds and counts.
  - Name N1, N3, N4, M1, M3, and P8. Expected final results in both runtimes: the first five are denied by the full merge gate, and P8 is recognized by `Test-ImplementationCommand`.
  - Limits: probes call decision functions only, with `PATH` emptied and no governed command, `git`, or `gh` started. At most two processes run at a time, each under `nice -n 15` and for about one minute; a larger set is split by seed. Probe text and scripts are files under `SCRATCH`, written with the Write tool. The preparation files there (`x-gates.ps1`, `x-probe.ps1`, `x-case.ps1`, `x-cmp.py`, `x-judge.py`, `y-multi.ps1`, `y-pairs.ps1`, `y-full.ps1`, and `y-direct.ps1`) may be reused when present and are rebuilt from this description when absent.
  - Storage: the session scratch folder is held in memory. A comparison tree under `SCRATCH` holds only the hook and library folders that a probe reads (`.claude/hooks`, `.claude/lib`, `.codex/hooks`, and `.codex/lib` when present), never `.dev/` or a full repository copy. A full copy, if one is needed, goes to `~/.cache/drm-session-scratch/issue-1367/`, which also holds the earlier full copies. Nothing there is deleted.
  - For each text that changes from denied to allowed, decide whether it contains a command that runs and that its gate denies on its own in the same state. Use the dash, bash, and PowerShell readings recorded as measured.
  - Stop condition: if one such text exists, stop, write `FEATURE/evidence/other/safety-stop-comparison.<timestamp>.md`, and report. Otherwise list each kind of lost denial with its count and the reason why the denial was incorrect.
  - Acceptance: every function and runtime has recorded counts, every lost denial has a kind and a reason, and the stop condition did not occur. A later change to a production file repeats this task.
- [x] [P1-T12] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, then both selections. Restart after any failure or rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

### Phase 2 — Final QA and Handoff

- [x] [P2-T1] Run the final PowerShell format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Acceptance: the formatter changes no file, shown by equal hashes before and after for the PowerShell files in `## Write Set`, and the analyzer reports zero findings. A rewrite or finding restarts Phase 2 here.
- [x] [P2-T2] Run the full Pester suite with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md`
  - Record the pass and fail counts, repo-wide and per-file line coverage, and the `### Runtime Tiers` evidence fields. Acceptance: zero failures. A failure is fixed and Phase 2 restarts at P2-T1.
- [x] [P2-T3] Run the pytest selection and record `FEATURE/evidence/qa-gates/pytest-contracts.<timestamp>.md`
  - Acceptance: zero failures in the five files. A failure is fixed and Phase 2 restarts at P2-T1.
- [ ] [P2-T4] Verify the coverage of every changed production file and record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read `artifacts/pester/powershell-coverage.xml` of the P2-T2 run for the nine measured copies. State the P0-T1 baseline, the post-change figure, and the changed-line coverage of each.
  - Acceptance: each copy has at least 85% line coverage and every changed executable line is covered. The baseline is a CI run, so the drop comparison is made CI to CI at S9 and is recorded as pending.
- [ ] [P2-T5] Verify the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - List the committed changes since the merge base of `origin/main` and `HEAD`, and the uncommitted and untracked files.
  - Acceptance: outside `FEATURE/` and `.claude/agent-memory/`, the list equals the files in `## Write Set`, apart from an existing test updated under the disposition rule and recorded with its reason. No not-writable file is in it.
- [ ] [P2-T6] Check off the verified criteria in `FEATURE/spec.md`
  - Acceptance: each checked criterion has passing evidence on disk. AC-20 stays unchecked and is reported as pending CI. AC-18 stays unchecked with the same report while its drop comparison is pending.
- [ ] [P2-T7] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base. Include the `Superseded statements` and `Multi-runtime edge values` rows, and record selector names only.
  - Acceptance: every checklist item has a PASS or N/A row. A FAIL is fixed, the QA loop is run again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-1, AC-2, R1: LF runs join by parity when unquoted | P1-T1, P1-T7 | TEST: LC-01, LC-02, LC-03
- R-002 | AC-3, R1: LF runs inside double quotes follow parity | P1-T1, P1-T7 | TEST: LC-04, LC-05
- R-003 | AC-4, R2: a closed single-quoted span is unchanged, and a quoted or escaped quote opens none | P1-T1, P1-T7 | TEST: LC-06, LC-07
- R-004 | AC-5, R3: text with the heredoc operator keeps the join of today | P1-T7 | TEST: LC-19
- R-005 | AC-5, R3, R4: text with a backslash before CRLF keeps the join of today in every context | P1-T1, P1-T7 | TEST: LC-20
- R-006 | AC-5, R4: mixed LF and CRLF text follows the CRLF rule as a whole | P1-T1, P1-T7 | TEST: LC-21
- R-007 | AC-5, R4: CRLF without a backslash triggers nothing | P1-T1, P1-T7 | TEST: LC-15
- R-008 | AC-5, R3: each word-start hash applies R1 to the whole text, and one inside a word does not | P1-T1, P1-T7 | TEST: LC-08, LC-09, LC-10
- R-009 | AC-6, R3: R1 applies after an unclosed quote and a closed span before it is unchanged | P1-T1, P1-T7 | TEST: LC-11, LC-12, LC-13
- R-010 | AC-7: an apostrophe in a heredoc body or comment hides no continued governed command | P1-T7 | TEST: GC-06
- R-011 | AC-8: the function is idempotent, also for CRLF and mixed rows | P1-T1, P1-T7 | TEST: LC-14
- R-012 | AC-9: null, empty, no-break, and brace output is unchanged | P1-T7 | TEST: LC-15
- R-013 | AC-10, AC-11, AC-12: each gate recognizes the governed second command, and the review binding returns no number | P1-T7 | TEST: GC-01, GC-04, GC-05
- R-014 | AC-13: the failing run against the unfixed reader is recorded | P1-T6 | NO-TEST: the record exists as `fail-before.2027-01-01T20-46.md`; P1-T6 adds the run for the later rules
- R-015 | AC-14, R5: PowerShell payloads are recognized | P1-T7 | TEST: GC-07, GC-10
- R-016 | AC-15: continued commands stay denied, ungoverned controls do not match, and the heredoc controls stay denied | P1-T7 | TEST: GC-02, GC-03, GC-08, GC-09, GC-11, GC-12
- R-017 | Nested shell payloads follow R1 when expanded | P1-T7 | TEST: LC-17, LC-18
- R-018 | AC-16: the full suite passes and existing tests change only under the disposition rule | P2-T2, P2-T5 | NO-TEST: a property of the full run and the branch diff, recorded in `pester-full` and `change-scope` evidence
- R-019 | AC-17: copies are identical and within their line limits | P1-T7, P1-T8, P1-T9, P1-T10 | TEST: `keeps the leg below 700 lines (AC-19)`, `test_bundled_claude_payload_contains_all_repo_runtime_contracts`, `parse-checks each root and bundled hook and keeps every file within 500 lines`
- R-020 | AC-17: the reader help states R1 to R3 | P1-T7, P2-T7 | NO-TEST: help prose has no executable behavior; the self-review records the inspection
- R-021 | AC-18: line coverage threshold, no drop, and changed-line coverage | P0-T1, P2-T4 | NO-TEST: a measurement of the gate run, recorded in `coverage-delta` evidence
- R-022 | AC-19: no production or configuration file changes outside the listed copies | P2-T5 | NO-TEST: a property of the branch diff, recorded in `change-scope` evidence
- R-023 | AC-20: required CI checks pass | P2-T6 | NO-TEST: observable only in CI; pending for the orchestrator
- R-024 | AC-21: no text whose governed command runs loses its denial, and each lost kind has a reason | P1-T11 | NO-TEST: a comparison with code that is absent after the change, recorded in `decision-comparison` evidence
- R-025 | AC-22, G1: every kind of action counts, including two mutation fields in one call | P1-T2, P1-T3, P1-T8 | TEST: MM-01
- R-026 | AC-23, G1: order and separator do not matter | P1-T2, P1-T3, P1-T8 | TEST: MM-02
- R-027 | AC-24, G1: wrapping does not matter | P1-T2, P1-T3, P1-T8 | TEST: MM-03
- R-028 | AC-25, G1: a disable-auto command counts when another action is in scope | P1-T2, P1-T3, P1-T8 | TEST: MM-04
- R-029 | AC-26, G1: the reason has its prefix and says each merge must be its own command | P1-T2, P1-T3, P1-T8 | TEST: MM-01, MM-02, MM-03, MM-04, MM-05
- R-030 | AC-27: the review guard keeps its reasons | P1-T2, P1-T3, P1-T8 | TEST: MM-09, RG-SHAPE-SECOND-NUMBER-ITEM-CARRIES-KEY
- R-031 | AC-28: single merges and the other listed texts stay admitted | P1-T2, P1-T3, P1-T8 | TEST: MM-08
- R-032 | AC-29: each G1 row of the newly denied table is denied | P1-T2, P1-T3, P1-T8 | TEST: MM-04, MM-05
- R-033 | AC-30, G2: an unreadable merge is denied with its own reason | P1-T2, P1-T3, P1-T8 | TEST: MM-06
- R-034 | G2: a structural merge without a number is not affected | P1-T2, P1-T3, P1-T8 | TEST: MM-08
- R-035 | AC-31, G3: a second direct merge of another target is evaluated and denied, also when a relative and an absolute -C collide under a shallow root | P1-T4, P1-T9 | TEST: DM-01
- R-036 | AC-32, G3: the listed direct texts stay admitted | P1-T4, P1-T9 | TEST: DM-02
- R-037 | G3: the first evaluation and the recorded seam calls are unchanged, and only equal raw -C lists or two unreadable targets are skipped | P1-T4, P1-T9 | TEST: DM-01, DM-03, A-SW-30
- R-038 | AC-33: the planner fan-in tests pass unchanged | P1-T9, P2-T5 | TEST: K3-TWO-MERGES and the other rows of both `enforce-epic-merge-gate-direct-planner.Tests.ps1` files
- R-039 | AC-34, G4: two commands with a create or a body are denied | P1-T5, P1-T10 | TEST: PA-01
- R-040 | G4: a command that is not structural is counted by its words | P1-T5, P1-T10 | TEST: PA-03
- R-041 | AC-35, G4: the listed author texts stay admitted | P1-T5, P1-T10 | TEST: PA-02
- R-042 | AC-36: N1, N3, N4, M1, and M3 are denied and P8 is recognized | P1-T1, P1-T2, P1-T3, P1-T7, P1-T8 | TEST: MM-07, GC-13
- R-043 | AC-37: the failing run without each gate rule is recorded | P1-T6 | TEST: MM-01, MM-06, DM-01, PA-01
- PF-001 | G3: a readable and an unreadable target are never skipped, and two unreadable targets are | P1-T4, P1-T9 | TEST: DM-01, DM-03

## Write Set

- `.claude/hooks/hook-command-payload.ps1` (modify)
- `.claude/hooks/enforce-epic-merge-gate-command.ps1` (modify)
- `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `.claude/hooks/enforce-pr-author-skill.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-command.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1` (modify)
- `.codex/hooks/hook-command-payload.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-command.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-command.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` (create)
- `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (create)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` (create)
- `tests/scripts/claude-hooks/EpicMergeGateReview.Cases.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` (modify)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could report the changed `nokey-` rows as weakened tests, or the kept CRLF join as a gap. P1-T2 names the rows and the rule, the spec lists the CRLF reading as a follow-up, and P2-T7 cites both.
- Coverage: a branch such as the written-word count or the repeated direct evaluation could stay uncovered in one runtime. The `MM-` and `DM-` rows run both copies, `PA-03` covers the word count of G4, and P2-T4 reads every changed line.
- Mirror parity: one of 18 copies could be missed. Each production task compares hashes, and the identity and bundle contract tests run in every task check, P1-T12, P2-T2, and P2-T3. No fact in the execution-environment brief changes, so no brief update is needed.
- File size: the Claude gate has no spare line and the reader has two. P1-T7 to P1-T10 check the counts, and every added line in the Claude gate is offset there without a behavior change.
- Test isolation: a gate test could read a live checkpoint or call a live tool. Every seam is mocked after dot-sourcing and the leak scan runs in P1-T12. The parallel gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix. Jest is not used.
- CI-only behavior: checkout line endings or Windows paths could alter a case. Every break is an escape sequence, paths are only text, and AC-20 stays pending until the Windows and Linux jobs pass.
- Evidence: a pair that is already denied proves nothing, and a correct denial could be lost where no test looks. P1-T6 names every row that passes before the change, and P1-T11 compares full decisions and stops execution on such a loss.
