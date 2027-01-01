# preflight-reports-test-gaps-incrementally (Spec)

- **Issue:** #1332
- **Parent:** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Draft
- **Version:** 0.2
- **Research:** `research/2026-12-31-preflight-test-inventory-research.md`

## Context

Single-pass preflight reports a different subset of missing tests in each round. A plan may return to the planner once, so gaps first reported in round two halt preparation with `validator_failed`. This was observed on #1294, #1298, #1326, #1327, #1328, and #1330; `issue.md` lists the rounds. In each case the defect was a missing test for a stated requirement, not a design defect.

Expected behavior: preflight round one lists every testable requirement, compares the list with the plan, and settles every difference. A missing test that an existing task can own is added in place and does not consume the planner revision.

## Root Cause

- `### Single-Pass Preflight` in the `atomic-plan-contract` skill already forbids stopping early, but it requires no enumeration, so the gaps found depend on what the reader notices.
- The plan holds no list of testable requirements. `AC-MAPPING:` stops at acceptance criteria, above the level of rules, fields, and error codes.
- Every missing test is classed as substantive, so it is returned to the planner even when an existing task could own it.

## Scope

In scope:

- A `## Requirement Test Inventory` section in plans, and validator rule G14 that checks its rows in Python and TypeScript.
- Preflight, execution, and feature-review duties for that inventory, in the Claude, Codex, and Copilot surfaces.
- Process-reduction ledger entry 0019.

Out of scope:

- Changes to hooks, preflight signals, orchestrator skills, or the MCP input or output schema.
- Changes to G13 or to any other existing rule.
- Changes to existing plans, which stay valid without the section.
- Spec line anchors, which `issue.md` suggests. G11 blocks line citations in a plan, so rows cite spec headings or requirement text.
- A deterministic check that the inventory is complete or that preflight derived its list independently. Neither can be checked mechanically.

## Requirements

Each requirement is stated once. Numbers are stable identifiers for the plan's inventory.

### Row format

1. The section heading is `## Requirement Test Inventory`. In a new plan it follows the last phase.
2. Each row is one physical line in one of these forms:

   ```text
   - R-001 | <requirement> | P2-T1 | TEST: <test file and test name>
   - R-002 | <requirement> | P2-T1, P3-T2 | NO-TEST: <reason, and the evidence that shows it>
   - PF-001 | <requirement> | P2-T1 | TEST: <test added by preflight>
   ```

3. The ID prefix states the author: `R-` for the planner and `PF-` for preflight.
4. `TEST:` may name an existing test that the plan does not edit. `NO-TEST:` is used only when no unit test can observe the requirement.

### G14 predicate

5. G14 evaluates only the lines returned by `unfenced_lines` (`unfencedLines` in TypeScript). Fenced text, including a fenced heading, row, or task line, is therefore ignored, and CR LF, LF, and CR text give the same findings and line numbers.
6. A section opens at a line matching `^##[ \t]+Requirement Test Inventory[ \t]*$`, compared case-sensitively. It ends at the next line matching `^#{1,2}(?:[ \t]|$)` or at the end of the document. Deeper headings do not end it. A repeated inventory heading opens another section.
7. A document with no such section produces no G14 finding.
8. A bullet is a section line matching `^[ \t]*[-*+](?:[ \t]|$)`. Every other section line (prose, blank line, deeper heading, or HTML comment line) is ignored. Multi-line comments are not tracked, so a bullet inside one is evaluated.
9. A bullet is a well-formed row when it starts with `- ` in the first column and the text after that prefix, passed through `normalize_plan_whitespace` and split on ` | `, gives exactly these non-empty fields:
   - ID: the whole field matches `(?:R|PF)-[0-9]+`.
   - Requirement: any text. A pipe without a space on both sides is not a separator.
   - Tasks: the whole field matches `P[0-9]+-T[0-9]+(?:, ?P[0-9]+-T[0-9]+)*`.
   - Coverage: starts with `TEST:` or `NO-TEST:`. The rest, trimmed, is the coverage value.

   Matching is case-sensitive and digits are ASCII. A blank coverage value is reported by requirement 13, not as a malformed row.
10. **No row.** A section with no bullet is reported at its heading:
    ``Line N: section `## Requirement Test Inventory` carries no row; add one row per testable requirement of the spec.``
11. **Malformed row.** A bullet that is not a well-formed row is reported once and is not checked further:
    ``Line N: requirement test inventory bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end the row with `NO-TEST: <reason and evidence>`.``
12. **Duplicate ID.** Each well-formed row whose ID text equals that of an earlier well-formed row in any inventory section is reported. `R-1` and `R-001` are different IDs.
    ``Line N: requirement test inventory ID `<id>` is already used by an earlier row; give each row a unique ID.``
13. **Blank or placeholder value.** A coverage value is reported when it is blank, when it equals `TBD`, `TODO`, `N/A`, `none`, or `-`, or when the whole value matches `<[^<>]*>`. This comparison ignores ASCII case. A longer value that only contains one of these is accepted.
    ``Line N: requirement test inventory row `<id>` has a blank or placeholder `<TEST: or NO-TEST:>` value; name the test, or state the reason and its evidence.``
14. **Unknown task.** Each distinct task ID in a row that is not the ID of an unfenced line matching `G13_TASK_PATTERN` anywhere in the plan is reported, in field order.
    ``Line N: requirement test inventory row `<id>` names task `<task id>`, which is not a task line of this plan; name an existing task.``
15. In the texts above, `N` is the physical line number, and `<id>`, `<task id>`, and `<TEST: or NO-TEST:>` are replaced by the row's own values. All other text is literal. The strings are identical in Python and TypeScript, and no value is rendered with `repr` or an equivalent.
16. Findings appear in line order. Within one row the order is duplicate ID, unknown task, blank or placeholder value.
17. G14 ships on the Blocking channel. It runs on every plan validation, with or without a repository context, after G11 to G13.

### Preflight

18. Before reading the plan's inventory, preflight lists every testable requirement of `spec.md`, section by section: each rule, parameter, field, boundary, and error code. When the folder has no `spec.md`, it uses the acceptance criteria of `issue.md`.
19. Preflight then compares that list with the inventory and the task text, and settles every difference in round one, either in place or as a `PREFLIGHT-DEFECT:` line.
20. An existing task **can own** a test when all of these hold:
    - the task implements the requirement, and the test verifies behavior that the task delivers;
    - everything the test needs is delivered by that task or by an earlier one;
    - adding the test requires no added, removed, split, or reordered task, and no change to the design or scope.

    Naming a new test file in the task text is not, by itself, a scope change.
21. When a test is missing and an existing task can own it, preflight adds a `PF-` row and reports `PREFLIGHT-FIX:`. It adds the test file path to that task's text when the plan does not name it, and to `## Write Set` when the plan has that section.
22. When the plan has no inventory section, preflight creates one only if a test is missing, and adds only the missing rows. The absence of the section is not a defect.
23. When the plan has the section and a test is named only in task text, preflight adds the row in place.
24. When a row names the wrong existing task or test, or uses `NO-TEST:` although a test is possible, preflight corrects it in place if an existing task can own the test.
25. These remain substantive and return to the planner: a requirement with no implementing task; a test that no existing task can own; and every design, scope, ordering, or unsatisfiable-condition defect.
26. When added rows take the plan over the G13 guideline, preflight adds a one-line `## Size Justification` if the plan has none.
27. Preflight runs the validator on the edited plan before it returns. `PREFLIGHT: ALL CLEAR` is returned when no substantive defect remains, including after in-place additions. The fix record and the at-most-one-return rule are unchanged.

### Planning, execution, and review

28. The contract requires the section in a new plan, with one row per testable requirement. The validator does not require it.
29. Where task text is shorter than the inventory, the inventory governs: the named task adds the test.
30. Before completion, the executor confirms that the test of every `TEST:` row exists and passes, and adds a missing one under the row's task.
31. Feature review verifies every row: the named test exists and asserts the requirement, or the `NO-TEST:` reason holds. A failing row is a Blocking finding.

## Design

The recommended design in the research is adopted, including its corrections, file list, and rejected alternatives.

### Validator

- Create `scripts/dev_tools/plan_gate_inventory.py` and its twin `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts`. Reuse the existing line splitter, fence handling, whitespace normalization, and task pattern.
- Call each from its `plan_gate_discrimination` / `plan-gate-discrimination` module after the document gates.
- Add a per-file `coverageThreshold` entry for the new module in `extensions/drm-harness/jest.config.cjs`.
- Do not add G14 to `plan_gate_document.py`, which is close to the file-size guidance.

### Contract, agents, and rule

- Apply changes A to D and F to I of `## Wording Changes` in the research. Change A also carries the definition in requirement 20 and the row correction in requirement 24, which the proposed text omits. The phrases pinned by `planning-contract-wording.Tests.ps1` are kept.
- Edit the Claude and Codex contracts separately; they are native files, not generated from one source.
- Edit the generator sources for `atomic-executor`, `feature-review`, and `plan-acceptance-gates`, then run `Invoke-HarnessGeneration.ps1` and `generate_codex_agent_variants.py`. Update the `.github` executors, the Codex `atomic-executor` skill, and all bundle copies.
- The rule file documents G14, its severity, and the omissions it cannot detect, and states the shipped set as G1 through G14.
- Change E is not part of this change. Issue #1335 removes the repeated `Output Summary:` paragraph at the end of `## Non-Overridable Evidence Path Clause` and keeps the three lines above it, which repeat `## Phase 0 Requirements`. The merge of that branch keeps its text.

### Process-reduction ledger

- Requirement 21 moves a defect class from "returned to the planner" to "fixed in place", which reduces what the gate returns. Create `.dev/engineering/process-reductions/0019-<short-name>.md`, its stored patch, and its index row in the commit that makes the reduction, with `reduction: 0019` in the subject.
- The stored patch covers every changed path that an earlier entry records, including the shipped-set sentences of entry 0008.
- Generate the patch after the last wording edit, and regenerate it after any later fix or merge from `main`. If 0018 is taken on `main` at merge time, use the next free number throughout.

## Compatibility and Constraints

- The validator's command line, exit codes, and result shape are unchanged.
- The installed MCP validator applies G14 only after an extension release. Until then the Python CLI applies it.
- The executor stop hook already accepts `PREFLIGHT: ALL CLEAR` with `PREFLIGHT-FIX:` lines when the fix record exists.
- #1288 edits the same contract files in another section, and #1294 edits `jest.config.cjs`. Small merge conflicts are possible.

## Test Strategy

- **Unit tests, both runtimes, in-memory text:** `tests/scripts/dev_tools/test_plan_gate_inventory.py` and `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts` cover each requirement under `### G14 predicate`, with a passing and a failing case for each reported condition and one case showing that a finding reaches the validator's error output.
- **Parity tests:** `test_plan_gate_inventory_parity.py` and `plan-gate-inventory-parity.test.ts` compare inputs and exact finding strings, following the G11 to G13 parity tests.
- **Wording tests:** `planning-contract-wording.Tests.ps1` gains tokens for the inventory, preflight, execution, and review duties. `test_plan_gate_document_docs.py` and `test_plan_gate_scratch_docs.py` move to the new shipped set.
- **Existing contract tests:** generation, push-down, wrapper, single-pass preflight, and ledger chain tests run unchanged.
- **Fail-before evidence:** the new G14 and wording cases are run before the change, and the failures are recorded under `evidence/regression-testing/`.
- **Manual replay (not a CI gate):** run preflight, with this branch's contract and executor text, on a scratch copy of the recorded #1298 plan and spec. Record the plan version used and all round-one findings. For each missing test that `issue.md` lists for #1298, record whether round one reported it, did not report it, or found it already covered in that version. No result is promised, because this is a model run.

## Acceptance Criteria

- [x] AC-1: Python and TypeScript unit tests cover every requirement under `### G14 predicate` and pass.
- [x] AC-2: Parity tests pass and show identical G14 finding strings in both runtimes for the same inputs.
- [x] AC-3: A plan with no inventory section produces no G14 finding, and the existing G1 to G13 tests pass with no change to their expected findings, including those for G13.
- [x] AC-4: The Python CLI and the TypeScript validator both reject a plan that has a G14 finding.
- [x] AC-5: Both contracts state the requirements under `### Preflight`, including the definition of "can own", and wording tests assert this.
- [x] AC-6: The contract states requirements 28 and 29, the executor agents state requirement 30, and the feature-review agents state requirement 31 with the Blocking severity; wording tests assert each.
- [x] AC-7: The plan-acceptance-gates rule and both contracts document G14 and state the shipped set as G1 through G14, and the documentation tests pass.
- [x] AC-8: The harness generation check, the Codex variant check, and the push-down resource contract tests pass, showing that generated files and bundle copies match their sources.
- [x] AC-9: The branch diff against `main` changes no file under `.claude/hooks/` or `.codex/hooks/`, no preflight signal, and no MCP tool schema.
- [x] AC-10: Ledger entry 0019, its stored patch, and its index row exist, the reduction commit's subject carries the entry's `reduction:` token, and `ProcessReductionChain.Ledger.Tests.ps1` passes on the final tree.
- [x] AC-11: Fail-before evidence for the new G14 and wording tests is recorded under `evidence/regression-testing/`.
- [x] AC-12: The new modules meet the repository coverage thresholds, and `jest.config.cjs` carries a threshold entry for the TypeScript module.
- [x] AC-13: The replay comparison described in `## Test Strategy` is recorded under `evidence/other/`. This criterion is met by the complete record, whatever the comparison shows. If the replay cannot run, the record states the reason.
- [x] AC-14: The formatting, linting, type-checking, and test stages for Python, TypeScript, and PowerShell pass in one clean pass.
- [x] AC-15 (CI-dependent): All required CI checks pass at the pull request head.

## Risks

- The planner and preflight can omit the same requirement. The independent list in requirement 18 lowers this risk but does not remove it, and no check enforces the reading order.
- A wrong `NO-TEST:` reason passes G14. Preflight and feature review judge it.
- Long inventories add context and move test work from planning to execution, so execution of an affected plan may take longer.
- To roll back, follow `## Revert Steps` of entry 0019.
