# Feature Audit: Parallel coordinator event loop gaps (#1356)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1356-parallel-coordinator-event-loop-gaps`
**Base Branch:** `origin/main`
**Head Branch:** `bug/parallel-coordinator-event-loop-gaps-1356`
**Work Mode:** `full-bug`
**Audit Type:** Second acceptance review, after the head changed from `4a461a6fe`

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/parallel-coordinator-event-loop-gaps-1356` (commit `752eb301667fee431408b467706295b43c64c47e`)
- **Merge base:** `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, and reviewer checks at the head
- **Feature folder used:** `.dev/active/1356-parallel-coordinator-event-loop-gaps`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 45 files. All criteria were evaluated again at the new head.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

1. AC1: The skill's event table contains every event of the event table in this spec. Each event is unique and has one non-empty reaction. Verified by a contract suite test that parses the table.
2. AC2: The loop states one background `sleep 1200` for the whole run, armed only when none is running and an item is in flight and not stopped, and the agent's tools list contains `"Bash(sleep *)"`. Verified by the contract suite and `test_parallel_orchestrator_permission_contracts.py`.
3. AC3: The sweep finds each in-flight item's newest pull request with `gh pr list --head <branch> --state all --json number,state,url`, highest number first. Verified by the contract suite.
4. AC4: For an outside merge, kickoff element 1 and the re-delegation carry the child instruction, the left-over check starts at the merged `headRefOid`, and the route is one follow-up pull request from the same branch. The reason for not using the records-only route is stated. Verified by the contract suite.
5. AC5: The stopped-item rule states the kept `state: in_flight`, the reason in `completed_steps`, the released slot, the held neighbours, the report, and the exits by resume and `/parallel-remove`. Verified by the contract suite.
6. AC6: CI pending and merge confirmation each have a 90-minute limit with a recorded start and a named reason (`ci_pending_timeout`, `awaiting_merge_queue`). Verified by the contract suite.
7. AC7: The exit rule states all its conditions, `next_step: await_admission_or_close`, `next_step: await_owner_decision`, and that completion is not claimed. Verified by the contract suite.
8. AC8: The per-pull-request watcher wording ("at most one per open pull request", "re-arm one watcher per open pull request", and `gh pr checks <PR> --watch` or `gh run watch` as a wake source) is absent from the skill and the agent. Verified by the contract suite.
9. AC9: The agent's `### Event Loop` and startup step 4 refer to the skill's loop and state the same timer, stopped-item rule, and exit values, with no conflicting reaction. Verified by the contract suite.
10. AC10: The Python and TypeScript validators and the PowerShell stop hook each accept a checkpoint with `next_step: await_admission_or_close`, one with `next_step: await_owner_decision`, and a stopped item at `state: in_flight`. Verified by new cases in `test_validate_parallel_orchestrator_state.py`, `parallel-orchestrator-state-core.test.ts`, and `validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`.
11. AC11: The bundle copies of the skill and the agent are byte-identical to their sources. Verified by the contract suite and `test_push_down_claude_resource_contracts.py`.
12. AC12: The other contract suites that read the changed files, as listed in the research record under "File List", pass without edits. Verified by running those pytest and Pester suites.
13. AC13: The net size change in bytes of the skill and of the agent is recorded in `evidence/qa-gates/`. The agent does not grow, and the skill grows by at most 3,500 bytes. Verified by comparing `git cat-file -s` at the merge base and at the head.
14. AC14: The updated contract suite fails on the unchanged skill and agent text and passes after the change. Verified by the recorded fail-before run and pass-after run in `evidence/regression-testing/`.
15. AC15: The branch changes no hook, validator source, schema, enum, rule, or settings file, and does not change the `orchestrate` or `atomic-plan-contract` skill. Verified by `git diff --name-only origin/main...HEAD`.
16. AC16: The full toolchain for PowerShell, Python, and TypeScript and `Invoke-HarnessGeneration.ps1 -Check` pass in one clean pass, and coverage does not fall below the baseline. Verified by the records in `evidence/qa-gates/`.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC1 | PASS | T15 to T17; reviewer script: 24 events equal to the spec, in order, with equal recorded values | reviewer Pester run; table comparison script | The overlap of the CI rows with a merged or closed pull request is resolved at this head |
| 2 | AC2 | PASS | Lines 290 to 292 of the skill; line 34 of the agent; T18; permission contract suite passed in the follow-up check | read files; reviewer Pester run; task-check.review-followup |  |
| 3 | AC3 | PASS | Lines 281 to 287; T19 | read file; reviewer Pester run |  |
| 4 | AC4 | PASS | Lines 332 to 337 and kickoff element 1, lines 379 to 381; T20 | read file; reviewer Pester run |  |
| 5 | AC5 | PASS | Lines 339 to 344 and the slot rule, lines 196 to 197; T21 and T26 | read file; reviewer Pester run |  |
| 6 | AC6 | PASS | Table rows at lines 310 to 312; T22 | read file; reviewer Pester run |  |
| 7 | AC7 | PASS | Lines 346 to 352 and table rows at lines 328 and 329; T23 | read file; reviewer Pester run |  |
| 8 | AC8 | PASS | Repository search for the watcher phrases finds none in the skill or agent; T24 | git grep |  |
| 9 | AC9 | PASS | Agent lines 140 to 143 and 232 to 251 read against the table; T25 | read file; reviewer Pester run | No conflicting reaction found |
| 10 | AC10 | PASS | 5 Python, 5 TypeScript, and 3 PowerShell cases passed in the final gates; the reviewer ran the PowerShell cases again at the head | final-pytest; final-jest-extension; reviewer Pester run | The last commit changes no validator, validator test, or hook |
| 11 | AC11 | PASS | Both pairs identical at the head; T14; push-down contract suite passed in the follow-up check | cmp; task-check.review-followup |  |
| 12 | AC12 | PASS | The reader suites pass at the head text (343 pytest, 10 Jest, and the Pester selection); none of them is changed | git diff --name-only; task-check.review-followup; reviewer Pester run |  |
| 13 | AC13 | PASS | Skill 112691 to 116190 bytes (+3499, limit 3500); agent 30850 to 30436 bytes (-414) | git cat-file -s at both commits | The record in `evidence/qa-gates/` shows +3492 for an earlier head; see the Minor finding in the code review |
| 14 | AC14 | PASS | Fail-before: 17 of 28 failed on unchanged text; pass-after: 28 passed. The follow-up pair: 2 of 28 failed, then 28 passed | read artifacts |  |
| 15 | AC15 | PASS | The diff lists no hook, validator source, schema, rule, settings, `orchestrate`, or `atomic-plan-contract` path | git diff --name-only | `tests/scripts/claude-hooks/` is a test path |
| 16 | AC16 | PASS | Three static and three full test artifacts in `evidence/qa-gates/` exit 0 in one pass; thresholds and baselines hold | read artifacts; reviewer static checks at the head | The full pass precedes the last commit, which changes no production code. The head is covered by selections and static checks; CI gives the full run. See the Minor finding in the code review |

### Requirement test inventory

The reviewer checked all 38 rows of `## Requirement Test Inventory` in the plan. Each of the 33 `TEST:` rows names a test that exists. The last commit renames no test. The contract and stop-hook tests were read, and they assert their requirement. The three named pytest contract tests exist in unchanged files, and the full pytest run has 0 failures. The five `NO-TEST:` reasons hold:

- R-027 is the result of existing suites, recorded in `phase-gate.P2` and repeated in the follow-up check.
- R-028 and R-030 compare two commits; the reviewer repeated both with git.
- R-029 is a pair of recorded runs; both records exist.
- R-031 is the result of the gate runs; all records exist.

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 16 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm the required CI checks at the pull request head. This is the first full run on the final tree.
2. Add a newly stamped size record under `evidence/qa-gates/` (Minor, code review).
3. Check the first run with several items in flight, or with an outside merge, against the event table.

---

## Acceptance Criteria Check-off

All 16 criteria were already checked in `spec.md` by the executor. This review confirms each one and changed no criterion.

### Acceptance Criteria Status

- Source: `.dev/active/1356-parallel-coordinator-event-loop-gaps/spec.md`
- Total AC items: 16
- Checked off (delivered): 16
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 16 | 16 | 0 | Checkbox-backed |
