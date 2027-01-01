# task-context-and-risk-scaled-process — Spec

- **Issue:** #1336
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Draft
- **Version:** 1.0
- **Research:** `research/2026-12-31-task-context-and-risk-research.md`

## Overview

Planning already locates the code that execution later searches for again, and an item outside the small file budget receives the full process whatever its risk. This change does three things:

1. A plan task that changes code carries a short context block, checked by validator rule G15.
2. Recorded risk signals, not file count, select the `small` or `large` route of a standalone orchestrated item.
3. An item on `small` moves to `large` when execution shows a risk that was recorded as absent.

Tasks stay atomic and tests stay targeted. The full suite runs only where `## Test Cadence (Mandatory)` in `atomic-plan-contract` states it.

## 1. Context Block and Rule G15

### 1.1 Form

```text
- [ ] [P1-T2] Add the context gate in `scripts/dev_tools/plan_gate_context.py`; <behavior and acceptance>
  - Context:
    - Edit: `scripts/dev_tools/plan_gate_context.py` | `evaluate_context_gates(report, text, *, plan_path=None)`
    - Match: `scripts/dev_tools/plan_gate_inventory.py` | `evaluate_inventory_gates(report, text)`
    - Test: `tests/scripts/dev_tools/test_plan_gate_context.py` | `test_missing_block_is_reported`
```

| Element | Rule |
|---|---|
| Header | A line matching `^  - Context:[ \t]*$`, once in the task window |
| Block lines | The consecutive unfenced lines after the header that start with four spaces and are not blank. The first other line ends the block |
| Row | A block line matching ``^    - (Edit\|Match\|Test): `([^`]+)` \| `([^`]+)`[ \t]*$`` (the `\|` before the second group is a literal vertical bar). Row kinds are case-sensitive |
| Path | The first value. It holds no character of `PLAN_WHITESPACE_CLASS` |
| Symbol | The second value: a symbol, signature, heading, or test name. It may contain a vertical bar |
| Placeholder | Neither value may be blank or match the placeholder pattern of G14, applied after `normalize_plan_whitespace` |
| Bound | 1 to 6 block lines, with at least one well-formed `Edit` row |

`Edit` names what the task creates or changes. `Match` names an interface the task must conform to and does not edit. `Test` names the test that proves the task; the contract text requires it, and the validator does not.

Anchors are symbols, never line numbers, because line anchors go stale as tasks edit files. G11 and G12 stay unchanged and also apply inside the block.

### 1.2 Tasks that need the block

G15 reads only the plan text. The task window runs from an unfenced canonical task line (`G13_TASK_PATTERN`) to the next such line or the next unfenced heading. A task is a code task when all of these hold:

1. Its phase number is not 0. When the highest phase number of the plan's task lines is 2 or more, its phase is also not that highest phase.
2. The bracketed tags that directly follow the task ID do not include `[phase-gate]`.
3. The first run of ASCII letters after those tags is not exactly `Read`, `Verify`, `Confirm`, `Inspect`, `Review`, `Baseline`, `Run`, or `Execute`.
4. The task line itself holds an inline code span without whitespace that ends, ignoring ASCII case, in `.py`, `.ps1`, `.psm1`, `.psd1`, `.ts`, `.tsx`, `.js`, `.cjs`, `.mjs`, `.cs`, or `.sh`.

A task that writes tests is a code task. G15 does not judge a context block on any other task.

### 1.3 Findings

All findings are Blocking. `{id}` is the task ID without brackets. Tasks are reported in source order, and the findings of one task in the order of this table, with malformed rows and repeated headers in line order. Only the first block of a window is judged for rows.

| Condition | Message |
|---|---|
| No header in the window; `{n}` is the task line | ``Line {n}: code task `{id}` carries no `Context:` block; add one with at least one `Edit` row under the task line.`` |
| More than 6 block lines; `{n}` is the header | ``Line {n}: `Context:` block of task `{id}` has {count} rows, above the limit of 6; keep only the rows the task needs.`` |
| No well-formed `Edit` row, including an empty block; `{n}` is the header | ``Line {n}: `Context:` block of task `{id}` has no well-formed `Edit` row; name at least one symbol the task creates or changes.`` |
| A block line that is not a valid row; `{n}` is that line | ``Line {n}: `Context:` row of task `{id}` is not well formed; write `- Edit:`, `- Match:`, or `- Test:` indented four spaces, then a backticked path, a vertical bar, and a backticked symbol.`` |
| Each further header in the window; `{n}` is that header | ``Line {n}: code task `{id}` repeats the `Context:` block; keep one block per task.`` |

A G15 finding is a trivial preflight defect: the preflight executor fixes it in place.

### 1.4 Cutoff

`PLAN_CONTEXT_CUTOFF` is one fixed instant, written once per stamp zone:

| Zone | Stamp |
|---|---|
| `America/New_York` | `2027-01-02T00-00` |
| `UTC` | `2027-01-02T05-00` |

The instant lies after the commit on purpose, so plans that parallel items write before this change merges stay valid.

- G15 applies only when `plan_file_stamp` returns a stamp that is equal to or later than the cutoff of its own zone, compared as strings. A stamp exactly at the cutoff is new.
- An earlier stamp, an unrecognized file name, no path, or a zone without a cutoff entry gives no finding. This differs from G13 on purpose: a plan that cannot be shown to be new is treated as existing.

### 1.5 Placement and limits

- Python: `scripts/dev_tools/plan_gate_context.py`, `evaluate_context_gates(report, text, *, plan_path=None, cutoff=PLAN_CONTEXT_CUTOFF)`. TypeScript twin: `extensions/drm-harness/src/lib/validate/plan-gate-context.ts`. `evaluate_plan_gates` and `evaluatePlanGates` call it after G14 and pass the plan path. Both runtimes give byte-identical findings.
- G13 is unchanged. For a code task, symbols and test names appear in the block, and the task line keeps the primary path, behavior, and acceptance condition.
- The contract states that the executor starts from the block and searches only when an entry does not resolve, and that a `Match` row in another language adds that language to the executor's required PASS/FAIL lines.
- G15 cannot detect a wrong symbol, an incomplete list, or a code task whose task line names no code path. Preflight covers these.

## 2. Route Decision

### 2.1 Risk signals

The signal names are a closed set.

| Signal | True when the change touches or the item has |
|---|---|
| `gate_or_validator_change` | A hook, validator, CI gate, or permission or merge rule |
| `cross_module_contract_change` | An interface, schema, or contract used by another module |
| `security_sensitive_change` | Authentication, tokens, secrets, permissions, or untrusted input |
| `concurrency_or_ordering` | Parallel execution, locking, or order-dependent behavior |
| `persistent_data_change` | A stored format, a migration, or a deletion of data |
| `classifier_or_model_logic` | Classification, scoring, or model-selection logic |
| `cause_unknown` | No established cause or fix, so research is needed |

This set is separate from `model_policy.complexity.signals`, which still selects the model and stays unchanged.

### 2.2 Risk rule

| `signals` value | `route` | `reason` |
|---|---|---|
| An object with exactly the known names, every value the JSON boolean `false` | `small` | `no_floor_signal` |
| An object with exactly the known names, every value a JSON boolean, at least one `true` | `large` | `floor_signal_present` |
| Anything else: null, not an object, a missing name, an unknown name, a case variant, or a value that is not a JSON boolean | `large` | `signals_invalid` |

Names are compared ordinally, so a known name followed by a zero-width character is unknown. File count is not an input: a one-file hook or validator change takes `large`, and a low-risk change of many files takes `small`.

Taking the longer path is always allowed. An item whose plan would need `## Size Justification` takes `large` even when its decision is `small`.

### 2.3 Checkpoint key

`route_decision` is one optional top-level key of the orchestrator-state checkpoint:

| Field | Value |
|---|---|
| `signals` | The object of section 2.1 |
| `route` | `small` or `large` |
| `reason` | A `reason` value of section 2.2 |
| `escalated_from` | Absent, null, or `small` |

Other fields are ignored. The orchestrator text requires the record on every new standalone run, before the route is selected.

### 2.4 Completion checks

The checks run only under the completion gate, directly after the fast-mode `child_ci` check, and only when the key `route_decision` is present, including with the value null. The selected route is `route_id`, or `path_selected` when `route_id` is absent. `{route}` and `{reason}` are recomputed from `signals`. Every message starts with `Checkpoint completion validation failed: ` and is reported in this order.

| # | Error when | Message after the prefix |
|---|---|---|
| 1 | The value is not an object. No other check runs | `route_decision must be an object.` |
| 2 | The recomputed reason is `signals_invalid`. Checks 3 and 4 are skipped | `route_decision.signals must record every known risk signal, and no other, as true or false.` |
| 3 | `route` differs from the recomputed route | `route_decision.route must be {route}.` |
| 4 | `reason` differs from the recomputed reason | `route_decision.reason must be {reason}.` |
| 5 | The recomputed route is `large` and the selected route is exactly `small` | `route_decision requires route large, but the selected route is small.` |
| 6 | `escalated_from` is present and is neither null nor exactly `small` | `route_decision.escalated_from must be absent, null, or small.` |
| 7 | `escalated_from` is `small` and the recomputed route is `small` | `route_decision.escalated_from small requires route large.` |

An absent key gives no error, so existing checkpoints stay valid. **Remaining gap:** the validators therefore cannot detect a new `small` run that omits the record. Only the orchestrator text requires it, and section 2.6 removes the file cap only when the record exists.

### 2.5 Placement

- `.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1` exports `Resolve-OrchestratorRouteDecision -Signals`, which returns `route` and `reason`; `Get-OrchestratorStateRouteDecisionError -State`; and `Get-OrchestratorRouteRiskSignal`, which returns the known names.
- Twins: `scripts/dev_tools/_orchestrator_state_route_decision.py` and `extensions/drm-harness/src/lib/validate/orchestrator-state-route-decision.ts`.
- PowerShell compares names with an explicit ordinal comparison rather than `-ceq`.

### 2.6 Batch-budget exemption

`Test-BatchBudgetLargePathRoute` also returns true for a checkpoint that meets its existing non-terminal conditions and whose selected route is exactly `small`, when `route_decision` is an object with:

- `signals` holding exactly the known names, each the JSON boolean `false`
- `route` exactly `small`
- `escalated_from` absent or null

Every other `small` checkpoint keeps the cap of three production files per kind, as does direct mode. The check and the signal names are written inline, because the helper file is byte-identical on Claude and Codex. A test holds the inline names equal to `Get-OrchestratorRouteRiskSignal`.

## 3. The Small Path

The existing small, minor-audit path is extended. No route is added.

| Step | Rule |
|---|---|
| Promotion and `issue.md` with `## Acceptance Criteria` | Kept |
| Research, `spec.md`, `user-story.md` | Not used, as today |
| Plan | Phase 0 baseline, Phase 1 with the real atomic tasks and context blocks, Phase 2 final QA |
| Preflight and execution | One `atomic-executor` delegation does single-pass preflight and then executes. The prompt does not carry `DIRECTIVE: PREFLIGHT VALIDATION ONLY` |
| Phase-0-only run | Removed on Claude Code |
| Task checks, phase gate, final QA loop | Kept |
| Independent `feature-review` | Kept in `required_agents` |
| Pull request, `ci_gate`, and CI | Kept |

- **Substantive preflight defect.** The executor stops with `BLOCKED at preflight (before [P0-T1])`, a plan delta, and no checked task, which its stop hook already accepts. One planner revision follows, then a second combined delegation. A second such stop halts the run with `blocked_reason: "validator_failed"`.
- **Manual bootstrap.** It is kept as one clause: when the initial request asks for it, the plan holds Phase 0 only, the run stops when that phase is complete, and a resume adds the remaining phases to the same file. The executor stop hook refuses a stop with unchecked tasks, so a run that stops after Phase 0 of a longer plan is not possible on Claude Code.

## 4. Escalation

### 4.1 Executor

At a task boundary, when a signal recorded as `false` is found to be true, the executor:

1. Finishes the task in hand, or reverts its uncommitted edits when the task cannot be completed within the plan.
2. Commits finished tasks and leaves every other task unchecked, including a phase gate that is still running.
3. Returns `plan-path: <path>` and this line:

```text
ROUTE-ESCALATION: <signal> at [P#-T#]
```

The task ID names the next task that was not done. This is the one permitted stop after execution begins.

### 4.2 Stop hook

`Get-ExecutorOutputBlockDecision` in `.claude/hooks/validate-executor-output.ps1` allows the stop directly before its unchecked-task refusal when all of these hold:

1. Exactly one line of the output starts with optional spaces or tabs and `ROUTE-ESCALATION:`, and that line matches `^[ \t]*ROUTE-ESCALATION: ([a-z_]+) at \[(P[0-9]+-T[0-9]+)\][ \t]*$`, case-sensitively.
2. The signal is a known name, read from `Get-OrchestratorRouteRiskSignal`.
3. The plan has exactly one canonical task line with that ID, and it is unchecked.
4. `issue.md` in the plan's folder resolves to `minor-audit` with the marker rule of `Resolve-FeatureFolderWorkMode`. A missing file or marker does not.

Otherwise every existing check and message applies unchanged. Output with the uppercase token `BLOCKED` is still decided by the existing blocked checks. A full-path item cannot use the line to stop early. A failure to load the new module blocks through the hook's existing dependency guard.

### 4.3 Orchestrator

After an accepted escalation, or when the orchestrator finds the risk itself, for example from a review finding:

1. In one checkpoint write, set:
   - the signal to `true`, `route` to `large`, `reason` to `floor_signal_present`, and `escalated_from` to `small`
   - `route_id` and `path_selected` to `large`, with the `large` lists of `config/orchestration-routing.json`
   - `work-mode` to `full-bug` for a bug or `full-feature` for a feature, `next_step` to `S2_research`, and the status of every step that runs again to `pending`
2. Change the `- Work Mode:` marker of `issue.md` to the same value.
3. Run research, `prd-feature`, and the planner. The planner revises the same plan file, keeps checked tasks, and replaces unchecked ones.
4. Run preflight and the rest of the full path. When research completes, insert `S2_research` in `completed_steps` before `S3_promotion`, because `enforce-checkpoint-monotonic.ps1` checks the order.

Escalation is one-way. Completion checks 5 and 7 reject an escalated item that ends on `small`, and the routing contract then requires the receipts and `pr_gate` of `large`.

## 5. Instruction Text

- Added text is short and replaces existing text. In the `.claude` contract, `## Short-Path Minimal Plan Contract`, `## Minimal-Audit Directive Contract (Small Path)`, and `## Phase-0-Only Execution Contract (Small Path)` become one section. The one section keeps the heading `## Short-Path Minimal Plan Contract`. Other sections that name a removed heading are updated.
- The orchestrator source, the `orchestrate` skill, and the generated Claude copies of `feature-promotion-lifecycle` and the change-budget routers state the risk rule for orchestrated work. The three-file limit of typed-engineer direct mode stays.
- In the `epic-orchestrate` and `parallel-orchestrate` skills, the words `remains file-count driven and` are deleted, and the pinned digest of the epic skill is refreshed.
- The batch-budget bullet of `execution-environment` is updated in all four identical copies.
- The change updates every statement that a search for `1-3`, `1–3`, `Phase 0 only`, and `file-count driven` shows to be false, and records a disposition for each other hit.
- The two "For short-path/minimal-audit plans" paragraphs stay, because tests pin both.
- **Size report.** `evidence/other/net-size.<timestamp>.md` records added and removed lines and UTF-8 bytes per file and in total, from the diff against the merge base of `origin/main` and `HEAD`. It covers instruction source text only and excludes mirrors, bundles, generated files, tests, the feature folder, and the ledger. There is no target number.

## 6. Shared Corpora

| Rule | Runtimes | Rows beyond the normal cases |
|---|---|---|
| G15 | Python, TypeScript | Blank and whitespace-only values, case-variant kind and placeholder, non-ASCII symbol, no path, and a stamp before, at, and after the cutoff in each zone |
| Route rule and completion checks | Python, TypeScript, PowerShell | Each signal alone, null and non-object values, missing and unknown names, a whitespace-only name, a case-variant name and value, a non-ASCII name, a name with a zero-width suffix, and the values `"false"` and `0` |

The PowerShell checkpoint loader cannot parse an object with an empty key or with two keys that differ only in case. Those two rows are omitted from the three-runtime corpus with that reason.

## 7. Documented Gaps

- **Codex.** Topology keeps its language file budgets, and Codex has no route decision and no escalation. Its small path delegates implementation to a typed engineer between two executor runs, so `orchestrator-workflow` and the `.agents` source text keep the separate Phase 0 run. Only the Claude text removes it.
- **Copilot.** Orchestrator agents and prompts keep the file-count rule and the Phase-0-only step.
- **Parallel and epic items.** They are prepared under the `preparation` route, which stays as is. The small path applies to standalone orchestrated items only.
- **Installed MCP validator.** It applies G15 and the completion checks only after an extension release that carries them. Until then the Python CLI is the current validator.
- `evaluate_minor_audit_eligibility` and its TypeScript twin still state a three-file limit. No production caller was found, and this change does not edit them.

## 8. Process-Reduction Ledger

The change removes the Claude Phase-0-only run and the separate small-path preflight, and lets larger low-risk items skip research and specification. Entry `0020` records this in the format of `.dev/engineering/process-reductions/README.md`. If another branch takes `0020` first, the entry takes the next free number.

## Acceptance Criteria

- [x] G15 reports each finding of section 1.3 for a new plan, with byte-identical findings in Python and TypeScript from one corpus.
- [x] G15 exempts each non-code task of section 1.2, and a well-formed block on a code task gives no finding.
- [x] A plan stamped before the cutoff, with an unrecognized name, or validated without a path gives no G15 finding; a plan stamped exactly at the cutoff is checked, in both zones.
- [x] The risk rule returns the route and reason of section 2.2 for each signal alone, no signal, and each invalid form, with equal results in Python, TypeScript, and PowerShell from one corpus.
- [x] Each completion check of section 2.4 gives its exact message in Python, TypeScript, and PowerShell, and a checkpoint without `route_decision` gives no new error.
- [x] The batch-budget hooks allow a fourth production file under a valid `small` decision, and deny it in direct mode, without a valid decision, and after a signal becomes `true` while the route is still `small`.
- [x] The small-path text requires task checks, the phase gate, the final QA loop, independent `feature-review`, and CI; the `small` route still requires `feature-review` and `ci_gate`.
- [x] The Claude small-path text states one combined preflight-and-execute delegation, one planner revision, a halt on a second substantive stop, and the manual bootstrap clause, and no longer states a routine Phase-0-only run.
- [x] The executor stop hook allows a valid escalation line with unchecked tasks, and refuses it when any one condition of section 4.2 is not met.
- [x] The completion checks reject an escalated item that ends on `small` and accept the record of an escalated item on `large`; the monotonic hook allows `S2_research` inserted in order; and the orchestrator text states the steps of section 4.3.
- [x] The gaps of sections 2.4 and 7 are stated in the instruction text or the ledger entry, and the search hits of section 5 each have a recorded disposition.
- [x] `evidence/other/net-size.<timestamp>.md` reports the measured lines and bytes as section 5 defines.
- [x] The ledger entry of section 8 exists with its index row, and the process-reduction ledger tests pass.
- [x] Mirrors, bundles, and generated files match their sources, and the final QA loop passes for Python, TypeScript, and PowerShell with the coverage thresholds met.
- [x] CI is green on the PR head. (CI-dependent)
