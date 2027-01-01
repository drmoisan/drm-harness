# preflight-reports-test-gaps-incrementally (Remediation Plan, Cycle 1)

- **Issue:** #1332
- **Remediation-Mode:** proportionate
- **Inputs:** `remediation-inputs.2027-01-01T02-26.md` in this folder (findings F1, F2, F3)
- **Last Updated:** 2027-01-01T02-26
- **Work Mode:** full-bug
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT

## Terms

- `<FEATURE>` is `.dev/active/1332-preflight-reports-test-gaps-incrementally`.
- `<LEDGER>` is `.dev/engineering/process-reductions`, and `<ext>` is `extensions/drm-harness`.
- `SCRATCH` resolves to `<session scratchpad>/issue-1332/`.
- `<MAIN_A>` is the `origin/main` commit that the `Trigger` line of the inputs file names.
- `<HEAD_1335>` is the head of `origin/feature/prevent-recurring-review-findings-1335` that the orchestrator states in the executor's prompt. The executor records it in evidence and never derives it.
- "Contract copies" are the four copies of `atomic-plan-contract/SKILL.md`: `.claude/skills/`, `.agents/skills/`, and the bundle copy of each under `<ext>/resources/`.

Tool routes, launchers, and command-text restrictions are in the `execution-environment` skill. Local suites run through the normal launcher of `test-execution-policy`, with no state-directory override.

## Execution Rules

- **Two delegations are possible.** Phases 0 and 1 need no `<HEAD_1335>`. If the prompt does not state it, the executor stops after P1-T6 and reports `Phase 1 complete, waiting for HEAD_1335`. A later delegation continues at P2-T1 from the committed state.
- **Commits.** P0-T1 is one commit. P1-T1 to P1-T6 form one merge commit, P2-T1 to P2-T3 form the second, and P3-T1 with P3-T2 form the reduction commit. P3-T3 and P4-T1 each commit their evidence. Messages are passed with `git commit -F`. Nothing is rebased, amended, or pushed.
- **Test cadence.** `## Test Cadence (Mandatory)` of the contract requires a task check after each task and one remediation gate at the end of the cycle. It runs the full suite only at the `Phase 0 baseline` and in the final QA loop, so this cycle has no full local run and no phase gate for Phases 1 and 2. CI runs the full suites on the pushed head.
- **Merge phases.** While a merge is in progress, the task checks of that phase run together in its last task and are recorded in one file.
- **Dependencies.** After each merge and before its first check, run `npm ci` in every folder whose `package-lock.json` the merge changed, and the Poetry installation when it changed `poetry.lock`. Record each result, or "no lockfile changed".
- **Allowed files.** The cycle edits only files in the branch diff, their mirrors, the renamed ledger files, and `<FEATURE>/`. If a contradiction can be resolved only in another file, the executor stops and reports the file and both statements.
- **Refusals.** When a hook refuses an action, use the form that its message documents, or stop and report. Scratch folders that this run did not create are not deleted.

## Pre-Mortem

- Review checklists: a reviewer could find text that one side made false. P1-T4 and P2-T2 read the shared files in full, and P4-T1 applies the two rows of #1335 to the whole branch change.
- Coverage: only comments change in production code, but a merge could change the measured result. The gate in P3-T3 measures both inventory modules against the thresholds and the earlier final figures.
- Mirror parity: a conflict could be resolved differently in two contract copies. P2-T1 resolves each source and copies it to its bundle, and P3-T3 runs the generation, variant, and push-down checks. This cycle changes no fact of the execution-environment brief, so no brief task is needed.
- File size: the edits are comments, four parity rows in each parity test file, and Markdown. Both parity test files stay below 500 lines.
- Test isolation: the new rows are in-memory text. The gate is one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: the ledger chain test fails in CI when patch 0019 differs from the combined tree. P3-T2 generates the patch after the last edit outside `<FEATURE>/`, and any later fix regenerates it.
- Evidence: `<HEAD_1335>` could differ from the merged commit. P2-T1 records the stated value, and P2-T3 requires the second parent of the merge commit to equal it.

### Phase 0 — Static Baseline

- [x] [P0-T1] Capture static baselines in `<FEATURE>/evidence/remediation-baseline/static.<timestamp>.md`, then commit them with this plan and the inputs file.
  - Record format, lint, and type check for Python and `<ext>`, format and analyzer for PowerShell, and the two generator checks (`Invoke-HarnessGeneration.ps1 -Check` and `generate_codex_agent_variants.py --check`).
  - The artifact cites the `Phase 0 baseline` artifacts `tests-pytest`, `tests-jest`, and `tests-pester` under `<FEATURE>/evidence/baseline/`. No test suite runs.
  - Acceptance: each command has an exit code and a finding count, and the working tree is clean after the commit.

### Phase 1 — Merge origin/main and Renumber the Entry

- [x] [P1-T1] Merge `<MAIN_A>` with `git merge --no-ff --no-commit` and resolve `.dev/engineering/process-reductions/README.md`.
  - Keep the `main` row `0018-ci-baselines-and-concurrent-phase-gates.md` unchanged, and add this branch's row after it as 0019.
  - Acceptance: the README file was the only conflicted path, and no path is unmerged. A further conflicted path is a stop condition.
- [x] [P1-T2] Renumber this branch's ledger entry to `.dev/engineering/process-reductions/0019-preflight-test-inventory.md` and correct finding F2.
  - Rename the entry from `0018-preflight-test-inventory.md`, and rename its patch in `<LEDGER>/patches/` in the same way.
  - In the entry, change the title, the `reduction:` value, the patch path, the check text in `## Stored Patch` (which now also names entry 0018 among the earlier entries), and the revert steps. Add one sentence that the entry was written as 0018 and renumbered because #1334 took that number.
  - F2: delete the `## Summary` sentence about a stand-in number. Keep `Merge commit: pending (PR #1344)`.
  - In `<FEATURE>/spec.md`, change the number in the citations of this entry under scope, design, AC-10, and rollback. The criteria keep their meaning. The sentence that says what to do when 0018 is taken stays. Evidence, audits, research, and the executed plan are records and stay unchanged.
  - Acceptance: every remaining `0018` in the entry refers to the `main` entry or to the renumbering, and no file outside `<FEATURE>/` names `0018-preflight-test-inventory`.
- [x] [P1-T3] Correct finding F3 in the comments of `_parse_row` in `scripts/dev_tools/plan_gate_inventory.py` and `parseRow` in `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts`.
  - State that normalization collapses adjacent separators, so a row with exactly four intended fields, one of them empty, does not split into four fields and is malformed, and that a row with an additional separator can still split into four fields and is then judged by the field checks.
  - Acceptance: only comment lines change, and this task edits no test.
- [x] [P1-T4] Read the shared files for contradictions, correct them, and record `<FEATURE>/evidence/other/contradiction-read.P1.<timestamp>.md`.
  - Read in full: both contract sources, both `orchestrate` skills, `scripts/harness-generation/sources/agents/atomic-executor.md`, `.agents/skills/atomic-executor/SKILL.md`, the `test-execution-policy` skill, the cadence text in the `general-code-change` and `general-unit-test` rule sources, and every other file that both sides changed since their merge base.
  - Compare: the preflight and inventory rules of this branch, the `ci-merge-base` baselines and concurrent phase gates of #1334, and the admission rule of #1339.
  - When a source changed, run `Invoke-HarnessGeneration.ps1` and the variant generator in write mode and copy native sources to their bundles. Then run both generator checks.
  - Acceptance: the artifact lists each file read and, per comparison, "consistent" or the corrected statement; both checks report no drift; and each contract source equals its bundle copy.
- [x] [P1-T5] Regenerate `.dev/engineering/process-reductions/patches/0019-preflight-test-inventory.patch` for the merged tree.
  - Stage the changes, then write the staged difference from `<MAIN_A>` with `--binary` and `--no-renames`. Exclude `<LEDGER>/`, `<FEATURE>/`, `.dev/potential/promoted/`, and `.claude/agent-memory/`.
  - Acceptance: `git apply -R --check` of the patch exits 0, and the patch paths equal the list in `## Files Changed` of the entry.
- [x] [P1-T6] Run the targeted checks of this phase, record `<FEATURE>/evidence/other/task-check.P1.<timestamp>.md`, and commit the merge.
  - Checks: format, lint, and type check on the changed files; `test_plan_gate_inventory.py`, `test_plan_gate_inventory_parity.py`, `test_plan_gate_document_docs.py`, `test_plan_gate_scratch_docs.py`, and both `plan-gate-inventory` Jest suites; `planning-contract-wording.Tests.ps1`, `ci-baseline-gate-wording.Tests.ps1`, `ProcessReductionChain.Ledger.Tests.ps1`, and `ProcessReductionLedger.Index.Tests.ps1`.
  - Acceptance: every check passes, the commit has two parents of which the second is `<MAIN_A>`, and the working tree is clean. This is the resumable state.

### Phase 2 — Merge the Branch of Issue 1335

- [x] [P2-T1] Merge `<HEAD_1335>` with `git merge --no-ff --no-commit`, resolve the contract copies (`.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, and their bundles), and record `<FEATURE>/evidence/other/merge-1335.<timestamp>.md`.
  - Precondition: `<MAIN_A>` is an ancestor of `<HEAD_1335>`. If it is not, stop and report, because P3-T2 could not separate this branch's change.
  - Resolve the `.claude` and `.agents` sources separately, because their text differs, and copy each to its bundle. Keep the inventory, preflight, and G14 text of this branch, and `## Final-Phase Self-Review Rows (Mandatory)` of #1335.
  - Resolve a conflict in another file of the branch diff by keeping the rules of both sides. If number 0019 is already used there, take the next free number in every place that P1-T2 names.
  - The artifact holds the stated `<HEAD_1335>`, the conflicted files, and the resolution of each.
  - Acceptance: no path is unmerged, each contract source equals its bundle copy, and every contract copy holds both the `## Final-Phase Self-Review Rows (Mandatory)` heading and the "Requirement test inventory." bullet.
- [x] [P2-T2] Repeat the contradiction read of P1-T4 on the combined tree and record `<FEATURE>/evidence/other/contradiction-read.P2.<timestamp>.md`.
  - Read in full the files that P1-T4 names and every file that both sides of this merge changed. Add the self-review rows of #1335 to the comparisons. Apply the same generator, copy, and check steps.
  - Acceptance: as in P1-T4.
- [x] [P2-T3] Run the targeted checks of this phase, record `<FEATURE>/evidence/other/task-check.P2.<timestamp>.md`, and commit the merge.
  - Checks: those of P1-T6 without the ledger chain suite, because the patch is regenerated in P3-T2, and with `test_single_pass_preflight_contracts.py`, which asserts the contract text of #1335.
  - Acceptance: every check passes, the second parent of the commit equals `<HEAD_1335>`, and the working tree is clean.

### Phase 3 — Final Ledger Patch and Remediation Gate

- [x] [P3-T1] Add four edge-value rows to the shared G14 corpus in `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py` and `extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts`.
  - Rows, with the same text and findings in both files: `blank-value` (a `TEST:` value that is empty), `whitespace-value` (a `TEST:` value of spaces and a tab), `case-variant-value` (the value `tbd`), and `non-ascii-id` (an ID whose digit is U+0661). The first three expect the placeholder finding, and the last expects the malformed-row finding.
  - A null value does not apply, because both functions take text. The corpus has none of these rows before this task. They are added here, and not in P4-T1, so that the patch and the gate cover them.
  - Acceptance: both parity suites pass, and no production code changes.
- [x] [P3-T2] Regenerate `.dev/engineering/process-reductions/patches/0019-preflight-test-inventory.patch` so that it holds only this branch's own change, update the entry, and make the reduction commit.
  - Stage the changes, then write the staged difference from `<HEAD_1335>` with the options and exclusions of P1-T5. `<HEAD_1335>` is the combined tree without this branch.
  - Update `## Files Changed` with its derivation and `## Stored Patch` of the entry to this result.
  - Commit under a subject that contains `reduction: 0019`, and repeat `reduction: 0019` on its own line in the body.
  - Acceptance: `git apply -R --check` exits 0; the patch paths equal the list in the entry; `ProcessReductionChain.Ledger.Tests.ps1` and `ProcessReductionLedger.Index.Tests.ps1` pass; and the commit holds the entry and the patch.
- [x] [P3-T3] Run the remediation gate, which is also the sync check of both merges, and record `<FEATURE>/evidence/qa-gates/remediation-gate.<timestamp>.md`.
  - Stages 1 to 6 run across the repository, including both generator checks. The unit stage runs inline over the union of the task selections and of the selections of every path that either side of the two merges changed since its merge base.
  - The union always includes the suites that P1-T6 and P2-T3 name, `HarnessGeneration.RepoGate.Tests.ps1`, `test_generate_codex_agent_variants.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, and `runtime-tier-ledger.Tests.ps1`. Integration and golden suites are excluded.
  - pytest and Jest run in coverage mode for the two inventory modules. No PowerShell production file is changed by this cycle, so Pester records no coverage.
  - `Invoke-PhaseGate.ps1 check` is not required, because no gate of this cycle runs concurrently. If the merged contract states otherwise, run it and require exit 0.
  - The artifact also records the union and the rule that produced it, and the lockfile result of both merges.
  - Acceptance: one clean pass with zero failing tests; `plan_gate_inventory.py` and `plan-gate-inventory.ts` have at least 85% line and 75% branch coverage and no drop from the `coverage-comparison` artifact under `<FEATURE>/evidence/qa-gates/`. After a fix outside `<FEATURE>/`, repeat P3-T2 as a new commit and restart this task.

### Phase 4 — Final Self-Review

- [ ] [P4-T1] Write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` for the whole change of this branch and commit it.
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. Walk them against the branch diff from the merge base of `origin/main` and `HEAD`, and separate this branch's change from that of #1335 by the difference from `<HEAD_1335>`.
  - Row "Superseded statements": search the repository for the old wording of each rule that this branch changed and for the names changed, including "G1 through G13", "in task text only", and the 0018 entry name. Record each other statement as updated, still correct, or out of scope with a reason. A false statement is a FAIL. Text that is only incomplete, such as the planner summary and the plan templates that `code-review.2026-12-31T21-22.md` reports, is out of scope by the inputs file.
  - Row "Multi-runtime edge values": record the shared row for blank, whitespace-only, case-variant, and non-ASCII text, and the reason that null does not apply. A missing applicable row is added in both parity files.
  - Record one row for each finding F1, F2, and F3 and for each row of `## Requirement Test Inventory`.
  - Acceptance: one PASS, FAIL, or N/A row per item and no FAIL row. A FAIL row is fixed, P3-T2 and P3-T3 are repeated, and the self-review is written again.

## Requirement Test Inventory

The requirements are the required results of the inputs file.

- R-001 | F1: both sources are merged with merge commits and without a rebase | P1-T6, P2-T3 | NO-TEST: a unit test cannot read the branch history; the task-check artifacts record the parents of both commits
- R-002 | F1: the ledger holds 0018 of main and 0019 of this branch, and each entry agrees with its index row and patch name | P1-T1, P1-T2 | TEST: ProcessReductionLedger.Index.Tests.ps1 PRL-REAL-LEDGER-AGREES
- R-003 | F1: current citations name 0019, and records keep their text | P1-T2 | NO-TEST: no suite reads the citations of a feature folder; the self-review row for superseded statements records the search
- R-004 | F1: patch 0019 reverts on the combined tree, and the whole chain reverts newest-first | P1-T5, P3-T2 | TEST: ProcessReductionChain.Ledger.Tests.ps1 PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS
- R-005 | F1: the files that patch 0019 creates are absent after the revert | P3-T2 | TEST: ProcessReductionChain.Ledger.Tests.ps1 PRC-LEDGER-END-STATE-RECORDED
- R-006 | F1: patch 0019 holds only this branch's change, and its commit carries the reduction line | P3-T2 | NO-TEST: a unit test cannot read the other branch or the commit; the self-review artifact records the path comparison and the message
- R-007 | F1: the contract copies keep the inventory and preflight rules of this branch | P2-T1 | TEST: planning-contract-wording.Tests.ps1 PCW-INV cases
- R-008 | F1: the contract copies keep the rules of #1334 | P1-T1, P2-T1 | TEST: ci-baseline-gate-wording.Tests.ps1 CBG-WORDING-BASELINE and CBG-WORDING-GATE cases
- R-009 | F1: the contract copies keep the self-review rows of #1335 | P2-T1 | TEST: test_single_pass_preflight_contracts.py test_self_review_rows_section_placement, test_superseded_statement_row, and test_multi_runtime_edge_value_row
- R-010 | F1: generated files equal their sources | P1-T4, P2-T2 | TEST: HarnessGeneration.RepoGate.Tests.ps1 and test_generate_codex_agent_variants.py, existing cases
- R-011 | F1: bundle copies equal their sources | P1-T4, P2-T1, P2-T2 | TEST: test_push_down_claude_resource_contracts.py and test_push_down_codex_and_agents_resource_contracts.py, existing cases
- R-012 | F1: no statement in a shared file contradicts another | P1-T4, P2-T2 | NO-TEST: this is a judgment on prose; the two contradiction-read artifacts record each comparison
- R-013 | F2: the entry makes no statement about a stand-in number | P1-T2 | NO-TEST: no suite asserts the prose of a ledger summary; the self-review row for F2 records the check
- R-014 | F3: both comments describe the parser, and its behavior is unchanged | P1-T3 | TEST: test_plan_gate_inventory.py and plan-gate-inventory.test.ts, existing cases; the self-review row for F3 records the comment check
- R-015 | The shared corpus holds blank, whitespace-only, case-variant, and non-ASCII rows with equal findings in both runtimes | P3-T1 | TEST: test_plan_gate_inventory_parity.py test_inventory_gate_messages_match_expected_rows and test_typescript_parity_suite_carries_identical_inputs_and_findings; plan-gate-inventory-parity.test.ts, the same four rows
