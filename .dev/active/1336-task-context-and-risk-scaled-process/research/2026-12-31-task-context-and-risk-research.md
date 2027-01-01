# Research: task context and risk-scaled process (Issue #1336)

- Issue: #1336
- Date: 2026-12-31
- Method: Read, Grep, and Glob over the sibling worktree. No test, validator, or command was run.
- Paths are relative to the worktree root. Line numbers locate evidence only; the spec and plan cite symbols.

## Summary of the Recommendation

1. **Context block.** A new validator rule G15 requires a short `Context:` block under each plan task that changes code. Anchors are symbols and signatures, never line numbers. It applies only to plan files stamped at or after a G15 cutoff.
2. **Route rule.** One pure rule reads a closed set of boolean risk signals. Every signal recorded as `false` selects `small`. Any `true`, missing, unknown, or non-boolean value selects `large`. File count no longer decides an orchestrated route.
3. **Shorter path.** The existing small/minor-audit path runs one plan, one executor delegation that performs preflight and then executes, task checks, the final QA loop, independent `feature-review`, and CI. The Phase-0-only run is removed.
4. **Escalation.** The executor stops at a task boundary with a `ROUTE-ESCALATION:` line. The orchestrator moves the item one way, from `small` to `large`.

## A. Context Block

### A1. Current contract

- `## Design-Level Plan Contract (Mandatory)` in `atomic-plan-contract` already requires each task to name files, symbols, behavior, tests, and an acceptance condition. It forbids line numbers, `path:line`, `#L` anchors, and commit SHAs.
- G11 and G12 (`scripts/dev_tools/plan_gate_document.py`) enforce that as Blocking findings. G11 also matches the path form inside inline code.
- The `.claude` and `.agents` copies of the contract are two separate sources; neither is generated from the other. Each has one bundle copy. The `.github` copy is recorded in `config/harness-parity-matrix.json` as superseded by the `.agents` copy.
- `atomic-planner` restates the contract in one paragraph and is generated from `scripts/harness-generation/sources/agents/atomic-planner.md`.

**Reconciliation.** The issue asks for "line anchors or signatures" and also states that line anchors go stale. Use the alternative the issue already allows: a path plus a symbol or signature. G11 and G12 stay unchanged.

### A2. How G14 was added, and the model for G15

- G14 is a separate module in each runtime (`plan_gate_inventory.py`, `plan-gate-inventory.ts`) called last from `evaluate_plan_gates` and `evaluatePlanGates`. It is document-level, needs no repository context, and uses identical ASCII patterns and messages.
- Its tests are a unit test and a parity test per runtime, rule-file assertions in `test_plan_gate_document_docs.py` and `test_plan_gate_scratch_docs.py`, `PCW-INV-` wording cases, and a `coverageThreshold` entry in `extensions/drm-harness/jest.config.cjs`.
- `plan_gate_document.py` has 495 lines, so G15 belongs in its own module.
- G13 selects its guideline through `plan_file_stamp` and `PLAN_GUIDELINE_CUTOFF`: the stamp in the file name is compared as a string with the cutoff of its own zone (America/New_York for `plan.<stamp>.md`, UTC for remediation shapes). The plan path arrives as its own parameter in both runtimes.

### A3. Recommended rule G15

Syntax, placed under the task line:

```text
- [ ] [P1-T2] Add the context gate in `scripts/dev_tools/plan_gate_context.py`; <behavior and acceptance>
  - Context:
    - Edit: `scripts/dev_tools/plan_gate_context.py` | `evaluate_context_gates(report, text, *, plan_path=None)`
    - Match: `scripts/dev_tools/plan_gate_inventory.py` | `evaluate_inventory_gates(report, text)`
    - Test: `tests/scripts/dev_tools/test_plan_gate_context.py` | `test_missing_block_is_reported`
```

| Element | Rule |
|---|---|
| Header | `  - Context:`, once in the task window |
| Row | `    - <Edit, Match, or Test>: ` then a backticked path, ` \| `, and a backticked symbol, signature, heading, or test name |
| Bound | 1 to 6 rows, with at least one `Edit` row |
| `Edit` | A symbol the task creates or changes |
| `Match` | An interface the task must conform to and does not edit |
| `Test` | The test that proves the task. Required by the contract text, not by the validator |

**Which tasks need the block.** The decision uses only the plan text. A task changes code when all of these hold:

1. It is an unfenced canonical task line (`G13_TASK_PATTERN`).
2. Its phase is not Phase 0 and, when the highest phase number is 2 or more, is not the highest-numbered phase.
3. It does not carry `[phase-gate]`.
4. Its first title word is not one of `Read`, `Verify`, `Confirm`, `Inspect`, `Review`, `Baseline`, `Run`, `Execute`. This is the existing `$script:ReadTitleVerb` list in `BlastRadiusAccess.psm1`.
5. The task line itself holds a backticked path ending in `.py`, `.ps1`, `.psm1`, `.psd1`, `.ts`, `.tsx`, `.js`, `.cjs`, `.mjs`, `.cs`, or `.sh`.

Only the task line is read for condition 5, because a documentation task often names a code test in its body. The planner hook already requires a path on every task line. Test-writing tasks count as code. Baseline, gate, evidence, and QA tasks are exempt by conditions 2 to 4.

**Findings.** Blocking, with the `Line N: ` prefix: missing or repeated block, malformed row, more than 6 rows, no `Edit` row. The author controls each remedy, which is the reason G13 and G14 ship Blocking. A missing block is a trivial preflight defect that the executor can fix in place.

**Existing plans.** Add `PLAN_CONTEXT_CUTOFF`, one instant written per zone, set to the clock reading of the G15 commit. G15 applies only when `plan_file_stamp` returns a stamp at or after the cutoff of its zone. An earlier stamp, an unrecognized name, or no path gives no finding. This differs from G13, which applies the new guideline when there is no path. The difference is deliberate: the second acceptance criterion requires existing plans to stay valid, and a plan without a stamp cannot be shown to be new. The Python CLI and the MCP route both pass the path.

**What G15 cannot detect.** A wrong symbol, an incomplete list, or a code task whose task line names no code path. Preflight covers these.

### A4. Interaction with G13

Three rows add four physical lines per code task. Fifteen code tasks add about 60 of the 250 lines. G13 stays unchanged. The block replaces text: the contract sentence should state that, for a code task, files, symbols, and test names appear in the block and the task line carries only the primary path, behavior, and acceptance condition.

### A5. Other readers of plan text

| Reader | Effect of the block |
|---|---|
| `validate-planner-output.ps1` | None. It reads unindented checkbox lines only |
| `validate-executor-output.ps1`, checkbox counts | None, provided the rows carry no checkbox |
| `validate-executor-output.ps1`, `Get-TouchedLanguagesFromPlan` | A `Match` row in another language adds a required PASS/FAIL line for that language. State this in the contract |
| `Get-ParallelPlanTaskCount`, `ParallelAdmission.psm1` | None. Both match task lines only |
| `Get-BlastRadiusReadOnlyPath` | None when the plan has a well-formed `## Write Set`. Without one, a `Match` path in a write task is treated as written, which is the conservative result |
| Epic progress report, `plan_progress_report.py` | None. Both match checkboxes |
| Command extractor for G1 to G9 | Signatures are extracted as candidate spans. G1 to G9 act only on `--cov`, grep-family, `git diff`, and write-mode shapes. Unbalanced quotes are caught (`except ValueError`) |
| G11, G12 | A signature holding `name.ext:<digits>` or a 7 to 40 character hexadecimal token is reported. This is unlikely and should be a test case |
| G14 | None. It reads only its own section |

## B. Route Selection

### B1. Where the route is decided today

No code decides `small` or `large` for the Claude runtime. The orchestrator applies text and records `route_id` or `path_selected`.

| Surface | Kind | Origin |
|---|---|---|
| `## Change Budget Routing` in `.claude/agents/orchestrator.md` | Text | Generated from `scripts/harness-generation/sources/agents/orchestrator.md` |
| `## Model Selection` in the `orchestrate` skill ("file-count driven") | Text | Source |
| Three change-budget routers | Text | `.agents` source; `.claude` generated, with substitutions |
| `*-typed-engineer` agents (direct mode, 1 to 3 files) | Text | Not changed by this design |
| `config/orchestration-routing.json` `routes` | Data | Source, with two bundle copies |
| `enforce-batch-budget-route.ps1` and the two batch-budget hooks | Executable | Route helper is byte-identical on Claude and Codex |
| `_orchestrator_state_routing.py`, its TypeScript and PowerShell twins | Executable | Check the recorded route against its lists; they do not select it |
| `resolve_codex_topology.py`, `CodexTopology.psm1` | Executable | Codex only; selects by file budget |
| `evaluate_minor_audit_eligibility` and its TypeScript twin | Executable, but no production caller was found | States "<= 3 files and low integration risk" |
| `enforce-feature-folder-order.ps1`, `enforce-prd-feature-before-planner.ps1` | Executable | Read only the Work Mode marker; they count no files |

`PINNED_FROZEN_SURFACE_HASHES` covers only the epic-orchestrator agent and the epic-orchestrate skill. This design edits neither.

### B2. Existing signals

`model_policy.complexity.signals` has four floor signals: `classifier_or_model_logic`, `auth_or_token_handling`, `concurrency_or_ordering`, and `cross_module_contract_change`.

| Issue category | Existing signal | Gap |
|---|---|---|
| Gates | None | Missing |
| Contracts | `cross_module_contract_change` | None |
| Security | `auth_or_token_handling` | Narrower than "security" |
| Concurrency | `concurrency_or_ordering` | None |
| Data | None | Missing |

One shared catalog is not suitable, for two reasons:

- A new floor signal raises the complexity floor to C3 and so changes model selection. It also changes the sets pinned in `compute_complexity_floor.py` and `ModelRouting.psm1` and their parity tests.
- `compute_complexity_floor` and `Get-ComplexityFloor` ignore unknown names. Route selection must fail closed.

The skill and the routing config also both state that route and model selection are separate.

**Recommended route-risk signals**, reusing an existing name where the meaning is the same:

- `gate_or_validator_change`: hooks, validators, CI gates, permission or merge rules
- `cross_module_contract_change`
- `security_sensitive_change`: includes authentication, tokens, secrets, and untrusted input
- `concurrency_or_ordering`
- `persistent_data_change`: stored formats, migration, deletion
- `classifier_or_model_logic`
- `cause_unknown`: the cause or the fix is not established, so research is needed. It implements the issue's "clear cause" condition

### B3. Recommended executable and record

- **Location:** `.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1`. It runs at destinations, where the runtime is PowerShell, and the stop hook's portable completion check can import it.
- **Selection:** `Resolve-OrchestratorRouteDecision -Signals <object>` returns `route` and `reason`.
- **Validation:** `Get-OrchestratorStateRouteDecisionError -State <object>` recomputes the record.
- **Twins:** `scripts/dev_tools/_orchestrator_state_route_decision.py` and `extensions/drm-harness/src/lib/validate/orchestrator-state-route-decision.ts`, held equal by one JSON corpus, following `tests/fixtures/orchestrator_state_fast_mode/`.

| Input | `route` | `reason` |
|---|---|---|
| Every signal present and `false` | `small` | `no_floor_signal` |
| Well-formed, at least one `true` | `large` | `floor_signal_present` |
| Null, not an object, a missing or unknown key, a case variant, or a non-boolean value | `large` | `signals_invalid` |

Recorded as one optional top-level checkpoint key:

```json
"route_decision": {
  "signals": { "gate_or_validator_change": false },
  "route": "small",
  "reason": "no_floor_signal",
  "escalated_from": null
}
```

(`signals` is abbreviated; the real object lists every signal.)

Completion checks in all three runtimes, placed beside the fast-mode child check, when the key is present:

1. `route` and `reason` equal the recomputed values.
2. `signals_invalid` is an error at completion, so the record must be complete.
3. The selected route is not `small` when the decision is `large`.
4. `escalated_from` is absent, null, or `small`. When it is `small`, the decision must be `large`.

A `large`, `remediation`, `preparation`, or epic checkpoint may record `small` as its decision, because taking the longer path is always allowed.

**Older checkpoints.** An absent key is valid, as for the other optional keys. Consequence: the validators cannot detect a new small run that omits the record. The batch-budget rule in B4 gives a partial incentive, and the orchestrator text requires the record. See decision 1.

### B4. What blocks a low-risk change of more than three files

| Blocker | Smallest safe change |
|---|---|
| Batch-budget hooks. `Test-BatchBudgetLargePathRoute` exempts only `large`, `remediation`, `preparation` | Also exempt a non-terminal `small` checkpoint whose `route_decision` holds exactly the known signals, all `false`, and route `small`. Keep the check inline, because the helper is shared byte-for-byte with Codex. Direct mode keeps its three-file cap |
| Orchestrator, skill, and router text | Replace the file-count rule with the risk rule for orchestrated work |
| Codex topology budgets | No change; documented gap |
| `required_agents` of `small` | No change |
| PR gate | No change; see B5 |

**Upper file bound.** None is recommended. G13 already limits the plan to 20 tasks and 250 lines. The contract should state that a small-path plan does not use `## Size Justification`; an item that needs it takes the full path.

**Effect in the other direction.** A change of one to three files with a floor signal now takes the full path. The issue requires this, and it adds process for small gate fixes.

**Scope limit.** Parallel and epic items are prepared under the `preparation` route, which requires a specification. The shorter path therefore applies to standalone orchestrated items only.

### B5. What the small path runs today

| Step | Today | Recommendation |
|---|---|---|
| Promotion, `issue.md` with acceptance criteria | Required | Keep |
| Research, spec, user story | Not used | Keep absent |
| Plan | Three phases; Phase 1 is a "placeholder" | Three phases; Phase 1 holds the real atomic tasks with context blocks |
| Preflight | A separate executor run | Combine with execution in one delegation |
| Phase 0 only, then branch | A separate executor run | Remove |
| Task checks, phase gate, final QA loop | Required | Keep |
| `feature-review` | In `required_agents` | Keep |
| CI | `ci_gate` required, because `small` has no `requires_ci_gate: false` | Keep |
| Pull request | `pr_gate` not required and `pr-author` not in `required_agents`, but the skill's `## PR Creation Gate` and S9 need a pull request | Keep |

Two findings support the removals:

- The Phase-0-only run conflicts with the executor stop hook. The hook refuses a stop while any task is unchecked.
- A combined preflight-and-execute run is already supported. Proportionate remediation cycles use it, and the hook accepts `BLOCKED at preflight (before [P0-T1])` when no task is checked.

Keep the branch for `manual bootstrap` only if the owner still uses it. Usage could not be verified.

## C. Escalation

### C1. Current obstacles

- `atomic-executor` states that it does not block after execution begins.
- The stop hook treats unchecked tasks as a repairable block on every stop, so no clean mid-plan stop exists.
- `enforce-checkpoint-monotonic.ps1` does not read the route, so it does not refuse the change. It checks only step order. `S2_research` must be inserted before `S3_promotion`, not appended.
- The document hooks follow the Work Mode marker. The marker must change before `prd-feature` and the planner run.
- Nothing refuses a return from `large` to `small` today.

### C2. Recommended definition

1. **Trigger.** At a task boundary, the executor finds that a recorded `false` signal is in fact true. It commits finished tasks, leaves the rest unchecked, and returns `plan-path` and one line: `ROUTE-ESCALATION: <signal> at [P#-T#]`.
2. **Stop hook.** `Get-ExecutorOutputBlockDecision` allows the stop when the signal is a known name, the task ID is an unchecked task of the plan, and the sibling `issue.md` has `- Work Mode: minor-audit`. Any other form keeps today's refusal. The Work Mode condition prevents a full-path run from using the line to stop early.
3. **Orchestrator.** In one checkpoint write:
   - set the signal to `true`, `route` to `large`, `reason` to `floor_signal_present`, and `escalated_from` to `small`
   - set `route_id` and `path_selected` to `large`, with the `large` required lists
   - set `next_step` to research
4. **Documents.** Change the marker to `full-bug` or `full-feature`, then run research, `prd-feature`, and the planner. The planner revises the same plan file, keeps checked tasks, and replaces the unchecked ones. Preflight then runs as on the full path.
5. **One way.** Completion check 4 rejects an escalated item that ends on `small`. The existing routing contract then requires the `large` receipts and `pr_gate`.

An orchestrator that finds the risk itself, for example from a review finding, starts at step 3.

### C3. What the tests assert

- Hook: a valid line is allowed with unchecked tasks. An unknown signal, an unknown or checked task, and a full-feature item are refused.
- Validators, through the shared corpus: a small decision with one `true` signal is rejected; an escalated record with a large route passes this check; an escalated record on route `small` is rejected.
- Batch budget: the fourth file is allowed under a valid small decision and denied after a signal becomes `true` while the route is still `small`.
- Monotonic hook: `completed_steps` with `S2_research` inserted in order is allowed.

## D. Delivery

### D1. Files

**Production code**

| File | Change |
|---|---|
| `scripts/dev_tools/plan_gate_context.py` | New, G15 |
| `extensions/drm-harness/src/lib/validate/plan-gate-context.ts` | New, G15 twin |
| `scripts/dev_tools/plan_gate_discrimination.py`, `plan-gate-discrimination.ts` | Call G15 with the plan path |
| `.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1` | New, rule and check |
| `scripts/dev_tools/_orchestrator_state_route_decision.py`, `orchestrator-state-route-decision.ts` | New twins |
| `scripts/dev_tools/validate_orchestrator_state.py`, `orchestrator-state-core.ts`, `OrchestratorStateCompletion.psm1` | Call the check |
| `.claude/hooks/enforce-batch-budget-route.ps1` | Small-route exemption; copied to `.codex/hooks/` |
| `.claude/hooks/validate-executor-output.ps1` | Accept the escalation line |

**Text and configuration sources**

| File | Derived files |
|---|---|
| `.claude/skills/atomic-plan-contract/SKILL.md` | Bundle copy |
| `.agents/skills/atomic-plan-contract/SKILL.md` | Bundle copy |
| `scripts/harness-generation/sources/rules/plan-acceptance-gates.md` and `.json` | Claude rule, bundle |
| `scripts/harness-generation/sources/rules/orchestrator-state.md` | Claude rule, Codex skill, bundles |
| `scripts/harness-generation/sources/agents/orchestrator.md` | Claude agent, Codex agent and variants, bundles |
| `scripts/harness-generation/sources/agents/atomic-planner.md`, `atomic-executor.md` | Same |
| `.claude/skills/orchestrate/SKILL.md` | Bundle copy |
| `.agents/skills/feature-promotion-lifecycle/SKILL.md` and its substitutions file | Claude skill, bundles |
| `.agents/skills/{python,powershell,csharp}-change-budget-router/SKILL.md` | Claude skills, bundles |
| `.agents/skills/orchestrator-workflow/SKILL.md` | Bundle copy; its Phase-0-only step only |
| `execution-environment` skill | The batch-budget bullet, in four identical copies |
| `extensions/drm-harness/jest.config.cjs` | Coverage entries for the two new TypeScript modules |
| `pack-manifests/core.json` in the Claude bundle | One entry for the new PowerShell module |

`config/orchestration-routing.json` needs at most a wording change to `routes.small.description`. Leaving it unchanged avoids two bundle copies.

**Tests that pin the affected text**

- `test_plan_gate_document_docs.py` and `test_plan_gate_scratch_docs.py`: the "G1 through G14" sentences
- `planning-contract-wording.Tests.ps1`, `test_single_pass_preflight_contracts.py`, and `runtime-tier-wording.json`
- `test_csharp_orchestration_contracts.py`: requires "Phase 0 only via atomic_executor" in the `.agents` C# router, and "Phase 0 only" in two `.github` files
- `OrchestratorState.Manifest.Tests.ps1`: the module list
- `codex-epic-runtime-contracts.Tests.ps1`: "TypeScript has no canonical small-path budget"; keep that text
- Batch-budget parity tests, harness-generation repository gate, push-down resource contracts, and Codex variant tests

**Codex and Copilot**

- Changed: the shared `.agents` skills, generated Codex agents, and the byte-identical batch-budget helper.
- Documented gaps: Codex topology keeps its file budgets, Codex has no risk decision or escalation, and the Copilot orchestrator agents and prompts keep their Phase-0-only step. An absent `route_decision` leaves Codex behavior unchanged.

### D2. Text that can be removed

| Text | Measured size | Replacement |
|---|---|---|
| `## Short-Path Minimal Plan Contract`, `## Minimal-Audit Directive Contract (Small Path)`, `## Phase-0-Only Execution Contract (Small Path)` | 54 lines in the `.claude` contract; the `.agents` copy has the same section extents | One section of about 15 lines. Most removed content repeats Phase 0, cadence, and final QA sections |
| Steps 7 to 9 of the small path in `feature-promotion-lifecycle` | 7 lines | About 2 lines |
| "Orchestrated Small-Path Requirements" in the three routers | Not measured exactly | A one-line reference each |
| File-count bullets in the orchestrator source | 2 bullets | 2 bullets, risk-based |

The repeated "For short-path/minimal-audit plans" paragraph must stay, because two tests pin both copies and #1335 kept the second on purpose.

The additions are estimated at 25 to 35 lines across the G15 rule text, the contract, the checkpoint rule, and the escalation text. The instruction text is therefore likely to shrink. That is an estimate. The plan should measure added and removed lines over source text files, without mirrors, and report the result.

### D3. Ledger entry

An entry is required. The change removes the Phase-0-only run and a separate preflight, and lets larger low-risk items skip research and specification. Use the next free number, `0020` at this base. Obligations from the ledger README:

- An index row, and the sections `Summary`, `Reason and Evidence`, `Files Changed`, `Prior Text` or `Stored Patch`, `Revert Steps`, and `Revert Signals`
- `reduction: 0020` and `Merge commit: pending (PR #N)` lines, and the token in the commit subject
- Every changed path listed, including mirrors and generated files
- For a stored patch, `patches/0020-<short-name>.patch`, written after the last edit
- The six revert-step labels in order

`ProcessReductionChain.Ledger.Tests.ps1` reverts all entries newest first. As the highest entry, `0020` reverts first, so earlier entries need no edit. If another branch takes `0020` first, renumber, as #1332 did.

### D4. Parallel work

No folder for #1354, #1355, or #1356 exists under `.dev/active` or `.dev/potential`, so their content is known only from the delegation prompt.

| Item | Overlap |
|---|---|
| #1354, parallel-admission library | No shared source file. Plan parsers there ignore the block |
| #1355, discovery grants | None identified; not verified |
| #1356, parallel-orchestrate skill and agent | No shared source file. It may quote orchestrator text that this item changes |
| Any item that adds a library module | `pack-manifests/core.json` and the ledger index can conflict textually |

#1337 builds on this item and should start from its merged tree.

## Requirements Mapping

| Acceptance criterion | Design element |
|---|---|
| Bounded context block, checked for new plans | G15, A3 |
| Existing plans stay valid | `PLAN_CONTEXT_CUTOFF`; no finding without a stamp |
| Deterministic rule; floor signal forces full path | B3 rule and completion checks |
| Shorter path keeps tests, QA, review, CI | B5; existing `required_agents` and `ci_gate` |
| Escalation defined and tested | C2, C3 |

No numeric acceptance criterion is proposed. The spec should list signal names and the row bound as rules, not as counts of files or surfaces.

## Testing Implications

- **G15:** each code-task condition, each exemption, each finding, both zones at, before, and after the cutoff, and no path. Run one shared corpus through Python and TypeScript.
- **Route rule:** each signal alone, all false, and every invalid form, including null, blank, case-variant, and non-ASCII keys. Run one shared corpus through Python, TypeScript, and PowerShell.
- **Hooks:** the cases in C3, with checkpoint text and plan lines injected through the existing seams. No temporary files.
- **Property test:** adding a `true` signal never changes `large` to `small`.
- **Wording tests:** update existing literals instead of adding new wording suites.

## Rejected Alternatives

- **Line anchors in the block.** They conflict with G11 and go stale.
- **Free-form context prose.** Its presence and bound cannot be checked reliably.
- **Extending the model-policy signals.** It changes model selection and ignores unknown names.
- **A risk score or file-count threshold.** It is less predictable than one boolean rule and keeps the problem the issue describes.
- **Escalating only after the plan completes.** Risky work would finish on the short path first.
- **A new route.** The issue requires extending the existing small path.

## Automation Feasibility

The work is fully automatable with repository tools. It needs no third-party user interface, credential, or manual step. CI runs on the pull request as usual. The installed MCP validator applies G15 and the route check only after a later extension release; until then the Python CLI is the current validator.

## Pre-Mortem

- Review checklists: review could find a surface that still states the file-count rule. The plan searches for "1-3", "1–3", "Phase 0 only", and "file-count driven", and records a disposition for each hit, including the documented Codex and Copilot gaps.
- Coverage: the new modules could miss thresholds on invalid-input branches. The shared corpora cover every reason code, and the two TypeScript modules get `coverageThreshold` entries.
- Mirror parity: a bundle, generated agent, Codex variant, or execution-environment copy could drift. One task runs both generators and copies all bundles after the last text edit, then runs the parity tests.
- File size: `validate_orchestrator_state.py` has 539 lines, and `plan_gate_document.py` and `OrchestratorStateCompletion.psm1` are near 500. New logic goes in new modules, and existing files gain only calls.
- Test isolation: hook tests could read a live checkpoint or plan. They inject text through the existing parameters and create no temporary files.
- CI-only behavior: the ledger chain, push-down manifest, and harness-generation gates can fail on CI after a late edit. The stored patch is written last, and these tests are in the final QA selection.
- Evidence: the net-size claim could lack support. The plan records the measured source-text line change under the feature's `evidence/other/` folder.

## Unknowns

- Whether `manual bootstrap` is still used.
- The real scope of #1354, #1355, and #1356.
- How often recorded signals will be wrong. No data exists yet.
- How the Codex executor stop hook treats a Phase-0-only run. It was not read.
- No test was run, so statements about test effects come from reading the tests.

## Decisions for the Orchestrator

1. **Missing decision on a new small run.** Recommended: an absent `route_decision` stays valid and the text requires it. The stricter option rejects a `small` completion without it. That closes the gap but invalidates older small checkpoints at completion, and their fixtures.
2. **Small gate fixes.** Confirm that a one-file change to a hook or validator now takes the full path, as the issue states.
3. **Manual bootstrap.** Confirm that the Phase-0 stop for manual bootstrap can be removed.
