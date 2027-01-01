# parallel-coordinator-event-loop-gaps (Plan)

- **Issue:** #1356
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T22-38
- **Status:** Ready for preflight
- **Version:** 1.1 (preflight revision)
- **Work Mode:** full-bug
- **Requirements:** `spec.md` (AC1 to AC16); background: `research/research.2027-01-01T04-15.md`
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT

## Conventions

- `<FEATURE>` is `.dev/active/1356-parallel-coordinator-event-loop-gaps`. `SCRATCH` is `<session scratchpad>/issue-1356/`.
- **Skill** is `.claude/skills/parallel-orchestrate/SKILL.md`, **agent** is `.claude/agents/parallel-orchestrator.md`, and **bundle** is `extensions/drm-harness/resources/claude-customizations/`. **Contract suite** is `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`.
- Tool routes, launchers, and the sibling-worktree command forms are in the `execution-environment` skill. The executor is not isolated, so every command names the worktree by absolute path. Full Pester runs append the worktree's `.venv/bin` to `PATH`. Cadence and evidence fields follow the `atomic-plan-contract` skill.
- **Event strings.** The rows of the event table in `spec.md` (`### Design summary`) are the source. The skill and the contract suite both use the text of its Event column verbatim, one row per event. Reaction text may be shortened but keeps every backticked token of the Reaction and Recorded values columns.
- **Text budget (AC13).** The skill grows by at most 3,500 bytes and the agent does not grow. Every edit replaces or merges existing text. A reaction is stated only in the event table; other sections point to it.
- **Not changed:** `.claude/skills/orchestrate/SKILL.md`, the `atomic-plan-contract` skill, hooks, validator sources, schemas, rules, and settings.
- **Process-reduction ledger:** no entry is needed. No gate, evidence, plan task, or review step is reduced; superseded test assertions are replaced by assertions on the new rule.

## Existing Tests That Read the Edited Text

Contract suite dispositions:

| Test | Disposition |
|---|---|
| T1, T3, T6, T7, T8, T11, T13, T14 | Unchanged; the pinned text stays, so T13 keeps the 90-minute statement in merge step 3. |
| T2 | Updated. The agent section becomes a pointer. Keeps `Coordinator Event Loop (issue #1287)`, `run_in_background: true`, `before arming the next wait`, `No foreground command waits on a single item`, `wake signals only`; adds `sleep 1200`; drops the other tokens, which the skill alone now states. |
| T4 | Updated. Adds `every non-withdrawn item is terminal or stopped`; keeps its other tokens. |
| T5 | Updated. `sleep 1200` replaces the `--watch` token; the title names the timer. |
| T9 | Updated. Drops `gh run watch` and `at most one per open pull request`; adds ``one background `sleep 1200` ``; keeps its step 2, step 3, and removed-phrase checks. |
| T10 | Updated. Uses `does not finish while any item is non-terminal and can still advance`; keeps `wake source`. |
| T12 | Updated. `re-arm the run timer` replaces `re-arm`; the title names the timer. |

Suites that must pass without edits (the **reader selection**). They pin fragments, so each edit keeps those fragments:

- pytest, under `tests/scripts/dev_tools/`: `test_parallel_orchestrator_surface_contracts.py` (headings; turn-gap, merge, checkpoint, and completion fragments), `test_parallel_orchestrator_permission_contracts.py` (every backticked command of the skill needs a grant in the agent's tools list), `test_parallel_issue_adoption_skill_contracts.py` and `test_parallel_issue_combination_contracts.py` (five kickoff elements), `test_completion_gate_documentation_contracts.py` (merge-queue and check-off fragments), `test_ci_gate_all_checks_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_bash_command_shape_surfaces.py`, `test_parallel_complexity_routing_contracts.py`, `test_claude_rules_frontmatter.py`, `test_orchestrator_state_remediation_docs.py`, `test_skill_bundle_contract_repo.py`.
- Pester, under `tests/scripts/claude-runtime/`: `parallel-orchestrate-run-closing`, `concurrent-review-skill-contract`, `owner-directives-skill-contract`, `NestingDepthContract`, `parallel-scheduling-rule-wording`, `agent-memory-skill-contract`, `checkpoint-hygiene-skill-contract`, `child-worktree-resume-recovery-skill-contract`, `fable-policy-authority-wording`, `regeneration-path-skill-contract`, `planner-worktree-removal-contract`; and, under `tests/scripts/claude-hooks/`, `enforce-parallel-drift-gate.Tests.ps1` and `validate-orchestrator-output-resolution.Tests.ps1` (the hook registration in the agent's frontmatter).
- Jest, under `extensions/drm-harness/test/`: `packaging/additive-index-wiring.test.ts` (the additive-index tool stays directly after the validator in the agent's tools list) and `lib/development-docs/write-scopes.test.ts` (Write and Edit entries only).

No test asserts a count of the agent's tools.

## Pre-Mortem

- Review checklists: a reviewer could find two reactions for one event. [P2-T2] and [P2-T3] leave reactions only in the table, T24 rejects the superseded sentences, and the self-review reads each changed section in full.
- Coverage: not applicable to changed code, because no production code changes. The baseline and final figures are still recorded and compared ([P0-T2], [P0-T3], [P3-T2], [P3-T3]).
- Mirror parity: each text task copies its file to the bundle in the same task, and T14 plus the push-down contract tests compare the bytes. The execution-environment brief states no fact that this plan changes, so no brief task is needed.
- File size: [P3-T4] records line counts. The contract suite targets at most 500 lines and the other three test files stay below 700. Markdown is exempt from that limit but has the byte budget of AC13.
- Test isolation: new cases use in-memory checkpoints and the existing mocked seams, with no temporary files. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest with its normal parallel workers, each re-run only after a fix.
- CI-only behavior: other suites read the same sections on CI, so the phase 2 gate runs the whole reader selection, and no test reads `artifacts/` or compares against `origin/main`.
- Evidence: a fail-before run is possible only before the text changes, so [P1-T3] records it before phase 2. Evidence paths follow `<FEATURE>/evidence/<kind>/`.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the static baselines of PowerShell (format, analyzer), Python (Black, Ruff, Pyright), and TypeScript (format, lint, typecheck of `extensions/drm-harness`) in check mode.
  - Evidence: `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`, `static-python.<timestamp>.md`, and `static-typescript.<timestamp>.md`.
  - Acceptance: each artifact records every command, its exit code, and its finding count, and the working tree is unchanged.
- [x] [P0-T2] Capture the `Phase 0 baseline` of pester and pytest with the `baseline` command of `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`.
  - Evidence: `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md` and `ci-baseline.pytest.<timestamp>.md`. For a suite that reports `local-fallback`, run that suite once locally in coverage mode and record `<FEATURE>/evidence/baseline/phase0-<suite>.<timestamp>.md` with the reason code.
  - Acceptance: both suites have numeric pass counts, fail counts, repo-wide coverage, and duration, each from CI or from the local fallback.
- [x] [P0-T3] Run the `jest-extension` suite of `extensions/drm-harness` once locally in coverage mode as its `Phase 0 baseline`.
  - Evidence: `<FEATURE>/evidence/baseline/phase0-jest-extension.<timestamp>.md`.
  - Acceptance: it records numeric pass and fail counts, repo-wide line and branch coverage, the coverage of `src/lib/validate/parallel-orchestrator-state-core.ts`, and the duration.

### Phase 1 — Tests

- [x] [P1-T1] [expect-fail] Update `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`: apply the dispositions above, extend the header to issue #1356, and add T15 to T26, each over both skill copies or both agent copies.
  - Add `ConvertFrom-EventTable` (rows of the loop table: event, reaction, recorded values) and `Get-EventTableProblem` (missing, duplicate, and unexpected events, and empty reactions). Store every row of the spec table as one data list of event, reaction tokens, and recorded tokens.
  - `T15 event table holds each required event once with one non-empty reaction`.
  - `T16 each event row carries the reaction and recorded values of the spec`: every backticked token and reason name of the spec row, plus `once` in both re-delegation rows, `Do not merge` and the wait for the child's return in the row `CI result, outside merge, or closure of its pull request while the child is running`, `do not merge again` and both recorded times (first-seen time of the head, enqueue time) in the row `CI pending with the child returned, or an issued merge not confirmed, 90 minutes or less`, `Stopped item` in each row that the spec marks so, the precedence statement of the no-progress row, `do not start a second child` in the silent-child row, the neighbour's number in the held row, and, in the row `Nothing can advance, stopped, blocked, or held items remain, either mode`, the report of each item, its reason, and the command that continues it. Each other row whose Reaction column has no backticked token or reason name is checked by one key phrase of its reaction, for example `by ancestry` in the row without work left over and `Release its slot` in the terminal-block row. It also checks the definitions of "returned" and "without progress".
  - `T17 table check reports <Case>`, with in-memory tables for `a duplicate event`, `a missing required event`, and `an empty reaction`.
  - `T18 one run timer is stated and granted`: `sleep 1200`, one for the whole run, armed at the end of a sweep only when none is running and an item is in flight and not stopped, its end runs the same sweep; the agent's tools list holds `"Bash(sleep *)"`.
  - `T19 sweep finds the newest pull request by branch`: the D2 command, the highest number, and the state `worktree_created` among the swept items.
  - `T20 outside merge names the child instruction, the left-over check, and the follow-up route`: element 1 of the kickoff section holds the D3 instruction; the loop states that the re-delegation carries it, the three D3 commands, that a failed command is not an empty result, one follow-up pull request from the same branch through the normal gates, and why the records-only route is not used.
  - `T21 stopped-item rule is complete`: kept `state: in_flight` and `merge_status`, reason in `completed_steps`, released slot, held neighbours, other lanes continue, report, a later change handled as a new event, resume through `/parallel-run` or `/parallel-add` with one re-delegation subject to a free slot, `/parallel-remove` with `abandon` or `detach`, and terminal blocks unchanged.
  - `T22 both 90-minute limits name a recorded start and a reason`: the first-seen time of the head with `ci_pending_timeout`, and the enqueue time with `awaiting_merge_queue`.
  - `T23 exit rule states every condition and both end values`: the four D5 conditions, both `next_step` values, and that completion is not claimed. `await_admission_or_close` applies only when nothing is stopped, blocked, or held. An item at `blocked_ci_loop_limit` or `blocked_drift` counts as blocked and leads to `await_owner_decision`, and the rule states that the report does not offer `/parallel-remove` for it.
  - `T24 superseded wording is absent from skill and agent`: `at most one per open pull request`, `re-arm one watcher per open pull request`, `re-arm the watchers`, `gh pr checks <PR> --watch`, `gh run watch`, `stop and report a failure for the item`, `the item waits until its child pushes`, `when the child reports its pull request open`.
  - `T25 agent loop and startup step 4 defer to the skill`: both name the skill's loop; the agent loop states the timer, the stopped-item rule, and both end values, and contains no table.
  - `T26 slot, merge, and checkpoint sections agree with the table`: a stopped item does not count toward `max_concurrency`; step 2 and the `closed` outcome of step 3 point to the event table; `pr_open` is recorded when the sweep finds the pull request.
  - Acceptance: T1, T3, T6, T7, T8, T11, T13, T14, and the three T17 cases pass; T2, T4, T5, T9, T10, T12, T15, T16, and T18 to T26 fail on the unchanged text.
- [x] [P1-T2] Add acceptance cases for both end values and a stopped item to `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py`, `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts`, and `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`.
  - Python: `test_next_step_accepts_event_loop_end_values` over `await_admission_or_close` and `await_owner_decision`, and `test_stopped_item_keeps_in_flight_state` over `worktree_created`, `pr_open`, and `ci_green`; the second records the reason in `completed_steps`.
  - TypeScript: `accepts event-loop end value %s` and `accepts a stopped item in flight at merge status %s` with the same values.
  - PowerShell, in the structural-check context: `accepts a parallel checkpoint with <Case>` for the two end values and one stopped item. Each case asserts that `Invoke-RoutingContractValidation` has no errors and that `Invoke-OrchestratorOutputValidation`, with a non-empty final message and the real dispatch over the mocked checkpoint seams, returns `Ok` true.
  - Acceptance: every new case passes before any production or text change, because the behavior exists already; no validator or hook source is edited.
- [x] [P1-T3] [expect-fail] Run the contract suite against the unchanged skill and agent and record `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/regression-testing/fail-before.<timestamp>.md`.
  - Acceptance: the artifact has a non-zero `EXIT_CODE:` and an equal `ExpectedExitCode:`, lists the failing tests, and that list equals the failing list of [P1-T1]. The skill and agent show no change against the merge base.
- [x] [P1-T4] [phase-gate] Run the phase gate inline over the union of the selections of phase 1 and record `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Acceptance: stages 1 to 4 and 6 are clean, and the unit stage has no failure other than the failing list of [P1-T1], each listed by name as an expected failure that phase 2 makes pass.

### Phase 2 — Skill and Agent Text

- [x] [P2-T1] Edit `.claude/agents/parallel-orchestrator.md` and copy it byte-identically to `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`.
  - Add `"Bash(sleep *)"` after the other Bash entries and before the MCP entries. This comes first, because the permission contract test needs the grant before the skill names the command.
  - Startup step 4: replace the watcher clause with "re-arm the run timer" under the timer's conditions, and sweep each stopped item again as the skill states.
  - Replace the ten bullets of `### Event Loop` with a short paragraph that points to the skill's loop and states only the timer, the stopped-item rule, both end values, and the phrases that T2, T10, and T11 pin.
  - Acceptance: T2 and T25 pass, and the agent has no more bytes than at the merge base.
- [x] [P2-T2] Rewrite `### Coordinator Event Loop (issue #1287)` in `.claude/skills/parallel-orchestrate/SKILL.md` and copy the file byte-identically to `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`.
  - Keep R1, R5, R8, the item boundary, and the per-event sweep of R4, extended to `worktree_created` items and the D2 lookup.
  - Replace R2, R3, and R7 with the event table, the definitions of "returned" and "without progress", the stopped-item rule (D4), and the exit rule (D5). Merge R6 into the timer rule (D1), and remove R10, because merge step 3 and the table state it. R9 re-arms the run timer and sweeps stopped items again.
  - The exit rule names the blocked case: an item at `blocked_ci_loop_limit` or `blocked_drift` leads to `await_owner_decision`, and the report does not offer `/parallel-remove` for it.
  - State the outside-merge rule (D3) once, here.
  - `SCRATCH/issue-1356-tight.py` holds a draft of this text and may serve as a starting point. It predates the current event table: take every row from `spec.md`, and add the blocked case, which the draft lacks.
  - Keep each backticked command on one line. In a sentence with a write verb, do not place a backticked token that contains a slash directly after that verb, "to", "into", or "under", because the permission contract test reads it as a write target.
  - Acceptance: T4, T5, T9, T10, T12, T15, T16, T18, T19, T21, T22, and T23 pass, and `test_parallel_orchestrator_permission_contracts.py` passes.
- [x] [P2-T3] Align the other sections of `.claude/skills/parallel-orchestrate/SKILL.md` and copy the file byte-identically to `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`.
  - `max_concurrency` slot filling: a stopped item does not count toward the cap.
  - Kickoff element 1: add the D3 child instruction. The element count stays five, and the section contains no merge command.
  - Merge step 2: replace the sentence that lets the item wait for its child with a pointer to the event table; keep the turn-gap, check-off, and concurrent-review fragments that the reader selection pins.
  - Merge step 3: turn the `closed` outcome into a pointer, and shorten duplicated re-read text where T3, T9, T13, and the merge-queue pins allow it.
  - `## Parallel-Level Checkpoint`: `worktree_created` becomes `pr_open` when the sweep finds the pull request.
  - Acceptance: T20, T24, and T26 pass, and the skill has at most 3,500 bytes more than at the merge base.
- [ ] [P2-T4] Run the contract suite and record the pass-after run in `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/regression-testing/pass-after.<timestamp>.md`.
  - Acceptance: exit code 0 with zero failures, and every test of the fail-before list is reported as passed.
- [ ] [P2-T5] [phase-gate] Run the phase gate inline over the contract suite, the reader selection, and the three validator test files, and record `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.
  - Stage 6 includes `scripts/harness-generation/Invoke-HarnessGeneration.ps1` with `-Check` and the Codex variant generator check.
  - Acceptance: one clean pass with zero failures, and no file of the reader selection differs from the merge base.

### Phase 3 — Final QA

- [ ] [P3-T1] Run the final static loop for PowerShell, Python, and TypeScript, including `Invoke-PoshQCLeakScan` and the `-Check` run of `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; on a rewrite or a failure, fix it and restart.
  - Evidence: `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md`, `final-static-python.<timestamp>.md`, and `final-static-typescript.<timestamp>.md`; the PowerShell artifact also records the leak scan and the generator check.
  - Acceptance: every step exits 0 with zero findings, and `git status --porcelain` is the same before and after the loop.
- [ ] [P3-T2] Run the full pester and pytest gates once each in coverage mode through `.claude/skills/test-execution-policy/scripts/run-test-suite.sh`.
  - Evidence: `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md` and `final-pytest.<timestamp>.md`, with the evidence fields of `### Runtime Tiers`.
  - Acceptance: zero failures, and line and branch coverage meet the repository thresholds. Against a local baseline there is no coverage drop; for a CI baseline the artifact states that S9 compares CI with CI. A failure restarts at [P3-T1].
- [ ] [P3-T3] Run the full `jest-extension` gate of `extensions/drm-harness` once in coverage mode and compare it with [P0-T3].
  - Evidence: `<FEATURE>/evidence/qa-gates/final-jest-extension.<timestamp>.md` with baseline and final figures side by side.
  - Acceptance: zero failures, all coverage thresholds met, and no repo-wide drop or drop for the validator source. A failure restarts at [P3-T1].
- [ ] [P3-T4] Record the size report and the scope check in `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/size-and-scope.<timestamp>.md` after the last text commit.
  - Size: `git cat-file -s` for the skill and the agent at the merge base of `origin/main` and `HEAD` and at `HEAD`, with the net change of each, and the line counts of the four changed test files.
  - Scope: `git diff --name-only origin/main...HEAD` together with `git status --porcelain`.
  - Acceptance: the agent's net change is 0 bytes or less and the skill's is at most 3,500; every listed path is in `## Write Set`, under `<FEATURE>`, or under `.claude/agent-memory/`; no hook, validator source, schema, rule, settings, `orchestrate`, or `atomic-plan-contract` path is listed.
- [ ] [P3-T5] Perform the self-review against the branch diff, write `.dev/active/1356-parallel-coordinator-event-loop-gaps/evidence/qa-gates/self-review.<timestamp>.md`, and check off each verified criterion in `spec.md`.
  - Resolve the templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and record only the selector names.
  - Superseded statements: search the repository for the phrases of T24, and read the loop, the merge section, the slot rule, the agent's startup step 4, and the `parallel-run`, `parallel-add`, and `parallel-remove` skills for a reaction that conflicts with the table.
  - Multi-runtime edge values: N/A, because no validator rule changes.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item with no FAIL row, and AC1 to AC16 each cite their evidence. A fix outside `evidence/` restarts at [P3-T1].

## Requirement Test Inventory

- R-001 | AC1: every spec event once, with one non-empty reaction | P1-T1, P2-T2 | TEST: T15 event table holds each required event once with one non-empty reaction
- R-002 | AC1: each row states the spec reaction and recorded values | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- R-003 | Negative: a duplicate event is reported | P1-T1 | TEST: T17 table check reports a duplicate event
- R-004 | Negative: a missing required event is reported | P1-T1 | TEST: T17 table check reports a missing required event
- R-005 | Negative: an empty reaction is reported | P1-T1 | TEST: T17 table check reports an empty reaction
- R-006 | AC2, D1: one timer, its arming conditions, and its end as an event | P1-T1, P2-T2 | TEST: T18 one run timer is stated and granted
- R-007 | AC2: the grant covers the command that the skill names | P2-T1, P2-T2 | TEST: test_every_prescribed_command_invocation_has_a_persona_bash_grant
- R-008 | AC3, D2: lookup by branch, highest number first | P1-T1, P2-T2 | TEST: T19 sweep finds the newest pull request by branch
- R-009 | AC4, D3: child instruction, left-over check, follow-up route, and records-only reason | P1-T1, P2-T2, P2-T3 | TEST: T20 outside merge names the child instruction, the left-over check, and the follow-up route
- R-010 | Invariant: the kickoff keeps five elements | P2-T3 | TEST: test_parallel_orchestrate_kickoff_keeps_five_elements
- R-011 | AC5, D4: stopped-item rule and its exits | P1-T1, P2-T2 | TEST: T21 stopped-item rule is complete
- R-012 | AC5, D4: the released slot is not counted | P1-T1, P2-T3 | TEST: T26 slot, merge, and checkpoint sections agree with the table
- R-013 | AC6: both 90-minute limits with a start and a reason | P1-T1, P2-T2 | TEST: T22 both 90-minute limits name a recorded start and a reason
- R-014 | AC7, D5: exit conditions, both end values, no completion claim | P1-T1, P2-T2 | TEST: T23 exit rule states every condition and both end values
- R-032 | AC7, D5: a blocked item leads to `await_owner_decision` and is not offered `/parallel-remove` | P1-T1, P2-T2 | TEST: T23 exit rule states every condition and both end values
- R-033 | AC1: while the child runs, a CI result, outside merge, or closure causes no merge | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- R-034 | AC1: one row covers each pending wait of 90 minutes or less, without a second merge | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- R-015 | AC8: superseded watcher wording is absent | P1-T1, P2-T1, P2-T2, P2-T3 | TEST: T24 superseded wording is absent from skill and agent
- R-016 | AC9: the agent defers to the skill without a conflicting reaction | P1-T1, P2-T1 | TEST: T25 agent loop and startup step 4 defer to the skill
- R-017 | Invariant: `next_step: event_loop` stays and no value names one item | P2-T1, P2-T2 | TEST: T11 waiting next_step is event_loop and no copy contains await_item_
- R-018 | Compatibility: an earlier `next_step` value resumes as today | P1-T1, P2-T1, P2-T2 | TEST: T12 (resume from git and gh durable state, re-arming the run timer)
- R-019 | Invariant: background-only launch | P2-T2, P2-T3 | TEST: T3 every item launch and re-delegation names run_in_background true
- R-020 | Invariant: merge conditions, barrier, and remediation limits are unchanged | P2-T3 | TEST: test_orchestrate_skill_section_states_its_required_obligations
- R-021 | AC10: Python accepts both end values | P1-T2 | TEST: test_next_step_accepts_event_loop_end_values
- R-022 | AC10: Python accepts a stopped item in flight | P1-T2 | TEST: test_stopped_item_keeps_in_flight_state
- R-023 | AC10: TypeScript accepts both end values | P1-T2 | TEST: accepts event-loop end value %s
- R-024 | AC10: TypeScript accepts a stopped item in flight | P1-T2 | TEST: accepts a stopped item in flight at merge status %s
- R-025 | AC10: the stop hook accepts both end values and a stopped item | P1-T2 | TEST: accepts a parallel checkpoint with <Case>
- R-026 | AC11: bundle copies are byte-identical | P2-T1, P2-T2, P2-T3 | TEST: T14 skill copies are byte-identical and agent copies are byte-identical
- R-027 | AC12: the reader selection passes without edits | P2-T5 | NO-TEST: it is the result of existing suites, recorded in `phase-gate.P2`
- R-028 | AC13: byte budget | P3-T4 | NO-TEST: it compares two commits; no test may read `origin/main`; recorded in `size-and-scope`
- R-029 | AC14: fail-before and pass-after | P1-T3, P2-T4 | NO-TEST: it is a pair of recorded runs in `evidence/regression-testing/`
- R-030 | AC15: excluded files are unchanged | P3-T4 | NO-TEST: it is a branch comparison, recorded in `size-and-scope`
- R-031 | AC16: clean toolchain pass and no coverage drop | P3-T1, P3-T2, P3-T3 | NO-TEST: it is the result of the gate runs in `evidence/qa-gates/`
- PF-001 | AC1: a child silent for 3 hours is reported once and no second child starts | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- PF-002 | Definitions of "returned" and "without progress" | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- PF-003 | The end report names each stopped, blocked, or held item, its reason, and the command that continues it | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec
- PF-004 | AC1: a row whose reaction has no backticked token still states the reaction of the spec | P1-T1, P2-T2 | TEST: T16 each event row carries the reaction and recorded values of the spec

## Write Set

- `.dev/potential/promoted/2026-12-31-parallel-coordinator-event-loop-gaps.md` (create)
- `.claude/skills/parallel-orchestrate/SKILL.md` (modify)
- `.claude/agents/parallel-orchestrator.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md` (modify)
- `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` (modify)
- `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py` (modify)
- `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts` (modify)
- `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1` (modify)
