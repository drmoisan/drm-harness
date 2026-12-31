# preflight-reports-test-gaps-incrementally (Plan)

- **Issue:** #1332
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-26
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements source:** `spec.md` in this folder
- **Research:** `research/2026-12-31-preflight-test-inventory-research.md`
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT

## Terms

- `<FEATURE>` is `.dev/active/1332-preflight-reports-test-gaps-incrementally`.
- `SCRATCH` resolves to `<session scratchpad>/issue-1332/`.
- `<ext>` is `extensions/drm-harness`, and `<res>` is `extensions/drm-harness/resources`.
- "Merge base" is the merge base of `origin/main` and `HEAD`, derived when it is used.
- "Change A" to "Change I" are the entries of `## Wording Changes` in the research file.
- "Requirement 1" to "Requirement 31" are the numbered items of `## Requirements` in `spec.md`.

Tool routes, launchers, and command-text restrictions are in the `execution-environment` skill. The executor runs against this sibling worktree, whose Poetry environment and `node_modules` folders (root and `<ext>`) already exist.

Evidence artifacts carry the fields that `evidence-and-timestamp-conventions` requires. If a required baseline, QA, or coverage-comparison artifact is missing, the verdict is BLOCKED or INCOMPLETE, never PASS.

## Commit Grouping

This section overrides the executor's one-commit-per-task default.

- **Phase 0:** one commit of the evidence.
- **Phase 1:** P1-T1 with P1-T2; P1-T3 with P1-T4; P1-T5 and P1-T6 each alone. Phase 1 creates new files only and edits no path that an earlier ledger entry records.
- **Phase 2, the reduction commit:** P2-T1 to P2-T7 are one commit. Nothing from Phase 2 is committed before the P2-T7 gate passes. The subject contains `reduction: 0018`. The commit holds every wiring, wording, generated, mirrored, and test edit of the phase, with entry 0018, its stored patch, and its index row. If work is handed over during Phase 2, the working tree and the checked-off tasks are the hand-over state.
- **Phase 3:** evidence and check-off commits as usual. A fix that changes any file outside `<FEATURE>/` regenerates the stored patch as P2-T6 describes, reruns `ProcessReductionChain.Ledger.Tests.ps1`, and is committed together with the patch under a subject that contains `reduction: 0018`. The same applies after a merge from `main`.
- If number 0018 is already used on `main`, use the next free number in the file names, tokens, index row, and commit subjects.

## Contract Sentences

P2-T3 puts these sentences in both contracts, and the `PCW-INV-<Check>-<Copy>` cases of P2-T1 assert them. The check name comes first. Text around them follows Changes A to C.

In `### Single-Pass Preflight`:

- LIST-FIRST: "Before reading the plan's inventory, the preflight executor lists every testable requirement of the feature's spec.md"
- LIST-FALLBACK: "or the Acceptance Criteria of issue.md when the folder has no spec.md"
- LIST-KINDS: "section by section: each rule, parameter, field, boundary, and error code"
- COMPARE: "compares that list with the inventory and the task text"
- ROUND-ONE: "settles every difference in round one, either in place or as a `PREFLIGHT-DEFECT:` line"
- OWN-IMPLEMENTS: "An existing task can own a test when the task implements the requirement and the test verifies behavior that the task delivers"
- OWN-PREREQUISITES: "everything the test needs is delivered by that task or by an earlier one"
- OWN-NO-RESHAPE: "adding the test requires no added, removed, split, or reordered task and no change to the design or scope"
- OWN-NEW-FILE: "Naming a new test file in the task text is not, by itself, a scope change"
- ADD-ROW: "add a `PF-` row to `## Requirement Test Inventory` and report `PREFLIGHT-FIX:`"
- ADD-TASK-PATH: "add the test file path to that task's text when the plan does not name it"
- ADD-WRITE-SET: "and to `## Write Set` when the plan has that section"
- CREATE-SECTION: "When the plan has no inventory section, create it only if a test is missing, with only the missing rows"
- ABSENCE-VALID: "The absence of the section is not a defect"
- TASK-TEXT-ONLY: "When a test is named only in task text and the section exists, add the row in place"
- CORRECT-ROW: "Correct in place a row that names the wrong existing task or test, or that uses `NO-TEST:` although a test is possible, when an existing task can own the test"
- NO-TASK: "A requirement with no implementing task, or whose test no existing task can own, is a substantive defect"
- OTHER-SUBSTANTIVE: "Every design, scope, ordering, or unsatisfiable-condition defect remains substantive"
- SIZE-LINE: "When added rows take the plan over the size guideline, add a one-line `## Size Justification` if the plan has none"
- RUN-VALIDATOR: "Run the validator of `## Validator Gate` on the edited plan before returning"
- FIX-SCOPE: "in task text and the test inventory only"
- FIX-REGIONS: "edits task text, plan preamble, and test-inventory rows"
- CLEAR-AFTER-FIX, FIX-RECORD, and ONE-RETURN assert text that is kept: "`PREFLIGHT: ALL CLEAR` may follow in-place fixes", "`<FEATURE>/evidence/other/preflight-fixes.<timestamp>.md`", and "At most one return."

In `## Validator Gate (Mandatory)`:

- GATE-CLAUSE: "G14 reports a `## Requirement Test Inventory` section with no row or with an invalid row" and "The installed MCP validator applies G14 only after the extension release that carries it is installed"

In `## Design-Level Plan Contract (Mandatory)`, in one new bullet that starts with "**Requirement test inventory.**":

- SECTION-PLACE: "A new plan carries `## Requirement Test Inventory` after its last phase"
- ONE-ROW: "with one row per testable requirement of the spec"
- ONE-LINE: "Each row is one physical line"
- ROW-FORMS: the `R-001` row form of Change C and its `NO-TEST: <reason and evidence>` alternative
- ID-PREFIX: "`R-` marks a planner row and `PF-` marks a preflight row"
- EXISTING-TEST: "`TEST:` may name an existing test that the plan does not edit"
- NO-TEST-LIMIT: "`NO-TEST:` is used only when no unit test can observe the requirement"
- GOVERNS: "The inventory governs where task text is shorter: the named task adds the test"
- G14-LIMIT: "Rule G14 checks the rows; it cannot detect an omitted requirement"
- OLD-PLANS: "A plan without the section stays valid"

## Test Dispositions

Updated, each in P2-T1:

- `tests/scripts/dev_tools/test_plan_gate_document_docs.py`: `_RULE_TOKENS`, `_SHIPPED_SET`, and `test_rule_file_states_g11_to_g13_sections` assert the G13 shipped set and heading order; they move to G14.
- `tests/scripts/dev_tools/test_plan_gate_scratch_docs.py`: `_REQUIRED_RULE_TOKENS`, `_SKILL_SHIPPED_SET`, and `test_discrimination_docstrings_name_g10` assert the G13 shipped set; they move to G14, and the G13 sentences join `_SUPERSEDED_RULE_SENTENCES` and `_SKILL_SUPERSEDED`.
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`: gains the `PCW-INV-` cases. Its existing tokens and cases do not change.

Unchanged, because the asserted text or behavior is kept:

- `test_single_pass_preflight_contracts.py` and `test_codex_agent_wrapper_contracts.py`: line formats, the at-most-once sentence, section names, and handoff text stay.
- `test_plan_gate_document.py`, `test_plan_gate_document_parity.py`, `test_plan_gate_guideline_cutoff.py`, `test_plan_gate_parity.py`, the other `test_plan_gate_*` files, their `plan-gate-*.test.ts` twins, `orchestration-artifacts.test.ts`, and `test_validate_orchestration_artifacts_plan_gates.py`: no fixture carries the inventory heading, so no G14 finding appears.
- `plan-gate-scratch.test.ts`: its documentation-comment case needs `G10` in the `evaluatePlanGates` comment, which P2-T2 keeps.
- `HarnessGeneration.RepoGate.Tests.ps1`, `test_generate_codex_agent_variants.py`, `test_push_down_claude_resource_contracts.py`, and `test_push_down_codex_and_agents_resource_contracts.py`: they compare outputs with sources, which P2-T4 and P2-T5 keep equal.
- `ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`, `ProcessReductionLedger.Tests.ps1`, and `runtime-tier-ledger.Tests.ps1`: they accept a further valid entry and index row.
- `test-cadence-wording.Tests.ps1` and `runtime-tier-wording.Tests.ps1`: the cadence text is not edited.
- `validate-executor-output.Preflight.Tests.ps1`: the hook and the signals are not edited.

If a test outside the updated list fails because of this change, the executor fixes the change, not the expected value, unless the test asserts a sentence that the spec replaces.

## Pre-Mortem

- Review checklists: a reviewer could treat the reclassified defect class as an unrecorded gate reduction. Entry 0018 lands in the reduction commit, and P3-T5 walks the three review templates before handoff.
- Coverage: the new modules could miss a branch. The inventory below names one case per condition in both runtimes, P2-T2 adds the per-file Jest threshold, and P3-T3 compares each file with the thresholds.
- Mirror parity: contracts, executors, reviewers, the rule, and bundles could drift. P2-T3 to P2-T5 copy or generate every mirror, and the P2-T7 gate runs the generation, variant, and push-down checks. The execution-environment brief states no fact that this change alters, so no brief update task is needed.
- File size: `plan_gate_document.py` is close to the 500-line guidance and is not edited. Each new module and test file stays at or below 500 lines through parametrized cases. `<ext>/jest.config.cjs` holds 699 lines, so its new entry crosses the 700-line advisory tier; this gives a non-blocking Warning and stays below the hard limit.
- Test isolation: plan text is built in memory, and documentation tests only read committed files. The gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix.
- CI-only behavior: the ledger chain test fails if the stored patch differs from the final tree. The patch is generated after the last Phase 2 edit and regenerated after any later fix or merge from `main`.
- Evidence: a wording test can pass while preflight behavior is unchanged. The orchestrator's replay (AC-13) records observed behavior, and P1-T1, P1-T3, and P2-T1 record the failures seen before the change.

## Size Justification

The plan has 20 tasks. It exceeds 250 physical lines because it carries one `## Requirement Test Inventory` row per testable requirement, as this change requires of new plans.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture static baselines under `<FEATURE>/evidence/baseline/`: format, lint, and type check for Python and for TypeScript (`<ext>`), format and analyzer for PowerShell, `scripts/harness-generation/Invoke-HarnessGeneration.ps1` with `-Check`, and `scripts/dev_tools/generate_codex_agent_variants.py` with `--check`.
  - Evidence: `<FEATURE>/evidence/baseline/static-python.<timestamp>.md`, `static-typescript.<timestamp>.md`, and `static-powershell.<timestamp>.md`; the PowerShell artifact also holds the two generator checks.
  - Acceptance: the three artifacts exist, and each records every command, its exit code, and its finding count.
- [x] [P0-T2] Run the `Phase 0 baseline` of each test gate once in coverage mode (pytest, Jest `jest-extension`, and Pester) and record the results under `<FEATURE>/evidence/baseline/`.
  - Evidence: `<FEATURE>/evidence/baseline/tests-pytest.<timestamp>.md`, `tests-jest.<timestamp>.md`, and `tests-pester.<timestamp>.md`.
  - Acceptance: each artifact records pass and fail counts, repository-wide coverage, and the coverage of the in-scope existing files `scripts/dev_tools/plan_gate_discrimination.py` (pytest) and `<ext>/src/lib/validate/plan-gate-discrimination.ts` (Jest). No existing PowerShell production file is in scope, and the Pester artifact says so.

### Phase 1 — G14 Modules

- [x] [P1-T1] [expect-fail] Create `tests/scripts/dev_tools/test_plan_gate_inventory.py` with every `PY` predicate case that the inventory assigns to this task.
  - The cases call `evaluate_inventory_gates(report, text)` on in-memory text and compare whole finding strings.
  - In `test_g14_section_continues`, the cases `fenced-level-one` and `fenced-level-two` place a fenced heading of that level in an open section, followed after the fence by a malformed bullet that must still be reported.
  - In `test_g14_reports_malformed_row`, the case `wrapped-row` splits a row before its coverage field, with that field on an indented next line; the row is reported once as malformed at its first line. The next line starts with `TEST:` after its indent, so it is not a bullet and gives no finding of its own.
  - Evidence: `<FEATURE>/evidence/regression-testing/g14-python-fail-before.<timestamp>.md`.
  - Acceptance: the run fails because `scripts.dev_tools.plan_gate_inventory` does not exist, and the artifact records this. The task check accepts only type findings caused by the missing `plan_gate_inventory` module: the unresolved import and the unknown types of the names imported from it. P1-T2 removes all of them.
- [x] [P1-T2] Create `scripts/dev_tools/plan_gate_inventory.py` with `G14_SEVERITY: str = BLOCKING_CHANNEL` and `evaluate_inventory_gates(report, text)`, implementing requirements 5 to 16.
  - Reuse `unfenced_lines`, `G13_TASK_PATTERN`, and `BLOCKING_CHANNEL` from `plan_gate_document.py`, and `normalize_plan_whitespace` from `plan_gate_commands.py`. Do not edit those modules. Do not call the new function from another module in this phase.
  - Acceptance: every test of P1-T1 passes, and format, lint, and type check report no finding for both files.
- [x] [P1-T3] [expect-fail] Create `<ext>/test/lib/validate/plan-gate-inventory.test.ts` with every `TS` predicate case that the inventory assigns to this task, with the same case names and input texts as P1-T1.
  - Evidence: `<FEATURE>/evidence/regression-testing/g14-typescript-fail-before.<timestamp>.md`.
  - Acceptance: the run fails because the module `plan-gate-inventory` does not exist, and the artifact records this. The task check accepts only the matching unresolved-module finding, which P1-T4 removes.
- [x] [P1-T4] Create `<ext>/src/lib/validate/plan-gate-inventory.ts` with `export const G14_SEVERITY: string = "blocking";` and `evaluateInventoryGates(report, text)`, the twin of P1-T2.
  - Reuse `unfencedLines` and `G13_TASK_PATTERN` from `plan-gate-document.ts` and `normalizePlanWhitespace` from `plan-gate-commands.ts`. Use no lookbehind and no `pythonRepr`.
  - Acceptance: every test of P1-T3 passes, and format, lint, and type check report no finding for both files.
- [x] [P1-T5] Create `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py` and `<ext>/test/lib/validate/plan-gate-inventory-parity.test.ts`, following the G11 to G13 parity pair.
  - Both files hold the same rows of name, input text, and expected findings. The rows cover each of the five messages, both coverage prefixes, a row whose requirement text holds an apostrophe (parity row `apostrophe`), and the order of findings. The Python test reads the TypeScript file and checks that each input text and each expected string appears in it.
  - Acceptance: both suites pass, and the parity cases named in the inventory exist.
- [x] [P1-T6] [phase-gate] Run the phase gate for Phase 1 and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Acceptance: stages 1 to 6 pass in one clean pass, with the unit stage over the union of the Phase 1 selections.

### Phase 2 — Reduction Set

All tasks of this phase form the reduction commit described in `## Commit Grouping`.

- [x] [P2-T1] [expect-fail] Add the wiring and documentation tests (`tests/scripts/dev_tools/`, `<ext>/test/lib/validate/plan-gate-inventory.test.ts`) and the wording tests (`tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`) that the inventory assigns to this task, and update the tests listed under `## Test Dispositions`.
  - Wiring cases go into `test_plan_gate_inventory.py` and `plan-gate-inventory.test.ts`. Documentation cases go into `test_plan_gate_document_docs.py` and `test_plan_gate_scratch_docs.py`. Wording cases go into `planning-contract-wording.Tests.ps1`: `PCW-INV-<Check>-<Copy>` over `$script:ContractCopy`, reading only the section that `## Contract Sentences` states; `PCW-INV-PHASE0-ONCE-<Copy>`; `PCW-INV-EXEC-<Check>-<Id>` over the eight `$script:DesignExecutorRow` surfaces; `PCW-INV-SKILL-<Check>-<Id>` over the Codex `atomic-executor` skill and its bundle; `PCW-INV-REVIEW-<Id>` over the eight review surfaces of P2-T4; and `PCW-INV-REVIEW-PARITY-COPILOT`, which compares the bytes of the Copilot feature-review agent and its bundle. The executor and review tokens are the sentences of Changes F to H, with the correction that P2-T4 states.
  - Evidence: `<FEATURE>/evidence/regression-testing/wiring-and-wording-fail-before.<timestamp>.md`.
  - Acceptance: the artifact lists each new or updated case that fails. It also lists each case that passes before the change, with the reason: the case asserts text or behavior that the change must keep.
- [x] [P2-T2] Wire G14 into `scripts/dev_tools/plan_gate_discrimination.py` and `<ext>/src/lib/validate/plan-gate-discrimination.ts`, and add the threshold to `<ext>/jest.config.cjs`.
  - `scripts/dev_tools/plan_gate_discrimination.py`: import `evaluate_inventory_gates`, call it after `evaluate_document_gates` on every evaluation, and state G14 and "G1 through G14" in the module and `evaluate_plan_gates` documentation.
  - `<ext>/src/lib/validate/plan-gate-discrimination.ts`: the same call after `evaluateDocumentGates`, the export of the G14 symbols, and the same comment changes, keeping the mention of G10.
  - `<ext>/jest.config.cjs`: an entry for `./src/lib/validate/plan-gate-inventory.ts` with the same line and branch values as the `plan-gate-document.ts` entry.
  - Acceptance: the wiring cases of P2-T1 pass, and the existing G1 to G13 suites pass with no edit to their expected findings.
- [x] [P2-T3] Apply Changes A to E to `.claude/skills/atomic-plan-contract/SKILL.md` and `.agents/skills/atomic-plan-contract/SKILL.md`, and copy each to its bundle under `<res>/claude-customizations/` and `<res>/codex-and-agents-customizations/`.
  - Use the sentences of `## Contract Sentences`. Keep the five phrases that `$designToken` pins, the statement that `PREFLIGHT: ALL CLEAR` may follow in-place fixes, the fix record, and the at-most-one-return text. Add the two outcomes to the trivial and substantive lists of the classification bullet.
  - Change D: in `## Validator Gate`, state "The complete shipped set is therefore G1 through G14." and add the two GATE-CLAUSE sentences.
  - Change E: remove the repeated Phase 0 paragraphs at the end of `## Non-Overridable Evidence Path Clause`; keep them in `## Phase 0 Requirements`.
  - Acceptance: every `PCW-INV-<Check>-<Copy>` and `PCW-INV-PHASE0-ONCE-<Copy>` case passes, the existing `PCW-` contract cases pass, and each bundle is byte-identical to its source.
- [x] [P2-T4] Apply Changes F to I to the generator sources under `scripts/harness-generation/sources/agents/` and to the native executor and review files under `.github/agents/`, `.agents/skills/atomic-executor/`, and `.codex/agents/`, then run both generators.
  - Generator sources: `scripts/harness-generation/sources/agents/atomic-executor.md` (sections `preflight-validation`, `preflight-validation-2`, and `completion-requirements`) and `scripts/harness-generation/sources/agents/feature-review.md` (section `constraints`).
  - Correction to Change G, so that it matches requirement 30: "Before completion, confirm that the test of every `TEST:` row in `## Requirement Test Inventory` exists and passes; add a missing one under the row's task."
  - Native executor files: `.github/agents/atomic_executor.agent.md`, `csharp-atomic-executor.agent.md`, `powershell-atomic-executor.agent.md`, `python-atomic-executor.agent.md`, and `.agents/skills/atomic-executor/SKILL.md`. Change F applies to the four agents, the fix-scope phrase to all five, and the Change G sentence to all five: in the agents under `## 6. Communication & Output Discipline`, in the skill under `## Execution Rules`.
  - Native review files, which the research file list omits and the spec scope and requirement 31 need: `.codex/agents/feature-reviewer.toml` (under "Review constraints"), which is the deployed Codex reviewer, and `.github/agents/feature-review.agent.md` (under `# Persona-specific responsibilities`). Both receive the Change H sentences.
  - Run `Invoke-HarnessGeneration.ps1`, then `generate_codex_agent_variants.py`. They write the Claude and Codex agents, the Codex variants, and their bundles. Copy the `.github` agents to `<res>/customizations/` and the Codex skill to `<res>/codex-and-agents-customizations/`.
  - The eight review surfaces are `.claude/agents/feature-review.md`, `.codex/agents/feature-review.toml`, `.codex/agents/feature-reviewer.toml`, `.github/agents/feature-review.agent.md`, and the bundle copy of each.
  - Acceptance: the `PCW-INV-EXEC-`, `PCW-INV-SKILL-`, `PCW-INV-REVIEW-`, and existing `PCW-DESIGN-CHECK-EXEC-` cases pass, and both generators report no drift in check mode.
- [x] [P2-T5] Document G14 in `scripts/harness-generation/sources/rules/plan-acceptance-gates.md` and in the `description` of `plan-acceptance-gates.json`, then run `Invoke-HarnessGeneration.ps1`, which writes `.claude/rules/plan-acceptance-gates.md` and its bundle.
  - Update the title, introduction, module list, shipped-set sentence with issue #1332, evaluation order, and Enforcement bullets, including the one for `validate-planner-output.ps1`. Add the `| **G14** |` row to the rule table.
  - Add "### G14 — ships as Blocking because its section is author-controlled" after the G13 severity section and before `### Known false-positive classes — G11 and G12`. It states the severity, the five reported conditions, and "G14 cannot detect an omitted requirement, a wrong `NO-TEST:` reason, or an inventory that preflight did not derive independently."
  - Keep every phrase that the two documentation test files require, other than the shipped-set sentence.
  - Acceptance: both documentation test files pass, and the generation check reports no drift.
- [x] [P2-T6] Create ledger entry 0018 after the last wording edit: `.dev/engineering/process-reductions/0018-preflight-test-inventory.md`, `patches/0018-preflight-test-inventory.patch` in the same folder, and the index row in its `README.md`.
  - The entry follows the ledger `README.md`. Its Summary carries `reduction: 0018`, `Issue: #1332`, and `Merge commit: pending (PR #1332)`; the issue number stands in until the orchestrator writes the pull request number. The entry states that a missing test which an existing task can own moves from "returned to the planner" to "fixed in place".
  - Patch: stage the Phase 2 files, then write the staged difference from the merge base with `--binary` and `--no-renames`. Exclude `.dev/engineering/process-reductions/`, `<FEATURE>/`, and any promotion record under `.dev/potential/promoted/`. The patch then covers the Phase 1 files, every path that an earlier entry records and this change edits, the shipped-set sentences of entry 0008, and the Change E region of entry 0005. Do not edit an earlier entry or patch.
  - Acceptance: `ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`, and `runtime-tier-ledger.Tests.ps1` pass on the working tree.
- [x] [P2-T7] [phase-gate] Run the phase gate for Phase 2, record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`, then make the reduction commit.
  - If a stage changes a file, regenerate the patch as in P2-T6 and restart the gate.
  - Acceptance: stages 1 to 6 pass in one clean pass with no expected failure left; the generation check, the variant check, both push-down contract test files, and the ledger chain test are in the recorded run; and the last commit's subject contains `reduction: 0018` and its file list holds the entry, the patch, and the index.

### Phase 3 — Final QA

- [ ] [P3-T1] Run format, lint, and type check for Python and TypeScript, format and analyzer for PowerShell, and both generator checks, and record the results under `<FEATURE>/evidence/qa-gates/`.
  - Evidence: `<FEATURE>/evidence/qa-gates/final-static-python.<timestamp>.md`, `final-static-typescript.<timestamp>.md`, and `final-static-powershell.<timestamp>.md`.
  - Acceptance: every step exits 0 with no finding and no rewritten file. A failure or rewrite is fixed and Phase 3 restarts from this task.
- [ ] [P3-T2] Run each full test gate once in coverage mode (pytest, Jest `jest-extension`, and Pester) and record the results under `<FEATURE>/evidence/qa-gates/`.
  - Evidence: `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md`, `final-jest.<timestamp>.md`, and `final-pester.<timestamp>.md`, with the evidence fields of `### Runtime Tiers`.
  - Acceptance: no test fails that passed in the `Phase 0 baseline`, and every `TEST:` row's test exists and passes. A failure is fixed and Phase 3 restarts from P3-T1.
- [ ] [P3-T3] Compare coverage with the `Phase 0 baseline` and record `<FEATURE>/evidence/qa-gates/coverage-comparison.<timestamp>.md`.
  - Acceptance: `plan_gate_inventory.py`, `plan-gate-inventory.ts`, and both discrimination modules each have at least 85% line and 75% branch coverage; the two discrimination modules and the repository-wide figures show no drop; and the artifact records baseline, final, and changed-code figures.
- [ ] [P3-T4] Check the scope of the change and check off the acceptance criteria in `<FEATURE>/spec.md`, with the result in `<FEATURE>/evidence/qa-gates/`.
  - Compare the changed-file list since the merge base, together with the working-tree status, with the files this plan names and their generated or bundled outputs.
  - Record the subject and file list of the reduction commit, which is the commit since the merge base that adds the entry 0018 file.
  - Record every added or removed line outside `<FEATURE>/` that holds one of the preflight literals `PREFLIGHT: ALL CLEAR`, `PREFLIGHT: REVISIONS REQUIRED`, `CONVERGENCE:`, `PREFLIGHT-FIX:`, `PREFLIGHT-DEFECT:`, or `preflight-fix-record:`.
  - Evidence: `<FEATURE>/evidence/qa-gates/scope-check.<timestamp>.md`.
  - Acceptance: no changed file is under `.claude/hooks/` or `.codex/hooks/`, and no MCP tool schema file is changed; the diff from the merge base adds, removes, or renames no preflight signal or line-format literal, while new prose may mention an existing one; every changed file is named by this plan, is an output of a named source, is under `<FEATURE>/`, is an agent memory note under `.claude/agent-memory/`, or is the promotion record `.dev/potential/promoted/2026-12-31-preflight-reports-test-gaps-incrementally.md`; the reduction commit's subject contains `reduction: 0018` and its file list holds the entry, the patch, and the index; and AC-1 to AC-12 and AC-14 are checked in `spec.md` only where the evidence supports them. AC-13 and AC-15 stay unchecked for the orchestrator.
- [ ] [P3-T5] Write the final self-review under `<FEATURE>/evidence/qa-gates/`.
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base. Verify each inventory row as requirement 31 states.
  - Evidence: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Acceptance: the artifact has one PASS, FAIL, or N/A row per checklist item, records selector names only, and has no FAIL row. A FAIL row is fixed and Phase 3 restarts from P3-T1.

## Orchestrator-Owned Steps

These are not executor tasks.

- **Replay (AC-13):** after execution, run preflight with this branch's contract and executor text on a scratch copy of the recorded #1298 plan and spec, and record the comparison that `## Test Strategy` of the spec describes under `<FEATURE>/evidence/other/`. If the replay cannot run, record the reason.
- **Pull request:** create it, then replace the stand-in number on the `Merge commit:` line of entry 0018 with the pull request number.
- **Required CI checks (AC-15):** confirm them at the pull request head.

## Requirement Test Inventory

Short names used in the rows:

`PY` is `tests/scripts/dev_tools/test_plan_gate_inventory.py`. `TS` is `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts`. A case listed as `PY+TS` exists in both files under the same name.
`PYP` is `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py`. `TSP` is `extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts`.
`PCW` is `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`. A case name that ends in `-*` covers every surface of its row list.
`DOC` is `tests/scripts/dev_tools/test_plan_gate_document_docs.py`. `SCR` is `tests/scripts/dev_tools/test_plan_gate_scratch_docs.py`.
`CHAIN` is `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`. `INDEX` is `tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1`.

### Row format

- R-001 | Contract states the section heading and its place after the last phase of a new plan | P2-T3 | TEST: PCW PCW-INV-SECTION-PLACE-*
- R-002 | Contract states the TEST and NO-TEST row forms | P2-T3 | TEST: PCW PCW-INV-ROW-FORMS-*
- R-003 | Contract states that R- marks a planner row and PF- a preflight row | P2-T3 | TEST: PCW PCW-INV-ID-PREFIX-*
- R-004 | Contract states that TEST: may name an existing unedited test | P2-T3 | TEST: PCW PCW-INV-EXISTING-TEST-*
- R-005 | Contract limits NO-TEST: to requirements that no unit test can observe | P2-T3 | TEST: PCW PCW-INV-NO-TEST-LIMIT-*
- R-140 | Contract states that each row is one physical line | P2-T3 | TEST: PCW PCW-INV-ONE-LINE-*

### G14 input lines and sections

- R-006 | A fenced inventory heading opens no section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_ignores_fenced_heading
- R-007 | A fenced row in a section is not evaluated and does not count as a row | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_ignores_fenced_row
- R-008 | A fenced task line does not make a task ID known | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_fenced_task_line_is_unknown
- R-009 | CR LF, LF, and CR text give the same findings and line numbers | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_line_endings_give_same_findings, cases crlf, lf, cr
- R-010 | The heading opens a section with extra spaces or tabs after the hashes and at the end | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_heading_opens_section, cases plain, extra-space, tab, trailing-space, trailing-tab
- R-011 | Another heading form opens no section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_other_heading_opens_no_section, cases lower-case, level-one, level-three, no-space, indented, trailing-text
- R-012 | A level-one heading ends the section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_section_end, case level-one
- R-013 | A level-two heading ends the section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_section_end, case level-two
- R-014 | Bare one-hash and two-hash lines, and hashes followed by a tab, end the section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_section_end, cases bare-one, bare-two, tab-after-hash
- R-015 | The end of the document ends the section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_section_end, case end-of-document
- R-016 | A deeper heading, hashes joined to text, or a fenced level-one or level-two heading does not end the section | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_section_continues, cases level-three, level-six, joined-text, fenced-level-one, fenced-level-two
- R-017 | A repeated inventory heading opens another section that is evaluated | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_repeated_heading_opens_another_section
- R-018 | A document with no section gives no G14 finding | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_no_section_gives_no_finding

### G14 bullets

- R-019 | Dash, asterisk, and plus markers are bullets | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_bullet_markers, cases dash, asterisk, plus
- R-020 | A bullet indented with spaces or a tab is evaluated | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_bullet_markers, cases space-indented, tab-indented
- R-021 | A marker followed by a tab or by the end of the line is a bullet | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_bullet_markers, cases tab-after-marker, bare-marker
- R-022 | A marker joined to text is not a bullet | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_ignores_non_bullet_lines, case joined-marker
- R-023 | Prose, blank, deeper-heading, and one-line HTML comment lines are ignored | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_ignores_non_bullet_lines, cases prose, blank, deeper-heading, html-comment
- R-024 | A bullet inside a multi-line HTML comment is evaluated | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_evaluates_bullet_in_multiline_comment
- R-025 | A bullet outside an inventory section is not evaluated | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_ignores_bullet_outside_section, cases before, after

### G14 well-formed rows

- R-026 | A valid TEST row gives no finding | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, case test
- R-027 | A valid NO-TEST row gives no finding | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, case no-test
- R-028 | A valid PF- row gives no finding | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, case preflight-row
- R-029 | Whitespace runs in a row are normalized before the split | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, case extra-whitespace
- R-030 | A requirement with a pipe that lacks a space on one or both sides stays one field | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, cases pipe-no-space, pipe-left-space, pipe-right-space
- R-031 | Several task IDs separated by a comma, with or without one space, are accepted | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, cases tasks-comma, tasks-comma-space
- R-032 | A coverage value directly after the colon is accepted | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_valid_rows, case value-without-space
- R-033 | A row that does not start with a dash and a space in the first column is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases indented, asterisk, plus, dash-tab
- R-034 | A row with fewer or more than four fields is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases three-fields, five-fields, no-separator
- R-035 | A row with an empty field is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases empty-id, empty-requirement, empty-tasks, empty-coverage
- R-036 | An ID that does not wholly match the R- or PF- form is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases id-lower-case, id-other-prefix, id-no-digits, id-suffix, id-non-ascii-digit
- R-037 | A task field that does not wholly match the task-list form is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases task-lower-case, task-text, task-trailing-comma, task-space-before-comma, task-non-ascii-digit
- R-038 | A coverage field that does not start with TEST: or NO-TEST: is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, cases coverage-lower-case, coverage-no-colon, coverage-other
- R-039 | A blank coverage value is not reported as malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_placeholder_value, cases blank-test, blank-no-test
- R-141 | A row split over two physical lines is not joined and is malformed | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, case wrapped-row

### G14 findings

- R-040 | A section with no bullet gives the exact no-row message at its heading | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_section_without_row, cases empty, prose-only
- R-041 | Each empty section is reported at its own heading | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_each_empty_section
- R-042 | A section whose only bullet is malformed gives no no-row finding | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_malformed_bullet_is_not_an_empty_section
- R-043 | A malformed bullet gives the exact malformed-row message | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_malformed_row, case three-fields
- R-044 | A malformed bullet is reported once and is not checked for ID, task, or value | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_malformed_row_is_reported_once
- R-045 | A repeated ID in one section gives the exact duplicate message on the later row | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_duplicate_id, case same-section
- R-046 | A repeated ID in another inventory section is reported | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_duplicate_id, case other-section
- R-047 | Every later repetition of an ID is reported | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_duplicate_id, case three-rows
- R-048 | The ID of a malformed row is not counted as an earlier use | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_distinct_ids_give_no_duplicate, case malformed-first
- R-049 | R-1 and R-001 are different IDs, and so are R-001 and PF-001 | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_distinct_ids_give_no_duplicate, cases leading-zeros, other-prefix
- R-050 | A blank value gives the exact placeholder message with its TEST: or NO-TEST: prefix | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_placeholder_value, cases blank-test, blank-no-test
- R-051 | Each listed placeholder word is reported | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_placeholder_value, cases tbd, todo, not-applicable, none, dash
- R-052 | The placeholder comparison ignores ASCII case | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_placeholder_value, cases tbd-lower, todo-mixed, not-applicable-lower, none-upper
- R-053 | A value that is wholly one angle-bracket token, including an empty one, is reported | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_placeholder_value, cases angle-token, angle-empty
- R-054 | A longer value that only contains a placeholder is accepted | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_accepts_longer_value, cases word-with-text, angle-with-text, two-angle-tokens
- R-055 | A task ID with no matching task line gives the exact unknown-task message | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_unknown_task, case one
- R-056 | A repeated unknown task ID in one row is reported once | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_unknown_task, case repeated
- R-057 | Several unknown task IDs are reported in field order, and known ones are not | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_unknown_task, case mixed-order
- R-058 | A task line anywhere in the plan, checked or unchecked, makes its ID known | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_known_task_lines, cases before-section, after-section, checked-lower, checked-upper
- R-059 | A line that does not match the task pattern does not make its ID known | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_reports_unknown_task, cases indented-task-line, prose-mention
- R-060 | N is the physical line number, counting fenced and blank lines | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_uses_physical_line_numbers
- R-061 | Finding strings are identical in both runtimes for the same inputs | P1-T5 | TEST: PYP test_typescript_parity_suite_carries_identical_inputs_and_findings
- R-062 | The Python runtime gives the expected parity findings | P1-T5 | TEST: PYP test_inventory_gate_messages_match_expected_rows
- R-063 | The TypeScript runtime gives the expected parity findings | P1-T5 | TEST: TSP row %s matches the expected findings
- R-064 | Neither module renders a value with repr or an equivalent | P1-T5 | TEST: PYP test_inventory_modules_use_no_repr
- R-065 | A coverage prefix, ID, and task ID are rendered verbatim, and apostrophes in a row change no finding text | P1-T5 | TEST: PYP and TSP parity row apostrophe
- R-066 | Findings of several rows and sections appear in line order | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_findings_follow_line_order
- R-067 | One row reports duplicate ID, then unknown task, then placeholder value | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_findings_order_within_row
- R-068 | G14 is on the Blocking channel in both runtimes | P1-T5 | TEST: PYP test_inventory_gate_severity_is_blocking; TSP declares G14 on the Blocking channel
- R-069 | G14 adds nothing to the warning channel | P1-T1, P1-T2, P1-T3, P1-T4 | TEST: PY+TS test_g14_adds_no_warning
- R-070 | A plan evaluation without a repository context reports G14 | P2-T1, P2-T2 | TEST: PY+TS test_evaluate_plan_gates_reports_g14_without_context
- R-071 | A plan evaluation with a repository context reports G14 | P2-T1, P2-T2 | TEST: PY+TS test_evaluate_plan_gates_reports_g14_with_context
- R-072 | G14 findings follow the G11, G12, and G13 findings | P2-T1, P2-T2 | TEST: PY+TS test_g14_findings_follow_document_gates

### Preflight

- R-073 | Contract: preflight lists the requirements before it reads the inventory | P2-T3 | TEST: PCW PCW-INV-LIST-FIRST-*
- R-074 | Contract: the list is made section by section and names rule, parameter, field, boundary, and error code | P2-T3 | TEST: PCW PCW-INV-LIST-KINDS-*
- R-075 | Contract: the acceptance criteria of issue.md are used when there is no spec.md | P2-T3 | TEST: PCW PCW-INV-LIST-FALLBACK-*
- R-076 | Contract: the list is compared with the inventory and the task text | P2-T3 | TEST: PCW PCW-INV-COMPARE-*
- R-077 | Contract: every difference is settled in round one, in place or as a defect line | P2-T3 | TEST: PCW PCW-INV-ROUND-ONE-*
- R-078 | Contract: can own, first condition, the task implements the requirement and the test verifies its behavior | P2-T3 | TEST: PCW PCW-INV-OWN-IMPLEMENTS-*
- R-079 | Contract: can own, second condition, that task or an earlier one delivers what the test needs | P2-T3 | TEST: PCW PCW-INV-OWN-PREREQUISITES-*
- R-080 | Contract: can own, third condition, no task change and no design or scope change | P2-T3 | TEST: PCW PCW-INV-OWN-NO-RESHAPE-*
- R-081 | Contract: naming a new test file is not by itself a scope change | P2-T3 | TEST: PCW PCW-INV-OWN-NEW-FILE-*
- R-082 | Contract: an ownable missing test becomes a PF- row and a PREFLIGHT-FIX line | P2-T3 | TEST: PCW PCW-INV-ADD-ROW-*
- R-083 | Contract: the test path is added to the task text when the plan does not name it | P2-T3 | TEST: PCW PCW-INV-ADD-TASK-PATH-*
- R-084 | Contract: the test path is added to the Write Set when the plan has one | P2-T3 | TEST: PCW PCW-INV-ADD-WRITE-SET-*
- R-085 | Contract: a missing section is created only for a missing test, with only the missing rows | P2-T3 | TEST: PCW PCW-INV-CREATE-SECTION-*
- R-086 | Contract: the absence of the section is not a defect | P2-T3 | TEST: PCW PCW-INV-ABSENCE-VALID-*
- R-087 | Contract: a test named only in task text gains a row when the section exists | P2-T3 | TEST: PCW PCW-INV-TASK-TEXT-ONLY-*
- R-088 | Contract: a wrong task, a wrong test, or an unjustified NO-TEST: is corrected in place when a task can own the test | P2-T3 | TEST: PCW PCW-INV-CORRECT-ROW-*
- R-089 | Contract: no implementing task, or no task that can own the test, is substantive | P2-T3 | TEST: PCW PCW-INV-NO-TASK-*
- R-090 | Contract: design, scope, ordering, and unsatisfiable-condition defects stay substantive | P2-T3 | TEST: PCW PCW-INV-OTHER-SUBSTANTIVE-*
- R-091 | Contract: a one-line Size Justification is added when added rows exceed the guideline and none exists | P2-T3 | TEST: PCW PCW-INV-SIZE-LINE-*
- R-092 | Contract: preflight runs the validator on the edited plan before it returns | P2-T3 | TEST: PCW PCW-INV-RUN-VALIDATOR-*
- R-093 | Contract: ALL CLEAR may follow in-place additions | P2-T3 | TEST: PCW PCW-INV-CLEAR-AFTER-FIX-*, which asserts the kept sentence "`PREFLIGHT: ALL CLEAR` may follow in-place fixes"
- R-094 | Contract: the fix record is unchanged | P2-T3 | TEST: PCW PCW-INV-FIX-RECORD-*, which asserts the kept path `evidence/other/preflight-fixes.<timestamp>.md`
- R-095 | Contract: a plan still returns to the planner at most once | P2-T3 | TEST: PCW PCW-INV-ONE-RETURN-*, which asserts the kept sentence "At most one return."
- R-096 | Contract: in-place fixes cover task text and inventory rows | P2-T3 | TEST: PCW PCW-INV-FIX-SCOPE-* and PCW-INV-FIX-REGIONS-*
- R-097 | Executor agents: list every requirement before reading the inventory, and fix an ownable missing test in place | P2-T4 | TEST: PCW PCW-INV-EXEC-LIST-*
- R-098 | Executor agents and Codex executor skill: in-place fixes cover task text and the inventory only | P2-T4 | TEST: PCW PCW-INV-EXEC-FIX-SCOPE-* and PCW-INV-SKILL-FIX-SCOPE-*
- R-099 | The five phrases that pin the existing design check are kept | P2-T3, P2-T4 | TEST: PCW PCW-DESIGN-CHECK-<Copy> and PCW-DESIGN-CHECK-EXEC-<Id>, existing cases
- R-100 | The executor stop hook accepts ALL CLEAR with PREFLIGHT-FIX lines, unchanged | P2-T7 | TEST: validate-executor-output.Preflight.Tests.ps1, existing cases, with no edit
- R-101 | A preflight model run lists and settles every difference in round one | P2-T3 | NO-TEST: this is model behavior; the orchestrator's AC-13 replay record under evidence/other/ shows what was observed

### Planning, execution, and review

- R-102 | Contract requires one row per testable requirement in a new plan | P2-T3 | TEST: PCW PCW-INV-ONE-ROW-*
- R-103 | Contract states that a plan without the section stays valid | P2-T3 | TEST: PCW PCW-INV-OLD-PLANS-*
- R-104 | The validator accepts a plan without the section | P2-T1, P2-T2 | TEST: PY test_cli_accepts_plan_without_inventory; TS test_validate_artifact_accepts_plan_without_inventory
- R-105 | Contract states that the inventory governs and the named task adds the test | P2-T3 | TEST: PCW PCW-INV-GOVERNS-*
- R-106 | Executor agents: before completion, confirm that the test of every row exists and passes | P2-T4 | TEST: PCW PCW-INV-EXEC-COMPLETION-*
- R-107 | Executor agents: add a missing test under the row's task | P2-T4 | TEST: PCW PCW-INV-EXEC-ADD-MISSING-*
- R-108 | Codex executor skill states both completion duties | P2-T4 | TEST: PCW PCW-INV-SKILL-COMPLETION-*
- R-109 | Review agents: verify each row, the named test exists and asserts the requirement | P2-T4 | TEST: PCW PCW-INV-REVIEW-*, token for the named test
- R-110 | Review agents: verify that a NO-TEST: reason holds | P2-T4 | TEST: PCW PCW-INV-REVIEW-*, token for the reason
- R-111 | Review agents: a failing row is a Blocking finding | P2-T4 | TEST: PCW PCW-INV-REVIEW-*, token for the severity

### Design, compatibility, and ledger

- R-112 | The Python CLI rejects a plan with a G14 finding, with exit code 1 and the finding on standard error | P2-T1, P2-T2 | TEST: PY test_cli_rejects_plan_with_g14_finding
- R-113 | The TypeScript validator returns a G14 finding as an error | P2-T1, P2-T2 | TEST: TS test_validate_artifact_rejects_plan_with_g14_finding
- R-114 | The validator command line and result shape are unchanged | P2-T2 | TEST: test_validate_orchestration_artifacts_plan_gates.py test_plan_subparser_option_set_is_path_and_workspace_root and test_main_emits_blocking_error_on_stderr_and_exits_one, existing
- R-115 | Findings of G1 to G13 are unchanged | P2-T2 | TEST: test_plan_gate_parity.py test_parity_findings_match_expected_strings and test_plan_gate_document_parity.py test_document_gate_messages_match_expected_rows, existing
- R-116 | G13 results are unchanged | P2-T2 | TEST: test_plan_gate_guideline_cutoff.py test_guideline_boundary_rows and test_g13_message_states_the_guideline_that_applied, existing
- R-117 | jest.config.cjs holds the threshold entry for the new module | P2-T1, P2-T2 | TEST: TS declares the jest coverage threshold for plan-gate-inventory.ts
- R-118 | The Python discrimination documentation names G1 through G14 | P2-T1, P2-T2 | TEST: SCR test_discrimination_docstrings_name_g10, updated
- R-119 | The rule file has the G14 table row and the G1 through G14 shipped set | P2-T1, P2-T5 | TEST: DOC test_rule_file_states_g11_to_g14_sections, renamed from the G13 form
- R-120 | The rule file states the G14 severity in the correct place | P2-T1, P2-T5 | TEST: DOC test_rule_file_states_g11_to_g14_sections, heading order
- R-121 | The rule file states what G14 cannot detect | P2-T1, P2-T5 | TEST: DOC test_rule_file_states_g14_undetectable_omissions
- R-122 | The rule file no longer states the G13 shipped set | P2-T1, P2-T5 | TEST: SCR test_rule_file_documents_g10, updated
- R-123 | Every contract copy states the G1 through G14 shipped set | P2-T1, P2-T3 | TEST: DOC test_plan_contract_copies_carry_design_level_section, updated
- R-124 | The Claude contract copies no longer state the G13 shipped set | P2-T1, P2-T3 | TEST: SCR test_atomic_plan_contract_states_shipped_set_through_g10, updated
- R-125 | Both contracts describe G14 and its release limit in the Validator Gate section | P2-T1, P2-T3 | TEST: PCW PCW-INV-GATE-CLAUSE-*
- R-126 | Contract states that G14 cannot detect an omitted requirement | P2-T3 | TEST: PCW PCW-INV-G14-LIMIT-*
- R-127 | The repeated Phase 0 paragraphs occur once, in Phase 0 Requirements | P2-T1, P2-T3 | TEST: PCW PCW-INV-PHASE0-ONCE-*
- R-128 | Generated agents and the rule equal their sources and bundles | P2-T4, P2-T5 | TEST: HarnessGeneration.RepoGate.Tests.ps1, existing cases
- R-129 | Codex agent variants match their base agents | P2-T4 | TEST: test_generate_codex_agent_variants.py, existing cases, and the variant check of P2-T7
- R-130 | Claude and Codex bundle copies match | P2-T3, P2-T4, P2-T5 | TEST: test_push_down_claude_resource_contracts.py and test_push_down_codex_and_agents_resource_contracts.py, existing cases
- R-131 | Bundle copies of the four Copilot executors match | P2-T4 | TEST: test_single_pass_preflight_contracts.py test_copilot_bundle_copies_match_canonical, existing
- R-132 | The bundle copy of the Copilot feature-review agent matches | P2-T1, P2-T4 | TEST: PCW PCW-INV-REVIEW-PARITY-COPILOT
- R-133 | Entry 0018 is complete and agrees with its index row and patch name | P2-T6 | TEST: INDEX PRL-REAL-LEDGER-AGREES, existing
- R-134 | The stored patch matches the final tree, and all entries revert newest-first | P2-T6 | TEST: CHAIN PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS, existing
- R-135 | The files that this change creates are absent after the revert | P2-T6 | TEST: CHAIN PRC-LEDGER-END-STATE-RECORDED, existing
- R-136 | The reduction commit's subject carries the token, and the commit holds the entry, patch, and index row | P2-T7, P3-T4 | NO-TEST: a unit test cannot read the commit history of the change; the scope-check artifact of P3-T4 records the subject and file list
- R-137 | No hook or MCP tool schema file changes, and no preflight signal or line-format literal is added, removed, or renamed | P3-T4 | NO-TEST: this is a property of the branch diff; the scope-check artifact records the changed-file list and the changed lines that hold a preflight literal
- R-138 | New G14 and wording cases fail before the change | P1-T1, P1-T3, P2-T1 | NO-TEST: the state before the change cannot be observed afterward; the three fail-before artifacts under evidence/regression-testing/ record it
- R-139 | The new modules meet the coverage thresholds | P3-T3 | NO-TEST: coverage is measured by the gate run; the coverage-comparison artifact records the figures
