# Follow-up text and acceptance table [P4-T6]

Timestamp: 2027-01-01T14-04

## Follow-up issue text (the orchestrator files it)

Title: Merge-gate handling of abort, continue, and main sync in the integration worktree during epic planning

Issue #1331 admits only the epic planner's fan-in merge of one prepared child. It leaves the following open. No item is changed on this branch.

1. `git merge --abort` in the integration worktree during planning. No epic checkpoint exists, so the merge gate denies it with the stage T text. A conflict therefore halts fan-in, and the merge stays in progress until the owner ends it. Decide on a bounded rule, for example one that admits an abort when a planner checkpoint names the branch and `MERGE_HEAD` is the recorded `head_sha` of a prepared child.
2. `git merge --continue` in the same state. It is denied with the same text. This affects the additive index pass of issue #1273, which resolves `.claude/agent-memory/**/MEMORY.md` conflicts during fan-in and then needs the merge to be completed.
3. Main sync during planning. A merge or pull of `main` into the integration branch is denied with the same text.
4. Whether `enforce-orchestration-preimplementation-gate.ps1` lets a planner commit a resolved fan-in merge. This was not verified. Its merge-in-progress allowances read an epic checkpoint, which does not exist during planning. Check it together with item 2.
5. Cases in which the direct-merge leg does not apply, before and after #1331. When the command text does not resolve to an integration worktree and the session branch is not an integration branch, the leg takes no decision: `-C` at a subdirectory of, or a symbolic link to, an integration worktree; a `cd` before the merge; `--git-dir`; and an empty `-C` value. These are not part of the planner condition, and decision DEC-3 keeps them. They affect every merge into an integration branch, in planning and in execution.
6. The fast-mode section of the orchestrator-state rule describes the leg for a fast-mode epic and does not mention the planning route. Its text stays accurate. Add one sentence when the rule is next changed; #1331 excludes that file.

## Acceptance table

Short names: PESTER = `../qa-gates/final-pester.2027-01-01T13-52.md`; HELPER = the two helper suites `enforce-epic-merge-gate-direct-planner.Tests.ps1` in PESTER; GATE = the two gate suites `enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` and `enforce-epic-merge-gate-planner-fan-in.Tests.ps1` in PESTER.

| Criterion | Status | Artifact or test |
|---|---|---|
| AC-1 | PASS | `INCIDENT-ADMIT` in GATE; `../regression-testing/incident-fail-before.2027-01-01T11-50.md`; `../regression-testing/incident-pass-after.2027-01-01T13-01.md` |
| AC-2 | PASS | HELPER rows `ADMIT-FEATURE-FOLDER`, `ADMIT-POTENTIAL-DEV`, `ADMIT-POTENTIAL-DOCS`, `ADMIT-AGENT-MEMORY`, `ADMIT-DEV-ROOT`, `ADMIT-DOCS-ROOT`, `ADMIT-NO-FAST-MODE` |
| AC-3 | PASS | HELPER rows `O5-NONE`, `O5-OTHER-BRANCH`, `O5-C-OTHER-WORKTREE`; `GATE-ABSENT-FILE` |
| AC-4 | PASS | HELPER rows `K1-BLANK`, `K1-SPACE`, `K1-MALFORMED`, `K1-NULL`, `K1-SCALAR`, `K1-ARRAY`, `K1-ARRAY-ONE` |
| AC-5 | PASS | HELPER rows `K1-TWO`, `K1-TWO-IDENTICAL` |
| AC-6 | PASS | HELPER rows `K2-READY`, `K2-NON-EPIC`, `K2-MISSING`, `K2-NULL`, `K2-NUMBER` |
| AC-7 | PASS | HELPER rows with the prefix `K3-` |
| AC-8 | PASS | HELPER rows `K4-IN-PROGRESS`, `K4-SEAM`, `K4-TIMEOUT`, `K4-FATAL` |
| AC-9 | PASS | HELPER rows `K5-UNLISTED`, `K5-NOT-PUSHED`, `K5-PURPOSE`, `K5-STATUS`, `K5-FANNED-IN`, `K5-TWO`, `K5-GIT-FAIL` |
| AC-10 | PASS | HELPER rows `K6-NO-FEATURE`, `K6-TWO-FEATURES`, `K6-NOT-PREPARED`, `K6-PREFLIGHT-OTHER`, `K6-BARE`, `K6-NESTED`, `K6-TRAILING`, `K6-BACKSLASH`, `K6-DOT` |
| AC-11 | PASS | HELPER rows `K6-SHA-MISSING`, `K6-SHA-NULL`, `K6-SHA-NUMBER`, `K6-SHA-OTHER` |
| AC-12 | PASS | HELPER rows `K7-NONE`, `K7-TWO`, `K7-GIT-FAIL` |
| AC-13 | PASS | HELPER rows with the prefix `K8-` |
| AC-14 | PASS | HELPER rows with the prefix `ERR-` |
| AC-15 | PASS | HELPER rows `O3-EPIC-MALFORMED`, `O3-EPIC-BLANK`, `O3-EPIC-ARRAY`, `O3-EPIC-TWO`, `O3-EPIC-RESOLVES` |
| AC-16 | PASS | HELPER rows `O2-ABORT`, `O2-CONTINUE`, `O2-MAIN-MERGE`, `O2-MAIN-PULL` |
| AC-17 | PASS | HELPER rows `T-MAIN`, `T-OTHER-BRANCH` |
| AC-18 | PASS | HELPER tests `uses the git calls of the spec table for every row` and `makes no git call beyond the listing for orders 1 to 8` |
| AC-19 | PASS | Both `enforce-epic-merge-gate-direct.Tests.ps1` suites in PESTER; neither they nor their fixture are in `../qa-gates/scope-diff.2027-01-01T14-03.md` |
| AC-20 | PASS | `INCIDENT-ADMIT` and `GATE-K2-READY` in GATE |
| AC-21 | PASS | `enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` in PESTER; pack-completeness and resource-contract modules in `../qa-gates/final-pytest.2027-01-01T14-00.md` |
| AC-22 | PASS | `STEP-RECORD-BEFORE-MERGE` and `STEP-CANONICAL-COMMAND` of `epic-plan-fan-in-skill-contract.Tests.ps1`, and the existing skill contract suites, in PESTER |
| AC-23 | PASS | `BRIEF-PLANNER-EXCEPTION` in PESTER; `-Check` in `../qa-gates/final-static.2027-01-01T13-40.md` |
| AC-24 | PASS | The five ledger and chain suites in PESTER; `task-check.P2-T6.2027-01-01T12-46.md` |
| AC-25 | PASS | `../qa-gates/scope-diff.2027-01-01T14-03.md` |
| AC-26 | PASS | Parity test `states each residual risk in the helper header` in PESTER; header read in the self-review |
| AC-27 | PASS | PESTER coverage table: helper 100.00%, leg 99.54%, Claude gate 98.68%, Codex gate 99.48%, no drop. The [P0-T2] baseline is a local run, so this criterion does not wait for CI. `final-static`, `final-pytest`, and `final-jest` record the other passes |

## AC Status Summary

- Source: `spec.md`
- Total: 27
- Checked (PASS): 27
- Unchecked: 0
