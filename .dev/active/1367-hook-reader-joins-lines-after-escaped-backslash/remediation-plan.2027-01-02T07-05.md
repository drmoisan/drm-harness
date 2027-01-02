# hook-reader-joins-lines-after-escaped-backslash (Remediation Plan, Fallback B)

- **Issue:** #1367 (stays open)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Work Mode:** full-bug
- **Remediation mode:** design
- **Input:** `remediation-inputs.2027-01-02T07-05.md` (findings F3 and F2)
- **Requirements source:** `spec.md` in this folder, version 1.0
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT

`FEATURE` is `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash`. `SCRATCH` is `<session scratchpad>/issue-1367/`. `SCRATCH-CACHE` is the durable scratch store of this issue, whose path the delegation gives. Plans and evidence record the tokens, never a host path. `BS`, `LF`, `/int`, `/plain`, N1 to M3, and L1 have the meaning that `spec.md` gives them. "The merge base" is the merge base of `origin/main` and `HEAD`. "The first plan" is `plan.2027-01-01T17-01.md`. This plan replaces the open tasks of every earlier plan; the earlier plans stay unchanged.

Tool routes and command-text restrictions are in the `execution-environment` and `test-execution-policy` skills. Every command artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Scope Decisions

- **Gate files stay as committed.** The 14 copies of `enforce-epic-merge-gate-command.ps1`, `enforce-epic-merge-gate-direct.ps1`, `enforce-epic-merge-gate.ps1`, and `enforce-pr-author-skill.ps1` already hold G1 to G4. Their comments on #1367 were searched in both runtimes. None describes the corrected reader, so no comment changes. The help of `Get-EpicMergeGateMultipleActionDecision` stays true: it makes its second and third reading itself.
- **No other reading of line breaks is designed.** No settings file, hook registration, manifest, `CLAUDE.md`, or `AGENTS.md` changes. The five files that `spec.md` lists as not writable do not change.
- **Changed rows of main stay:** the `nokey-` rows that expect `EPIC_MERGE_GATE_MULTIPLE_ACTIONS` in `EpicMergeGateReview.Cases.Helpers.ps1` and the row selection in `enforce-epic-merge-gate.ReviewGuard.Tests.ps1`. They hold no run before a break.
- **Test commands.** Every Pester run is `env -u VIRTUAL_ENV poetry -C <absolute worktree> run sh <absolute worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -DurationLimitMinutes 45`, with `-TestPath` and the files for a selection. Exit 75 is a queue timeout: record it and run again. At most two heavy processes run at a time. No integration or golden lane runs locally.
- **Pester selection:** the one under `## Scope Decisions` of the first plan without the two deleted files, with both push test files of G3 and `EpicMergeGateDirectPlanner.Observation.Tests.ps1`, and every other `*.Tests.ps1` under `tests/scripts/` that names one of the four gate files, a function in them, `hook-command-payload.ps1`, or one of its functions. The executor finds them by search and lists them.
- **pytest selection:** the five push-down contract files that the first plan names.
- **Stop rule.** A text that changes from denied to allowed stops the work. The executor records it and designs no correction. Governed command text stays in test files and in files under the scratch stores. A refused step is reported and is not retried in another way.

## Disposition of the Branch Test Rows

These results follow from reading the code with the reader of `main`. The reader joins a run and its break to one backslash less and a space, so the two commands become one.

| File and row | On main | Disposition |
|---|---|---|
| `enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1`, `DM-01` `two merges, 2 before LF` | Admitted: one merge in `/plain` | Remove |
| Same file, `DM-01` `two pulls, 2 before LF` | Admitted: the word is `pull` with a backslash, so no pull is found | Remove |
| Same file, the other `DM-01` rows, `DM-02`, `DM-03` | No run in them | Keep |
| Both push files, the nine `DP-01` rows with `2 before LF` | Denied with stage X: the push stands first | Keep as controls |
| Both push files, every other row | No run in them | Keep |
| Both merge files, `MM-02` rows with a run, and `MM-07` | Denied by G1 through its own readings, or for missing evidence | Keep |
| Both merge files, `MM-06` `PowerShell payload with a run before LF` and `PowerShell payload with a run attached to an option` | Denied for missing evidence of 12, because the joined payload is structural | Move to `$script:SafetyStopRows`. The ID stays `MM-06`. A comment gives the reason |
| Both merge files, every other row | The same reading as before | Keep |
| Author file, `PA-01` with `2 before LF`: `label edit, then create` and `label edit, then body edit` | Admitted: one edit with a valid body file | Remove |
| Author file, `PA-01` with `2 before LF`: `two creates`; `create, then label edit`; `create, then body edit`; `body edit, then label edit`; `body edit, then other edit` | Admitted: the body path is normalized to the canonical path, and the gate reads one command | Remove |
| Author file, `PA-01` with `2 before LF`: `title edit, then --body` and `title edit, then --body=y` | Denied: an inline body, reason `PR_AUTHOR_SKILL_BLOCKED` | Move to the new control set `PA-04` |
| Author file, the semicolon rows, `PA-02`, `PA-03` | No run in them | Keep |

If an observed decision differs from this table, record it and use this rule: a text that `main` denies keeps its denial with the observed reason, and a text that `main` admits only because of the join is removed and named in the evidence. No test asserts such an admission as wanted behavior.

### Phase 0 — Baseline Capture

- [ ] [P0-T1] Record the static baseline in `FEATURE/evidence/remediation-baseline/powershell-static.<timestamp>.md`
  - Run the formatter and the analyzer, without writing, on the PowerShell files of `## Write Set`, the 14 gate copies, and the two push test files. Record each hash and line count. Run no test suite.
  - Cite `FEATURE/evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md` as the Phase 0 baseline. It is the green CI run on the present merge base. Copy its line coverage of the 7 measured gate copies: the three merge gate files in `.claude/hooks/` and `.codex/hooks/`, and `enforce-pr-author-skill.ps1` in `.claude/hooks/`.
  - Acceptance: the artifact holds both tool results, every hash and line count, the citation, and 7 coverage figures.

### Phase 1 — Reader Return, Test Rows, and Comparison

- [ ] [P1-T1] Return `.claude/hooks/hook-command-payload.ps1` and its three copies to the content of the merge base, and delete the two reader test files
  - Context:
    - Edit: `.claude/hooks/hook-command-payload.ps1` | `ConvertTo-CommandLineNormalizedText`
    - Edit: `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` | `LC-01`
    - Edit: `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` | `GC-01`
    - Test: `tests/scripts/claude-hooks/hook-command-payload.Tests.ps1` | `PY-02`
  - Take the whole file from the merge base. Do not edit it by hand.
  - Acceptance: the four copies have the hash of the merge base, `tests/scripts/claude-hooks/hook-command-payload.Tests.ps1` passes, both reader test files are absent, and no file under `tests/` names them.
- [ ] [P1-T2] Change the rows of `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` and of three other branch test files by the disposition table
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` | `$script:PairRows`
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` | `$script:DeniedRows`
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | `$script:SafetyStopRows`
    - Edit: `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` | `$script:SafetyStopRows`
    - Match: `.claude/hooks/enforce-pr-author-skill-helpers.ps1` | `Get-PrAuthorBypassReason`
    - Test: `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` | `PA-04`
  - `PA-04` holds the two `title edit` rows with `2 before LF`. It asserts a denial with the prefix `PR_AUTHOR_SKILL_BLOCKED: ` and without `PR_AUTHOR_MULTIPLE_COMMANDS`, because the inline body is the cause. Add the row `MM-10` `a plain merge of 12 alone` to `$script:SafetyStopRows` of both merge files; it asserts the same denial as the other rows of the set. Update the file help, the row counts in comments, and the test title of the moved rows where it says "safety-stop text". Remove `$lf` from a file that no longer uses it. The row texts of the two merge files stay equal.
  - Acceptance: every row of the six branch test files passes, both push test files have no diff to `HEAD`, each file has at most 500 lines, and the task check evidence names each removed row, including the seven removed author rows, and each moved row with its decision on `main`.
- [ ] [P1-T3] [expect-fail] Record the failing run without the gate rules in `FEATURE/evidence/regression-testing/fail-before-fallback-b.<timestamp>.md`
  - The earlier failing runs used the corrected reader and stay as history. This run uses the reader of `main`.
  - Check that the 14 gate copies have no uncommitted change. Write the merge-base content of the 7 measured gate copies into the working tree only, without staging. Run the six branch test files. Restore the 7 files from `HEAD`, also when the run fails or is stopped.
  - Expected failing rows, for each runtime that has the gate: every `MM-01` to `MM-05` row; the two `MM-06` rows that stay under G2; the four `DM-01` rows, by the leg and by the full gate; the twelve `DP-01` rows without `2 before LF`, by both; the `DP-03` row `two merge targets and an integration branch push`; every `PA-01` row; and every `PA-03` row. Every other row passes, including the moved `MM-06` rows, `MM-07` to `MM-10`, `DM-02`, `DM-03`, the nine `DP-01` rows with a run, `DP-02`, `DP-04`, `PA-02`, and the two `PA-04` rows.
  - Acceptance: the failing rows are exactly these, each on an assertion; `EXIT_CODE:` is not zero and equals `ExpectedExitCode:`; the 7 hashes equal those of P0-T1; and `git status --porcelain` lists no gate copy. A different failing set is recorded and explained by the decision of `main` before work goes on; a row that passes without its rule and is not listed as passing stops the task.
- [ ] [P1-T4] Verify the static checks, the copies, and the Pester selection, commit, and record `FEATURE/evidence/other/task-check.P1-T4.<timestamp>.md`
  - Run the formatter and the analyzer on every changed PowerShell file, `cmp` on every pair of AC-17, and a hash comparison with the merge base for the five file names of AC-40 in every directory that holds them.
  - Run the Pester selection. Then commit the changed files of `## Write Set` by the repository conventions. The message does not close the issue. Do not push.
  - Acceptance: no formatter change, no finding, every comparison equal, zero test failures, and no uncommitted file of `## Write Set` outside `FEATURE/`. The evidence is the task check artifact.
- [ ] [P1-T5] Run the comparison of AC-21 on the committed code and record `FEATURE/evidence/other/decision-comparison.<timestamp>.md`
  - **Sides.** Changed: the hook folders of the worktree after P1-T4. Unfixed: a copy under `SCRATCH-CACHE` with `.claude/hooks`, `.claude/lib`, and `.codex/hooks`, in which the four gate file names come from the merge base. Show by hash that only the 7 measured copies differ. All other gates are then identical and are not compared.
  - **Gates.** Full decisions of the merge gate and of the direct leg, the latter by the leg and by the full gate, in both runtimes, and of the author gate on Claude.
  - **Harness.** Reuse the scripts and text sets in `SCRATCH-CACHE/r1` and `SCRATCH-CACHE/r4`: `direct.ps1` and `direct-in.ps1` for the direct leg, and `z-full.ps1`, `y-pairs.ps1`, and `x-gates.ps1` for the others. `direct.ps1` runs its controls for three session roots; the direct rows of `z-full.ps1` use one and are not cited. Add a separator, control, or text that is listed below and missing there. Write each added or changed harness file under `SCRATCH`; use `SCRATCH-CACHE` for reading and for copied trees.
  - **Author gate state.** Keep the real `Test-PrAuthorReceiptVerification`; `y-pairs.ps1`, which `z-full.ps1` loads, replaces it, so remove that replacement. Replace only the readers that `enforce-pr-author-skill.MultipleCommand.Tests.ps1` mocks: receipt content, body bytes, summary write time, target, and preflight, with its absent-checkpoint and context-present mocks. The receipt carries the body number of the requested path, because the texts use 1 and 12.
  - **Controls,** on each side, in the state of the comparison. A failed control ends the harness with a non-zero code before any text is compared.
    - Direct leg, both runtimes, session roots on `main`, `/plain`, and `/int`: both `DP-04` texts are denied by the leg and by the full gate with the prefix of the direct leg, the replaced worktree listing was called, and `git -C /plain merge x` alone is admitted.
    - Merge gate, both runtimes: a plain merge of 99 is admitted, and a plain merge of 12 is denied with the reason prefix of the gate.
    - Author gate: an admissible create is admitted, and one without a body file is denied with the reason prefix of the gate. A create whose body path is followed by a backslash and a blank is admitted, and a create with a non-canonical body path is denied with the prefix `PR_BODY_PATH_NONCANONICAL`.
  - **Texts.**
    - Every single command of the gate, and every ordered pair of them with each of the 12 separators of G1. These pairs are in `SCRATCH-CACHE/r1/z-in.tsv`. Add the present `DP-01` to `DP-04` rows. For the direct leg also with runs at the end of a comment, after an option value, and after a redirection target.
    - Seeded texts with runs of one to four backslashes before LF and CRLF, at least 5000 for each gate and runtime: three seeds for the direct leg, two for each other gate.
    - For the direct leg: both texts of `safety-stop-direct.2027-01-02T03-12.md`, L1, the texts of `safety-stop-payload-condition.2027-01-02T07-05.md`, the `if` block text of `spec.md`, and probes 1 to 12 of Appendix B of `FEATURE/policy-audit.2027-01-02T01-37.md`.
  - **Result rules.** A thrown error counts as a denial, as the hook entry point treats it, and is listed. The direct harness catches an error of the gate and records a denial. A run with non-empty error output is a failed run. Select the result lines by kind, because `z-full.ps1` prints other lines first. List every newly denied kind with its count, one example, and its rule. Name each kind in which every command alone is admissible. No text is removed from a set.
  - **Limits.** Decision functions only, with an empty `PATH`. No governed command, `git`, or `gh` starts. At most two processes, each under `nice -n 15`.
  - Acceptance: every control passed; zero texts change from denied to allowed; these texts are denied on both sides: L1; the `if` block text; Text 1, Text 2, and each text's merge alone from `safety-stop-direct`; and, from `safety-stop-payload-condition`, the merge alone, the two pushes alone, the full text (payload, then the two pushes), the two pushes and then the payload, and both encoded rows with the two pushes. "The payload" is the `sh -c` command of the first two lines of that text, and "the two pushes" are its last two lines with the run between them. Every other text of the two records does not change from denied to allowed. The probes are decided on the unfixed side as the audit records, and all are denied on the changed side; every newly denied text belongs to a listed kind. On one denied-to-allowed text, stop and write `FEATURE/evidence/other/safety-stop-comparison.<timestamp>.md`. A later change of a hook file repeats P1-T4 and this task.
- [ ] [P1-T6] Add a dated correction note to `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md` and to each other evidence file that says the direct leg lost no denial
  - Known files: `FEATURE/evidence/other/decision-comparison.2027-01-01T23-55.md` (its result line, its `direct` rows, and its note on direct decisions), `FEATURE/evidence/other/multi-merge-and-crlf-measurement.2027-01-01T21-56.md` (its `Output Summary:`), and `FEATURE/evidence/qa-gates/self-review.2027-01-02T00-55.md` (its rows that rely on that comparison). Search `FEATURE/evidence/` for more.
  - The note stands at the start of the file. It names the statement without a basis, gives the reason, and points to `safety-stop-direct.2027-01-02T03-12.md` and to the artifact of P1-T5. It also says that the measured reader is not delivered.
  - Acceptance: each file starts with its note, and `git diff HEAD` shows only added lines in them.
- [ ] [P1-T7] [phase-gate] Run the phase gate and record `FEATURE/evidence/qa-gates/phase-gate.R4-P1.<timestamp>.md`
  - Run inline, because the final phase follows: format, analyze, the `Invoke-PoshQCLeakScan` leak scan, the Pester selection, and the pytest selection. Restart after a failure or a rewrite.
  - Acceptance: one clean pass of every stage with zero failures and no expected failure left.

### Phase 2 — Final QA and Handoff

- [ ] [P2-T1] Run the final format and analyze steps and record `FEATURE/evidence/qa-gates/powershell-static.<timestamp>.md`
  - Run both tools repository-wide, and directly on the 14 gate copies, the four reader copies, and the six branch test files.
  - Acceptance: every hash is equal before and after formatting, and the analyzer reports zero findings. A rewrite or a finding restarts Phase 2 here.
- [ ] [P2-T2] Run the full Pester suite once with coverage and record `FEATURE/evidence/qa-gates/pester-full.<timestamp>.md` and `FEATURE/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - Read the per-file figures from `artifacts/pester/powershell-coverage.xml` of this run. For each of the 7 measured gate copies, state the baseline, the new figure, and the changed-line coverage against the merge base. Record the `### Runtime Tiers` evidence fields.
  - Acceptance: zero failures; each copy has at least 85% line coverage; every changed executable line is covered. The CI to CI comparison of AC-18 is recorded as pending. A failure is fixed and Phase 2 restarts at P2-T1; a fix in a hook file first repeats P1-T4, P1-T5, and P1-T7.
- [ ] [P2-T3] Run the pytest selection and record `FEATURE/evidence/qa-gates/pytest-contracts.<timestamp>.md`
  - Acceptance: zero failures in the five files. No Python file changes, so no Python coverage is due.
- [ ] [P2-T4] Verify the copies and the change scope and record `FEATURE/evidence/qa-gates/change-scope.<timestamp>.md`
  - Repeat the comparisons of P1-T4 and check the line limits of AC-17. List the changes since the merge base with `git diff --name-status`, and the uncommitted and untracked files with `git status --porcelain`.
  - Acceptance: outside `FEATURE/` and `.claude/agent-memory/` the list is exactly the 14 gate copies, the six branch test files, `EpicMergeGateReview.Cases.Helpers.ps1`, and `enforce-epic-merge-gate.ReviewGuard.Tests.ps1`. Every comparison is equal, and every limit holds.
- [ ] [P2-T5] Check off the proven criteria in `FEATURE/spec.md`
  - Acceptance: every criterion except AC-18 and AC-20 is checked only with passing evidence of this cycle on disk. AC-18 and AC-20 stay open and are reported as pending CI.
- [ ] [P2-T6] Complete the self-review and record `FEATURE/evidence/qa-gates/self-review.<timestamp>.md`
  - Walk the templates `template`, `code-review-template`, and `feature-audit-template`, resolved through `resolve_policy_audit_template_asset`, against the branch diff from the merge base. Record selector names only. Include the `Superseded statements` and `Multi-runtime edge values` rows.
  - State how each required result of the inputs file is met. Tell the orchestrator what the pull request body must say: the reader defect stays open, the pull request does not close the issue, the earlier direct-leg result has no basis, and the `if` block text stays denied.
  - Acceptance: every item has a PASS or N/A row. A FAIL is fixed, the QA loop runs again from P2-T1, and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | AC-16: the full suite passes, and files of main change only under the stated exception | P2-T2, P2-T4 | NO-TEST: a property of the full run and the branch diff
- R-002 | AC-17: the copies are identical and within their limits | P1-T4, P2-T4 | TEST: `parse-checks each root and bundled hook and keeps every file within 500 lines`, `keeps the leg below 700 lines (AC-19)`, `test_bundled_claude_payload_contains_all_repo_runtime_contracts`
- R-003 | AC-18, AC-20: coverage and the required CI checks | P2-T2, P2-T5 | NO-TEST: a measurement of the gate run, and results that only CI shows
- R-004 | AC-19: no other production or configuration file changes | P2-T4 | NO-TEST: a property of the branch diff
- R-005 | AC-21: no text changes from denied to allowed | P1-T5 | NO-TEST: a comparison with code that is absent after the change, recorded in `decision-comparison` evidence
- R-006 | AC-22, G1: every kind of action counts | P1-T3, P1-T4 | TEST: MM-01
- R-007 | AC-23, G1: order and separator do not matter, also for a run before a break | P1-T3, P1-T4 | TEST: MM-02
- R-008 | AC-24, G1: wrapping does not matter | P1-T3, P1-T4 | TEST: MM-03
- R-009 | AC-25, G1: a disable-auto command counts beside another action | P1-T3, P1-T4 | TEST: MM-04
- R-010 | AC-26, G1: the reason has its prefix and its instruction | P1-T3, P1-T4 | TEST: MM-01, MM-02, MM-03, MM-04, MM-05
- R-011 | AC-27: the review guard keeps its reasons | P1-T4 | TEST: MM-09
- R-012 | AC-28, G2: the listed merge texts stay admitted, also a structural merge without a number | P1-T4 | TEST: MM-08
- R-013 | AC-29: each G1 row of the newly denied table is denied | P1-T3, P1-T4 | TEST: MM-02, MM-04, MM-05
- R-014 | AC-30, G2: an unreadable merge is denied with its own reason | P1-T3, P1-T4 | TEST: MM-06 `variable as the command word`, MM-06 `apostrophe in a comment`
- R-015 | Texts with a run: the PowerShell payload with a run stays denied for missing evidence | P1-T2, P1-T4 | TEST: MM-06 `PowerShell payload with a run before LF`, MM-06 `PowerShell payload with a run attached to an option`
- R-016 | AC-31, G3: a second merge or pull with another target is denied | P1-T2, P1-T3 | TEST: DM-01
- R-017 | AC-31, AC-38, G3: a push to main beside another action is denied with stage X | P1-T3, P1-T4 | TEST: DP-01
- R-018 | AC-38: the push texts with a run keep their denial | P1-T2, P1-T4 | TEST: DP-01 rows with `2 before LF`
- R-019 | AC-32, AC-38: the listed direct texts stay admitted | P1-T4 | TEST: DM-02, DP-02
- R-020 | AC-38: one admissible fast-mode merge alone is admitted | P1-T4 | TEST: A-D1-1
- R-021 | G3: the recorded calls of the readers do not change without a push to main | P1-T4 | TEST: DM-03, DP-03
- R-022 | AC-33: the planner fan-in route is unchanged | P1-T4, P2-T4 | TEST: both `enforce-epic-merge-gate-direct-planner.Tests.ps1` files
- R-023 | AC-34, G4: two commands with a create or a body are denied | P1-T2, P1-T3 | TEST: PA-01
- R-024 | G4: a command that is not structural is counted by its words | P1-T3, P1-T4 | TEST: PA-03
- R-025 | AC-35, G4: the listed author texts stay admitted | P1-T4 | TEST: PA-02
- R-026 | Texts with a run: the two author texts with an inline body that main denies keep their denial | P1-T2, P1-T4 | TEST: PA-04
- R-027 | AC-36: N1, N3, N4, M1, and M3 are denied | P1-T4 | TEST: MM-07
- R-028 | AC-37: the denial rows fail without the rules and with the reader of main | P1-T3 | TEST: MM-01, MM-02, MM-03, MM-04, MM-05, MM-06, DM-01, DP-01, PA-01, PA-03
- R-029 | AC-40: the reader and the four other files equal main | P1-T1, P1-T4, P2-T4 | NO-TEST: a hash comparison with the merge base, recorded in `change-scope` evidence
- R-030 | AC-41: one plain merge of 99 is admitted and one of 12 is denied | P1-T2, P1-T4, P1-T5 | TEST: MM-08 `plain`, MM-10
- R-031 | Inputs, F2: evidence that relies on the unreached direct leg has a note | P1-T6 | NO-TEST: a documentation change, checked by its diff
- R-032 | Decision: the documents state that the defect stays open | P2-T6 | NO-TEST: prose without executable behavior, recorded in the self-review

## Write Set

- `.claude/hooks/hook-command-payload.ps1` (modify)
- `.codex/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1` (delete)
- `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1` (delete)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.MultipleTarget.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-multiple-merge.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-pr-author-skill.MultipleCommand.Tests.ps1` (modify)
- `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could take a removed row for a weakened test, or read this change as the fix of the defect. The disposition table, the evidence of P1-T2, and P2-T6 cover both.
- Coverage: removed rows could have been the only tests of a line in G1 to G4. P2-T2 requires every changed executable line to be covered. The reader returns to code that the CI baseline covers in full.
- Mirror parity: a reader copy could keep the branch content. P1-T1 and P1-T4 compare all copies with the merge base, and the identity and bundle contract tests run in P1-T4, P1-T7, and P2-T3. No fact of the execution-environment brief changes.
- File size: no production file grows. Test files stay within 500 lines.
- Test isolation: P1-T3 replaces gate files for a short time. No other test run overlaps it, and hashes and a clean status prove the restore. The leak scan runs in P1-T7. The parallel gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run; Jest is not used.
- CI-only behavior: line endings could alter a row. Every break is an escape sequence. AC-20 stays open until the Windows and Linux jobs pass.
- Evidence: a harness could again report a gate that it does not reach. P1-T5 compares nothing until every control passed on both sides.
