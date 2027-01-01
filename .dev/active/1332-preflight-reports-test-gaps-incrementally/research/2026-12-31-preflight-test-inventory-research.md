# Preflight Test Inventory: Research (Issue #1332)

Date: 2026-12-31. Method: file reads and searches only. No test, validator, or generator was run, so statements about test behavior come from reading the test source. Character counts are estimates.

## Decision Summary

Adopt the candidate design with these corrections:

1. The root cause is the absence of an enumeration step. `### Single-Pass Preflight` already says "Review the entire plan in one pass" and forbids stopping early. A stronger prohibition would not help; a required list, made from the spec before the plan's list is read, would.
2. A plan file carries `## Requirement Test Inventory` with one bullet row per requirement. New rule G14 checks it when present.
3. A missing test that the implementing task can own becomes an in-place fix (`PREFLIGHT-FIX:`). A missing implementing task stays substantive.
4. The execution and review duties are one bullet each, in source sections already shared by the Claude and Codex agents.
5. The premise that agents load the executor's preflight text twice is wrong. The source holds two versions, but `atomic-executor.json` renders `preflight-validation` for Claude and `preflight-validation-2` for Codex. Merging them saves no agent context.
6. The change needs ledger entry 0018, and that entry also resolves the collision with `patches/0008-g13-guideline-cutoff.patch` (see Interactions).

No hook, signal, orchestrator, or MCP input-schema change is needed.

## Evidence From Prior Plans

| Plan | Mechanism | Result |
|---|---|---|
| #1327 | `## Spec Rule Test Inventory`: table `ID, Spec rule, Task, Kind, Test`, rows R-001 to R-145, then an index from acceptance criteria back to rows | Zero missing tests at preflight, per the delegation |
| #1298 | Prose status line describing a "spec-rule completeness pass", with cases added inside long task text | Gaps still found in round four, per `issue.md` |

What made #1327 complete:

- Rows were taken from the spec section by section (rules, parameters, fields, boundaries, reason codes), not only from acceptance criteria.
- Each test was named down to the table-test row label.
- Rows without a unit test used kind `X` (existing suite), `E` (evidence check), or `P` (policy only), with a stated reason.
- Rows marked `+` were tests that the enumeration itself added.
- The preamble states "where a task text is shorter the inventory governs."

`### Planner Internal Review Record` already requires `AC-INVENTORY:` and `AC-MAPPING:`. That mapping stops at acceptance criteria, which explains why it did not prevent gaps at rule and field level.

## Row Format

```text
## Requirement Test Inventory

- R-001 | <requirement> | P2-T1 | TEST: <test file and test name>
- R-002 | <requirement> | P2-T1, P3-T2 | NO-TEST: <reason, and the evidence that shows it>
- PF-001 | <requirement> | P2-T1 | TEST: <test added by preflight>
```

- Exactly four fields separated by ` | `. A requirement that needs a pipe character is reworded.
- ID: `R-<digits>` from the planner, `PF-<digits>` from preflight. The prefix is the "added by preflight" mark, so no fifth field is needed.
- Task field: one or more comma-separated task IDs that exist in the plan.
- `TEST:` may name an existing, unedited test.
- `NO-TEST:` makes an exemption visible. Preflight and feature review each judge its reason.
- A row must not start with `- [`, because the plan structure check and the executor stop hook read those lines as tasks.

### G14 predicate (Blocking)

It runs only when an unfenced `## Requirement Test Inventory` heading exists. The section ends at the next level-one or level-two heading.

| Reported | Not detectable by G14 |
|---|---|
| Section with no row | A requirement omitted from the inventory |
| Bullet that is not a well-formed row | A named test that does not exist or does not assert the requirement |
| Duplicate ID | An unjustified `NO-TEST:` |
| Blank or placeholder test or reason (`TBD`, `TODO`, `N/A`, `none`, `-`, `<...>`) | A row assigned to the wrong existing task |
| Task ID absent from the plan's canonical task lines | |

The right-hand column is covered by preflight's own derivation, by execution, and by feature review. Prose lines and HTML comments in the section are ignored. Findings use the existing `Line N: ` prefix, with values in backticks and never `repr`.

## Behavior Semantics

Preflight order, within the existing single pass:

1. List every testable requirement from `spec.md`, or from the acceptance criteria of `issue.md` when there is no spec, before reading the plan's inventory.
2. Compare that list with the inventory and the task text.
3. Handle every difference in the same round:

| Difference | Action |
|---|---|
| Implementing task exists; test missing | Add a `PF-` row; report `PREFLIGHT-FIX:` |
| Test named in task text but not in the inventory | Not a defect when the plan has no section; otherwise add the row |
| No implementing task | `PREFLIGHT-DEFECT:` |
| Test needs a design, scope, or ordering change, or a new task | `PREFLIGHT-DEFECT:` |
| `NO-TEST:` reason is wrong and a test is possible | Correct the row in place |

4. Run the validator on the edited plan. Return `PREFLIGHT: ALL CLEAR` when no substantive defect remains.

"Can own" means the test fits the task's existing purpose. When its file is not yet named in the plan, preflight adds the path to that task's text, which the in-place rule already permits. If the plan carries the `## Write Set` section that #1288 introduces, the path is added there too.

A plan without the section stays valid. Preflight adds the section only when a test is missing, and then with only the missing rows. The contract requires the section in newly written plans; the validator does not, so existing plans are unaffected.

## Wording Changes

`planning-contract-wording.Tests.ps1` pins five phrases in the design check. The proposals below keep all five: `Run the design check`, `no new delegation`, `no new artifact`, `the task that implements it and the test that would fail if the rule were broken`, `is a substantive defect`.

**A. Contract, design-check bullet** (identical in the Claude and Codex contracts). Replace the whole bullet, about +150 characters:

> **Run the design check.** Within the same single pass, with no new delegation and no new artifact, the preflight executor first lists every testable requirement of the feature's spec.md (or the Acceptance Criteria of issue.md when the folder has no spec.md), section by section: each rule, parameter, field, boundary, and error code. It then compares that list with the plan and settles every difference in this round, naming for each requirement the task that implements it and the test that would fail if the rule were broken. A requirement with no implementing task, or whose test no existing task can own, is a substantive defect. Any other missing test is a trivial defect: add a `PF-` row to `## Requirement Test Inventory`, creating the section with only the missing rows when it is absent.

**B. Contract, fix bullet.** Replace "in task text only" with "in task text and the test inventory only", and "edits task text and plan preamble" with "edits task text, plan preamble, and test-inventory rows". About +45 characters.

**C. Contract, new bullet under `## Design-Level Plan Contract (Mandatory)`.** About +650 characters:

> **Requirement test inventory.** A new plan carries `## Requirement Test Inventory` after its last phase, with one row per testable requirement of the spec (rule, parameter, field, boundary, error code), taken section by section: `- R-001 | <requirement> | <task IDs> | TEST: <named test>`, or `NO-TEST: <reason and evidence>` when no unit test can observe it. The inventory governs where task text is shorter: the named task adds the test. Rule G14 checks the rows; it cannot detect an omitted requirement. A plan without the section stays valid.

**D. Contract, `## Validator Gate`.** Change "G1 through G13" to "G1 through G14" in the shipped-set sentence, and add one clause describing G14. About +120 characters.

**E. Contract, removal.** The end of `## Non-Overridable Evidence Path Clause` repeats two paragraphs from `## Phase 0 Requirements` verbatim ("For short-path/minimal-audit plans, Phase 0 evidence is incomplete unless..." with its bullets, and "`Output Summary:` is mandatory for each command-step artifact..."). Remove the second occurrence in both contracts. About -650 characters. Entry 0005 records this region, so entry 0018 must cover the removal.

Net contract change: about +300 characters per loaded copy.

**F. Executor source, both preflight sections.** Replace the design-check sentence. About +60 characters per rendered agent:

> Run the design check: within this same pass, with no new delegation and no new artifact, list every spec requirement before reading the plan's inventory, then name for each the task that implements it and the test that would fail if the rule were broken; a gap with no task to own it is a substantive defect, and any other missing test is fixed in place as an inventory row.

Also change "in task text only" to "in task text and the test inventory only" in both sections.

**G. Executor source, `completion-requirements`** (shared by both outputs). Add: "Before completion, confirm that every `## Requirement Test Inventory` row's test exists and passes; add a missing one under the row's task."

**H. Feature-review source, `constraints`** (shared by both outputs). Add: "When the plan carries `## Requirement Test Inventory`, verify each row: the named test exists and asserts the requirement, or the `NO-TEST:` reason holds. A failing row is a Blocking finding."

**I. Four `.github` executors and `.agents/skills/atomic-executor/SKILL.md`.** Apply the F wording to the executors. In the skill, step 3 changes only "in task text only".

## File List

### Validator

| File | Change |
|---|---|
| `scripts/dev_tools/plan_gate_inventory.py` | Create. Reuse `unfenced_lines`, `G13_TASK_PATTERN`, and `BLOCKING_CHANNEL` from `plan_gate_document.py` |
| `scripts/dev_tools/plan_gate_discrimination.py` | One import, one call after `evaluate_document_gates`, docstrings |
| `extensions/drm-harness/src/lib/validate/plan-gate-inventory.ts` | Create the twin |
| `extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts` | Same wiring and comments |
| `extensions/drm-harness/jest.config.cjs` | Per-file `coverageThreshold` entry (85 lines, 75 branches); the config has no global key |

`validate_orchestration_artifacts.py` and `plan_gate_document.py` (495 lines) need no edit.

### Contract, agents, and rule

| Edit by hand | Copies and outputs |
|---|---|
| `.claude/skills/atomic-plan-contract/SKILL.md` | Bundle under `resources/claude-customizations/` |
| `.agents/skills/atomic-plan-contract/SKILL.md` | Bundle under `resources/codex-and-agents-customizations/` |
| `.agents/skills/atomic-executor/SKILL.md` | Bundle under `resources/codex-and-agents-customizations/` |
| `scripts/harness-generation/sources/agents/atomic-executor.md` | `.claude/agents/atomic-executor.md`, `.codex/agents/atomic-executor.toml` and its variants, bundles |
| `scripts/harness-generation/sources/agents/feature-review.md` | `.claude/agents/feature-review.md`, `.codex/agents/feature-review.toml` and its variants, bundles |
| `scripts/harness-generation/sources/rules/plan-acceptance-gates.md` and `.json` (`description`) | `.claude/rules/plan-acceptance-gates.md`, bundle |
| `.github/agents/atomic_executor.agent.md`, `csharp-`, `powershell-`, and `python-atomic-executor.agent.md` | Bundles under `resources/customizations/` |

All bundle roots are under `extensions/drm-harness/`. The two contracts are independent: `config/harness-parity-matrix.json` marks the skill `native`. Run `Invoke-HarnessGeneration.ps1`, then `generate_codex_agent_variants.py`. A search of `Invoke-HarnessGeneration.ps1` found no reference to the bundle folder, so the plan should copy the Claude bundles explicitly and let the push-down tests confirm parity.

The rule file needs these edits: title, introduction, modules sentence, Rule Table row, shipped-set sentence, a Severity Decisions subsection, and the Enforcement bullets, including the one about `validate-planner-output.ps1`. Its `paths:` globs (`plan_gate_*`, `plan-gate-*`) already reach the new modules.

### Can stay unedited

- `.claude/skills/orchestrate`, `.agents/skills/orchestrate`: they defer to `### Single-Pass Preflight` and already permit `PREFLIGHT-FIX:` with `ALL CLEAR`.
- `sources/agents/atomic-planner.md`, `.agents/skills/atomic-planner`, `.github` planning agents: they defer to the contract for plan content.
- `feature-review-workflow`: bullet H covers the duty.
- `.claude/hooks/validate-executor-output.ps1` and `validate-planner-output.ps1`.

### Tests

| Test | Required change |
|---|---|
| `test_plan_gate_inventory.py` and `plan-gate-inventory.test.ts` | Create |
| `test_plan_gate_inventory_parity.py` and `plan-gate-inventory-parity.test.ts` | Create, following `test_plan_gate_document_parity.py`: the Python `_ROWS` strings must appear verbatim in the Jest file. No shared fixture file exists |
| `test_plan_gate_document_docs.py` | Update `_RULE_TOKENS` and `_SHIPPED_SET` to G14 |
| `test_plan_gate_scratch_docs.py` | Update the shipped-set constants and the docstring assertion; add the G13 sentences to the superseded lists |
| `planning-contract-wording.Tests.ps1` | Existing tokens still pass; add tokens for the inventory heading, `PF-`, and the review and completion bullets |
| `test_single_pass_preflight_contracts.py`, `test_codex_agent_wrapper_contracts.py`, `HarnessGeneration.RepoGate.Tests.ps1`, both push-down resource contract tests | Run unchanged |

### Ledger

- `.dev/engineering/process-reductions/0018-<short-name>.md`, its patch, and the README index row.

## Interactions

- **Ledger.** Moving a class of defect from "returned to the planner" to "fixed in place" reduces what the gate returns. The README requires an entry in the same commit, with `reduction: 0018` in the subject.
- **Patch 0008.** Its hunks carry the "G1 through G13" sentences in the contracts, the rule, and a test. Entries revert newest-first, so a 0018 stored patch that covers every changed path restores that text before 0008 is reverted. Patch 0008 then needs no edit. Entry 0008 used the same method over 0001 and 0006. The same applies to region E in entry 0005. `ProcessReductionChain.Ledger.Tests.ps1` is the proof and must run after the patch is generated.
- **G13 size guideline.** `plan_size` counts every physical line, so a long inventory can exceed 250 lines. Recommendation: do not change G13. A non-empty `## Size Justification` already exonerates, and #1327 used one. Preflight adds a one-line justification when its rows cause the excess. Excluding inventory lines would alter two runtimes, the rule text, and entry 0008's subject.
- **G1 to G9.** The command extractor closes its window at any heading, so rows are attributed to no task and produce no finding. G5 exoneration searches the whole plan, so a literal quoted in a row can exonerate a search assertion. This is a small existing weakness that applies to any plan text.
- **G11 and G12.** They scan rows like other text. Rows must cite spec headings, not lines. `issue.md` suggests "spec line anchors"; G11 would block those, so the spec should drop that idea.
- **Executor stop hook.** `Get-PreflightRunBlockDecision` accepts `ALL CLEAR` with `PREFLIGHT-FIX:` when the `preflight-fix-record:` file exists. `Get-TouchedLanguagesFromPlan` reads paths across the whole plan, so a row naming a test in another language adds a status line requirement for that language.
- **Release lag.** The installed MCP validator applies G14 only after a release. Until then the planner's MCP self-check does not report it, and preflight applies it through the Python CLI.

## In-Flight Overlap

| Issue | Shared files | Assessment |
|---|---|---|
| #1288 | All four `atomic-plan-contract` copies (P3-T5, unchecked when read) | It edits `## Canonical Plan Format`; this change edits other sections. A textual merge is likely clean. The stored patch must be regenerated if its context moves |
| #1294 | `extensions/drm-harness/jest.config.cjs` (P3-T1, unchecked when read) | Both add a `coverageThreshold` entry; a small conflict is possible. No contract, executor, or review edit was found in the part of the plan read |

No `0018` entry was found in the checkouts under the source folder. The number should be confirmed at merge.

## Requirements Mapping

| Required outcome | Mechanism | Proof |
|---|---|---|
| Complete inventory, reported in round one | Changes A, C, F | Wording tests; replay below |
| Deterministic check for a row with no test | G14 | Unit and parity tests |
| Missing tests do not halt | Changes A, B; unchanged hook | Wording tests; existing hook tests |
| Execution adds, review verifies | Changes G, H | Wording tests |
| Older plans stay valid | G14 runs only when the section exists | Unit test with no section |

The unfilled `spec.md` should take its acceptance criteria from this table. No numeric criterion is proposed, so no numeric derivation is supplied.

## Testing Implications

- Unit cases, in both runtimes with in-memory text: no section; valid `TEST:` and `NO-TEST:` rows; `PF-` row; several task IDs; each reported condition in the G14 table; heading inside a fence; section ended by a level-one and a level-two heading; CRLF text; prose and comment lines ignored.
- One wiring case per runtime showing that a G14 finding reaches the error channel.
- Fail-before evidence: the new wording tokens and G14 cases fail before the edits.
- Replay: run preflight on the recorded #1298 plan and compare round-one findings with the recorded rounds. This is a model run, so it is manual evidence and not a CI gate.

## Automation Feasibility

- Fully automatable: validator modules, tests, generation, bundle copies, ledger patch, and all checks. No credential, external service, or owner action is required.
- Automatable with judgment: the replay, because the comparison of findings needs reading.
- Not automatable by a deterministic check: proof that preflight derived its list independently, or that the inventory is complete.
- Deferred: MCP enforcement of G14, which depends on an extension release.

## Pre-Mortem

- Review checklists: a reviewer may treat the reclassification as an unrecorded gate reduction. The plan must create entry 0018 in the same commit as the reduction, with the token in the subject.
- Coverage: the new TypeScript module fails Jest if the per-file threshold entry is missing or its branches are untested. Add the entry and one case per branch in both runtimes.
- Mirror parity: contract, executor, review, rule, and Copilot copies can drift. Edit sources, run both generators, copy the Claude bundles, and run the push-down and generation checks in the same phase. The execution-environment brief states no fact this change alters.
- File size: `plan_gate_document.py` is at 495 lines and must not receive G14. `plan_gate_discrimination.py` is at 417 and gains a few lines.
- Test isolation: all plan text is built in memory. Documentation and ledger tests read committed files and write nothing.
- CI-only behavior: the ledger chain test fails if the 0018 patch does not match the final tree. Generate the patch after the last wording edit and regenerate it after any fix or merge from `main`.
- Evidence: a wording test can pass while behavior is unchanged. Record the replay result under `<FEATURE>/evidence/other/` and fail-before runs under `<FEATURE>/evidence/regression-testing/`.

## Rejected Alternatives

- Table rows, as in #1327: more characters per row and harder to parse.
- Separate inventory file: a new artifact that can diverge from the plan.
- New preflight signal such as "clear with test gaps": needs hook, contract, and orchestrator changes.
- G14 as a Warning: does not stop an incomplete inventory.
- Prose instruction only: #1298 shows gaps remain.
- Extending `AC-MAPPING:`: acceptance-criteria level only, and not in the plan file.
- Making the section mandatory in the validator: would invalidate existing plans.
- Leaving the text at "G1 through G13": avoids test edits but makes the shipped-set statement false.

## Open Risks

1. The planner and preflight can omit the same requirement. The independent list lowers this risk; nothing removes it.
2. Preflight could read the plan's inventory first and confirm it. The instruction sets the order, but no check enforces it.
3. A wrong `NO-TEST:` reason passes G14 and depends on review.
4. Long inventories add context for the executor and reviewer. #1327 needed 145 rows. The contract saving in E is small by comparison.
5. The extra test work moves from planning to execution, so execution time for an affected plan may rise.
6. Not verified: that the 0018 patch reverts cleanly, and that `Invoke-HarnessGeneration.ps1` leaves the Claude bundles unwritten. The plan should check both early.
