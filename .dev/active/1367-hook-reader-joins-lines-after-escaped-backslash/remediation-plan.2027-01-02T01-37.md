# hook-reader-joins-lines-after-escaped-backslash (Remediation Plan, Cycle 1)

- **Issue:** #1367
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Work Mode:** full-bug
- **Remediation mode:** design
- **Input:** `remediation-inputs.2027-01-02T01-37.md` (findings F1 and F2)
- **Requirements source:** `spec.md` in this folder, version 0.5
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

`FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`. `BS`, `LF`, `/int`, and `/plain` have the meaning that `spec.md` gives them. "The finished plan" is `plan.2027-01-01T17-01.md`; it stays unchanged. "The direct helper" is `enforce-epic-merge-gate-direct.ps1`.

Tool routes, command-text restrictions, and the batch budget are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Scope

- The base is the branch with main merged into it, including #1298 and #1370. Scope and comparison use the merge base of `origin/main` and `HEAD`.
- Production change: the four copies of the direct helper. No other production file changes.
- **Not writable:** the five files that `spec.md` lists under Existing test files, and every other test file of `main`. If a planner fan-in test of #1331 fails, execution stops and reports it.
- No settings, registration, manifest, skill, rule, `CLAUDE.md`, or `AGENTS.md` file changes.
- Governed command text stays in test files and in script files under `SCRATCH`. A live hook refuses it in a command line. A refused step is reported and is not retried in another way.
- **Pester selection** of each task check and of the phase gate:
  - `enforce-epic-merge-gate*.Tests.ps1` under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`, which includes the two new files;
  - under `tests/scripts/claude-hooks/`: `hook-command-consumers.Issue1367.Tests.ps1` and `enforce-gate-suites.EpicStateIsolation*.Tests.ps1`. The discovery suite among the latter finds suites by listing the folder, so it also checks the new files. `EpicMergeGateDirectPlanner.Observation.Tests.ps1` belongs to #1307 and is not on this branch yet; it is added when a later merge of main brings it;
  - under `tests/scripts/codex-hooks/`: `cross-tree-helper-identity.Tests.ps1` and `legacy-codex-hook-contracts.Tests.ps1`;
  - under `tests/scripts/claude-runtime/`: `fast-mode-skill-contract.Tests.ps1`, `epic-plan-fan-in-skill-contract.Tests.ps1`, and `hook-dependency-guard-completeness.Tests.ps1`.
- **pytest selection:** the five push-down contract files that the finished plan names under `## Scope Decisions`.

## Design

- **F1.** Only `Get-EpicMergeGateDirectMergeDecision` changes, with its help text.
  - Build the `push` entry of `$invocations` from the pushes for which `Test-EpicMergeGateDirectMainPush` is true. The stage function uses only these pushes, so its first evaluation does not change, and the separate `$mainPush` statement is no longer needed.
  - Add these pushes to the action list of the existing repeat loop, after the merges and the pulls. The first action of the list is then the one whose target the first evaluation used, also when the text holds pushes only.
  - Keep the skip of an action with the same target key as the first one. The skip is safe for a push too: if the first evaluation does not apply, a push to main with the same target does not apply either, because the epic of that target is not in fast mode, is not found, or the target cannot be read.
  - `Get-EpicMergeGateDirectStageDetail` and the planner helper do not change. A push that is evaluated alone never reaches the planner route and is never admitted by the leg.
  - The helper has 693 lines and must stay below 700. Help and code are compacted without a change of behavior where needed.
- **Existing tests that assert this function.** All stay unchanged and must pass: both `enforce-epic-merge-gate-direct.Tests.ps1` files with every entry of `tests/fixtures/epic_merge_gate_direct/decision-table.json`, `enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, the direct-planner suites, and `enforce-epic-merge-gate-direct.Parity.Tests.ps1`. In each fixture entry that holds a push to main and a merge, both have one target and the first evaluation already denies.
- **F2.** See P1-T4.

### Test identifiers

Each `It` title starts with its ID. Both files hold the same texts for each ID. The listing holds a session worktree on `main`, `/plain` on a feature branch, and `/int` on a fast-mode integration branch. Every line break is an escape sequence.

| ID | Content |
|---|---|
| `DP-01` | The leg and the full gate deny each text below with the direct prefix followed by `stage X (main push)` |
| `DP-02` | Control: the leg does not apply and the full gate admits. A push of a feature branch from `/plain` before and after a merge in `/plain`; a push of the integration branch from `/int` beside a merge in `/plain`; a push to main from `/plain` beside a merge in `/plain` |
| `DP-03` | Control: one listing call and one session root call for the feature-branch push from `/plain` beside a merge in `/plain`, and for the push to main from `/plain` beside a merge in `/plain`; two listing calls for `git -C /plain merge x; git -C /int merge origin/main; git -C /int push origin epic/demo-integration` |
| `DP-04` | Control: `git -C /int push origin HEAD:main` alone and `git -C /int merge --no-ff <sha>` alone are denied with the direct prefix, which shows that the mocks are effective |

Texts of `DP-01`, where P is `git -C /int push origin HEAD:main`:

1. P before and after `git -C /plain merge x`, and before and after `git -C /plain pull`, joined by `;`.
2. Text set 1 with `git -C /int push --all origin` in place of P.
3. P before and after `git -C $B merge y`, joined by `;`.
4. `git -C /plain push origin main; ` followed by P.
5. `git -C /plain merge x; git -C /int merge origin/main; ` followed by P.
6. P, then ` # note` BS BS LF, then the merge in `/plain`, and the same with the pull.
7. P, then ` -o x` BS BS LF, then the merge in `/plain`, and the same with the pull.
8. P, then ` 2> log` BS BS LF, then the merge in `/plain`, and the same with the pull.
9. Text 6 with `--all`, and text 6 with `git -C $B merge y` as the second command.

The admissible fast-mode merge alone is covered by entry `A-D1-1` of the decision table, in both existing direct suites, through the leg and the full gate.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the static baseline in `FEATURE/evidence/remediation-baseline/powershell-static.<timestamp>.md`
  - Run the formatter and the analyzer directly on the four copies of `.claude/hooks/enforce-epic-merge-gate-direct.ps1`, without writing. Record their hash and line count.
  - Run no test suite. Cite `FEATURE/evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md` and `FEATURE/evidence/baseline/changed-file-coverage.2027-01-01T22-25.md` as the Phase 0 baseline of this orchestration.
  - Acceptance: the artifact holds the formatter and analyzer results, one shared hash, the line count, and both citations.

### Phase 1 — Regression Rows, Correction, and Comparison

- [x] [P1-T1] [expect-fail] Create the push rows in `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MainPush.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-main-push.Tests.ps1`
  - Write `DP-01` to `DP-04` for the copy of each runtime. Use the seams, the baseline mocks, the interception probe, and the full-gate call of that runtime from `enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`. Register the baseline mocks in the outermost `BeforeAll`, and set row state in `BeforeEach` or in the `It`.
  - Tests create no file and start no process.
  - Acceptance: each file has every ID with all its texts, at most 500 lines, no formatter change, and no analyzer finding, and the isolation discovery suite passes for both files.
- [x] [P1-T2] [expect-fail] Record the failing run in `FEATURE/evidence/regression-testing/fail-before-main-push.<timestamp>.md`
  - Run both new files before any change of the direct helper. Record the non-zero launcher exit code and the same value as `ExpectedExitCode:`. List the failing titles of each runtime.
  - Acceptance: every `DP-01` row fails on its assertion in both runtimes, and every `DP-02`, `DP-03`, and `DP-04` row passes. Any other result stops execution and is reported.
- [x] [P1-T3] Apply the push evaluation in `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and its three copies
  - Edit as `## Design` states, format, and copy the file byte for byte to the other three paths in `## Write Set`.
  - Acceptance: the four files have one hash and fewer than 700 lines, there is no analyzer finding, every `DP-` test passes, and the task check over both selections has zero failures, with no existing test changed.
- [ ] [P1-T4] Repeat the direct-leg comparison and record `FEATURE/evidence/other/decision-comparison.<timestamp>.md`
  - **Sides.** The changed side is the set of hook folders in the worktree after P1-T3, identified by the hashes of the five files that this item changes. The unfixed side is a copy in which these five files come from the merge base of `origin/main` and `HEAD`. Both runtimes are compared, by the leg and by the full merge gate.
  - **State.** As in `DP-01`, with session roots on `main`, on `/plain`, and on `/int`. Define the replacements for the worktree listing, the session root, and the checkpoint readers after the hook is loaded, in the scope in which the leg resolves them.
  - **Positive controls.** Before any comparison, on both sides, in both runtimes, and for each session root under **State**, both texts of `DP-04` must be denied by the leg and by the full gate with the direct prefix, and the replaced listing must have been called. `git -C /plain merge x` alone must be admitted. The harness exits with a non-zero code and compares nothing if one control fails. Record each control with its decision and reason.
  - **Texts.**
    - Probes 1 to 12 of Appendix B of `FEATURE/policy-audit.2027-01-02T01-37.md`. Expected: on the unfixed side as the audit records for its merge base. On the changed side all twelve are denied.
    - Every ordered pair of the single commands below, with each of the 12 separators of G1 and with an even run at the end of a comment, after an option value, and after a redirection target. Single commands: pushes to main from `/int` and `/plain` in the forms `main`, `HEAD:main`, `--all`, and `--mirror`; a push of a branch other than main from each; and merges and pulls in `/int`, in `/plain`, and with an unreadable target, including an allowlisted source and a commit id.
    - At least 5000 seeded texts for each runtime, with runs of one to four backslashes before LF and CRLF, in which pushes, merges, and pulls occur. Seed 1367 is one of the seeds. Record seeds and counts.
  - **Other gates.** For each row of both tables in `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md`, except the two `direct` rows of its section 2, and for each gate and runtime of the further pair set that its section 2 describes below the table, state whether its harness had an effective positive control. A control is one governed text for which the function returns its strict value, or the gate denies with its own reason, on both sides and in the state of that comparison. For a function that returns a number, a path, an operand, or an index, the strict value is the value that its control text holds. A thrown error is not a control. Because a harness that always denies would also pass, name in addition one text of the same state that the gate admits or for which the function returns its other value, on both sides. Name both texts and their results. If this cannot be shown, also because the earlier harness is no longer present, repeat that comparison with a control and with at least 5000 seeded texts for each runtime.
  - **Lost denials.** List every text that changes from denied to allowed by kind, with its count and the reason why the denial was incorrect, by the rule that `spec.md` states for AC-21 under Boundaries and invariants.
  - **Stop condition.** If a text whose governed command runs loses its denial, stop, write `FEATURE/evidence/other/safety-stop-direct.<timestamp>.md`, and report.
  - **Limits.** Probes call decision functions only, with an empty `PATH`, and start no governed command, `git`, or `gh`. At most two processes run at a time, each under `nice -n 15`. Scripts and probe texts are files under `SCRATCH`; the earlier harness there may be reused after its controls pass.
  - **Replacement.** The new artifact states that it replaces the `direct` rows of section 2, and the direct-leg part of the pair set, of `decision-comparison.2027-01-01T23-55.md`, and names every other comparison that it repeats. The earlier file stays unchanged.
  - Acceptance: every control passed, every set has counts for each runtime, every row of the earlier tables and every gate of the further pair set has a stated control with its admitted counterpart or a repeated comparison, every lost denial has a kind and a reason, and the stop condition did not occur. A later change of a production file repeats this task.
- [ ] [P1-T5] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.R1-P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, then both selections. Restart after a failure or a rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

### Phase 2 — Final QA and Handoff

- [ ] [P2-T1] Run the final format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Run `Invoke-Formatter` and `Invoke-ScriptAnalyzer` directly on each PowerShell file in `## Write Set`, in addition to the repository-wide steps.
  - Acceptance: the hash of each file is equal before and after formatting, and the analyzer reports zero findings. A rewrite or a finding restarts Phase 2 here.
- [ ] [P2-T2] Run the full Pester suite with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md`
  - Use the launcher `pester` suite with `-DurationLimitMinutes 90`. Exit 75 is a queue timeout: record it and run again.
  - Record the pass and fail counts, the repository and per-file line coverage, and the `### Runtime Tiers` evidence fields.
  - Acceptance: zero failures. A failure is fixed and Phase 2 restarts at P2-T1; a fix in a production file first repeats P1-T4.
- [ ] [P2-T3] Verify the coverage of the changed files and record `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read `artifacts/pester/powershell-coverage.xml` of the P2-T2 run. State the baseline, the new figure, and the changed-line coverage for the nine measured copies that the finished plan covers, with the changed lines taken from the merge base.
  - Acceptance: each copy has at least 85% line coverage, no local figure is below its baseline, and every changed executable line is covered. The CI to CI comparison of AC-18 is recorded as pending.
- [ ] [P2-T4] Verify the copies and the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - Compare the four copies of `.claude/hooks/enforce-epic-merge-gate-direct.ps1` with `cmp`, and each other changed hook file with its copies. List the changes since the merge base of `origin/main` and `HEAD`, and the uncommitted and untracked files.
  - Acceptance: every `cmp` exits 0, the line limits of AC-17 hold, and outside `FEATURE/` and `.claude/agent-memory/` the list equals the `## Write Set` of the finished plan plus the two new test files. No not-writable file is in the list.
- [ ] [P2-T5] Check off the proven criteria in `FEATURE/spec.md`
  - Acceptance: AC-16, AC-17, AC-19, AC-21, AC-31, AC-32, AC-33, AC-37, and AC-38 are each checked only with passing evidence on disk. AC-18 and AC-20 stay open and are reported as pending CI.
- [ ] [P2-T6] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base. Include the `Superseded statements` and `Multi-runtime edge values` rows. Record selector names only.
  - State for F1 and F2 how each numbered required result of the remediation inputs is met.
  - Acceptance: every item has a PASS or N/A row. A FAIL is fixed, the QA loop is run again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

The rows cover the criteria that are open in this cycle and the rules that version 0.5 changes.

- R-001 | AC-31, AC-38, G3: a push to main from a fast-mode worktree is denied before and after a merge or a pull, with a named destination and with --all | P1-T1, P1-T3 | TEST: DP-01
- R-002 | AC-38, G3: the push is denied when the target of the merge cannot be read | P1-T1, P1-T3 | TEST: DP-01
- R-003 | AC-31, AC-38, G3: the second of two pushes to main is denied when the first is from a plain worktree | P1-T1, P1-T3 | TEST: DP-01
- R-004 | AC-38: an even run after a comment, an option value, or a redirection target does not hide the push | P1-T1, P1-T3 | TEST: DP-01
- R-005 | AC-31, G3: a further merge or pull stays evaluated and denied | P1-T3 | TEST: DM-01
- R-006 | AC-32, AC-38, G3: a push that is not to main, and the listed direct texts, stay admitted | P1-T1, P1-T3 | TEST: DP-02, DM-02
- R-007 | G3: the seam calls for texts without a push to main are unchanged, and an action of the same target may be skipped | P1-T1, P1-T3 | TEST: DP-03, DM-03, A-SW-30
- R-008 | G3: the first evaluation is unchanged | P1-T3 | TEST: every entry of the direct decision table in both `enforce-epic-merge-gate-direct.Tests.ps1` files
- R-009 | AC-38, G3: one admissible fast-mode merge alone is still admitted | P1-T3 | TEST: A-D1-1
- R-010 | AC-33, G3: the planner fan-in route is unchanged | P1-T3 | TEST: both `enforce-epic-merge-gate-direct-planner.Tests.ps1` files
- R-011 | AC-37: the push rows fail without the push evaluation | P1-T2 | TEST: DP-01
- R-012 | AC-17: the four copies are identical and below the line limit | P1-T3, P2-T4 | TEST: `keeps the four copies of the leg byte-identical (AC-4, AC-19)`, `keeps the leg below 700 lines (AC-19)`
- R-013 | AC-21: no text whose governed command runs loses its denial, and each comparison has an effective positive control | P1-T4 | NO-TEST: a comparison with code that is absent after the change, recorded in `decision-comparison` evidence; the controls themselves are also DP-04
- R-014 | AC-16: the full suite passes and no further test of main changes | P2-T2, P2-T4 | NO-TEST: a property of the full run and the branch diff
- R-015 | AC-18: coverage threshold, no drop, and changed-line coverage | P2-T3 | NO-TEST: a measurement of the gate run; the CI comparison is pending
- R-016 | AC-19: no other production or configuration file changes | P2-T4 | NO-TEST: a property of the branch diff
- R-017 | AC-20: required CI checks pass | P2-T5 | NO-TEST: observable only in CI, and owned by the orchestrator

## Write Set

- `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MainPush.Tests.ps1` (create)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-main-push.Tests.ps1` (create)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could find a push form that is still admitted, or a stale sentence in the spec. P1-T4 compares pushes in both orders with every separator, and P2-T6 checks superseded statements and each required result.
- Coverage: the changed loop could have an uncovered line in one runtime. Each runtime has its own `DP-` file, and P2-T3 reads every changed line.
- Mirror parity: one of four copies could be missed. P1-T3 compares hashes, the parity and bundle contract tests run in P1-T3 and P1-T5, and P2-T4 runs `cmp`. No fact in the execution-environment brief changes, so no brief update is needed.
- File size: the direct helper has six spare lines. The design replaces a statement and extends the existing loop, and the parity suite checks the limit.
- Test isolation: a new suite could miss a baseline mock, which the isolation discovery suite reports; it is in the selection. The parallel gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix. Jest is not used.
- CI-only behavior: line endings or Windows paths could alter a row. Every break is an escape sequence, paths are text only, and AC-20 stays open until the Windows and Linux jobs pass.
- Evidence: a harness could again report a gate that it does not reach. The controls of P1-T4 stop the harness before it compares, and each earlier gate needs a stated control or a repeated comparison.
