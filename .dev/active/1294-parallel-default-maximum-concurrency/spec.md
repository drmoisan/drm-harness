# parallel-default-maximum-concurrency — Spec

- **Issue:** #1294
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T19-37
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-feature
- **Research:** `.dev/active/1294-parallel-default-maximum-concurrency/research/2026-12-30-parallel-default-maximum-concurrency-research.md`

## Overview

The owner's standing instruction is that parallel runs prioritize wall-clock speed: run as many items concurrently as possible, and keep two items sequential only when the expected time to reconcile their overlapping changes exceeds the time that running them in sequence would add.

Issue #1164 already moved the scheduling rule to integer minutes: `config/blast-radius.json` commits `same_file` 90, `contract` 90, `possible_overlap` 20, `separable` 15, `module` 10, `append_only` 10, band durations C1 30, C2 45, C3 90, C4 180, and `tolerance_percent` 100 (edge iff merge time > gain). The issue text's example (`same_file` 8 against a C3 benefit of 4) describes the state before #1164 and no longer applies.

The remaining causes that serialize items whose overlap would take minutes to reconcile are:

1. **Hard classes override time.** `shared_surface_overlap` and `contract_dependency` are edges at every tolerance (`HARD_REASON_KINDS` in `scripts/dev_tools/_blast_radius_scheduling.py`, `$script:HardReasonKind` in `.claude/lib/blast-radius/BlastRadiusScheduling.psm1`). A shared surface that one side only reads is still a hard edge, because `read_paths` lowers path weights and never removes a shared-surface reason.
2. **Per-path summation.** Cost sums one weight per overlapping path pair, so a pair sharing many append-only or mirrored files exceeds the C1 gain of 30 although one merge pass reconciles all of them.
3. **Aggregate cap.** `select_capped_pairs` / `Get-AggregateCappedPair` promote tolerated overlaps to edges when an item's summed tolerated cost exceeds its own band duration.
4. **Gain uses band durations only.** Measured item durations are hours; band durations are 30 to 180 minutes, so the gain is understated.
5. **`max_concurrency` defaults to 4** (`DEFAULT_MAX_CONCURRENCY` in `scripts/dev_tools/parallel_manifest_contract.py`, `PM_DEFAULT_MAX_CONCURRENCY` in `.claude/lib/bash/parallel-manifest-validate.sh`).
6. **No mode switch.** No run setting selects between today's rule and a speed-first rule.

The recorded run `.dev/parallel/harness-learnings-2026-11-09/parallel-scheduling-policy.json` shows causes 1 and 3: the owner directed maximum parallelization, the run raised `tolerance_percent` to 21625 to defeat the aggregate cap, and pairs the owner priced at 0.25 h to 1.5 h of merge time against 2.9 h to 5.1 h of gain stayed edges as `edge_kept_hard_class_owner_review`.

This feature adds a run-level `scheduling_mode`. `speed_first` is the default for new runs and applies a time-only pricing rule. `safety_first` calls today's code path unchanged.

## Behavior

### Scheduling mode

- Enum `scheduling_mode`: `speed_first` | `safety_first`.
- **Run default.** A new run planned by `/parallel-plan` uses `speed_first` unless an owner directive or the `--scheduling` flag selects otherwise.
- **Resolution precedence** (new function `Resolve-ParallelSchedulingMode`, subcommand `scheduling-mode`):
  1. a mode named by a recorded owner directive of class `scheduling`, passed as `-DirectiveMode`;
  2. the `/parallel-plan` flag `--scheduling safety-first|speed-first`, passed as `-Flag`;
  3. otherwise `speed_first`.
  Flag values use hyphens (`safety-first`, `speed-first`); recorded values use underscores. Any other flag or directive value fails with a non-zero exit and a message naming the two allowed values.
- **Running runs keep their mode.** `/parallel-add` admission, drift detection, and `reuse-edges` use the mode recorded on the run's checkpoint. They never apply the run default. A checkpoint, manifest, or durable record that has no `scheduling_mode` key is read as `safety_first`, so every existing record validates, drifts, and reuses edges exactly as before.
- **Engine default.** The scheduling entry points (`schedule_conflict_edges`, `decide_pair`, `Get-BlastRadiusConflictEdge`, `Get-BlastRadiusPairDecision`) gain a mode argument whose default is `safety_first`. A caller that passes no mode receives today's output. The speed-first default is applied by the planner procedure through `scheduling-mode`, not by the engine signature; this keeps every existing caller and test unchanged.
- **Owner directive route.** A directive such as "run this batch safety-first" is recorded by the coordinator under class `scheduling` (an honorable class in the `owner-directives` skill), relayed to `parallel-planner`, and honored by passing the mode to `scheduling-mode -DirectiveMode`. The planner records its `OWNER-DIRECTIVE-DECISION:` line per the `owner-directives` skill. Honoring the directive changes no hook, gate, or setting.

### Safety-first rule

`safety_first` routes to the existing `decide_pair` / `Get-BlastRadiusPairDecision` and the aggregate cap with no change. Its edges, tolerated overlaps, reasons, `hard`, `cost`, and `benefit` are byte-identical to today's output on every existing fixture. It emits no `cost_class` key.

### Speed-first rule (per detected pair)

Detection is unchanged: the `conflicts` / `Test-BlastRadiusConflict` relation, the `mergeable_paths` exclusion, and the entry-overlap primitive (`_entries_overlap` / `Get-OverlappingPathPair`) decide which pairs are evaluated and which overlap elements they have.

**Overlap elements and their class.** For each detected pair, classify each overlap element into one class:

| Element | `read_only` | `mergeable` | `remediation` |
| --- | --- | --- | --- |
| Overlapping path pair `(pa, pb)` | `pa` matches item a's `read_paths` or `pb` matches item b's `read_paths` | otherwise, if either concrete entry matches `append_only_paths` or `speed_first.regenerated_paths`, or both entries are in the respective items' `separable_paths`, or the pair is not two equal concrete entries (a glob or directory-prefix overlap) | otherwise (two equal concrete entries written by both items) |
| Shared surface `s` (member of both `shared_surfaces` lists) | `s` matches either item's `read_paths` | otherwise, if `s` matches `append_only_paths` or `speed_first.regenerated_paths` | otherwise |
| Shared module `m` | every path of item a inside `m` matches a's `read_paths`, or every path of item b inside `m` matches b's `read_paths` | otherwise | never |
| Shared contract identifier `c` | never | never | always |

The checks within a row run left to right; the first matching class wins. Matching uses the same exact-entry and `**` glob semantics as `append_only_paths`.

**Reconciliation cost** (recorded as `cost`, integer minutes) is the sum over the distinct classes present, each counted once:

- `read_only` contributes 0.
- `mergeable` contributes `merge_pass_minutes` (one merge or regeneration pass reconciles every mergeable element).
- `remediation` contributes the run's remediation minutes (one remediation cycle reconciles every same-function element).

**Cost class** (recorded as `cost_class`) is the highest class present, in the order `read_only` < `mergeable` < `remediation`.

**Time saved** (recorded as `benefit`, integer minutes) is `min(remaining(a), remaining(b))`, where `remaining(i)` is the item's `estimated_minutes` when supplied and otherwise its band duration (absent band reads `default_band`).

**Verdict.** The pair is an edge if and only if `tolerance_percent == 0` or `cost * 100 > benefit * tolerance_percent`. At the committed `tolerance_percent` 100 the rule is exactly cost > benefit, and a tie runs in parallel. No class is hard: every speed-first pair records `hard: false`. The aggregate cap is not applied. The recorded `reason` of an edge stays the first member of the relation's reason list in canonical kind order.

**Remediation minutes.** The run's remediation minutes are the value passed to the entry point (from `estimate-durations`, recorded as `duration_estimates.remediation_minutes`); when none is passed, `conflict_tolerance.speed_first.remediation_minutes`; when that member is absent, 60.

**Absent configuration.** When `config/blast-radius.json` (with its local overlay) has no `conflict_tolerance` key, `speed_first` returns the same strict output as `safety_first` (every detected conflict is an edge) and emits no `cost_class`. When `conflict_tolerance` is present but `speed_first` is absent, the built-in defaults are `merge_pass_minutes` 15, `remediation_minutes` 60, and `regenerated_paths` empty.

**Combination analysis** (`find_combinations` / `Get-BlastRadiusCombination`) is outside the mode switch and keeps today's pricing in both modes.

**Bound used by the acceptance criteria.** With the committed values, a speed-first pair costs at most `merge_pass_minutes + remediation_minutes` = 15 + 60 = 75 minutes, and a pair with no `remediation` element costs at most 15. The smallest band duration is 30 (C1), so with band durations every pair without a `remediation` element is tolerated. With `estimated_minutes` from the stated defaults, `remaining(i) >= 39` for every item (zero tasks), and `remaining(i) >= 5 x 19 + 39 = 134` for the smallest item of the 2026-11-09 run (19 plan tasks), which exceeds 75; therefore every detected pair of that run is tolerated under `speed_first`.

### Duration estimates

New pure functions in `.claude/lib/parallel-admission/ParallelSchedulingInput.psm1` and a new `Invoke-ParallelAdmission.ps1` subcommand `estimate-durations`.

- **Inputs.** Stage-timing evidence files `stage-timing.*.json` found under `<dev-docs-root>/active/**/evidence/other/` and `<dev-docs-root>/completed/**/evidence/other/`, read through the helper's existing read seam; and per item an optional plan path. The pure functions take parsed records and plan text; only the subcommand reads files.
- **Sample selection.** One sample per issue per stage. The issue is the record's `issue` or `issue-num` field. When an issue has several files, the file with the latest stamp in its file name is used. Within it, the entry with `attempt` 1 for the stage is used. Duration in minutes is `ceil((ended_at - started_at) / 60 s)`. An entry with a missing or unparseable timestamp, or with `ended_at` earlier than `started_at`, is skipped. Only the exact stage names `S7_feature_review`, `S8_create_pr`, `S9_ci_green`, and `remediation_cycle_1` are read; older names (`feature_review`, `pr`, `ci`) are not counted.
- **Median.** The middle value of an odd count; the mean of the middle pair of an even count, rounded up to an integer minute.
- **Minimum sample.** A stage median is used only when at least 5 distinct issues supply a sample for it; otherwise the stated default is used.
- **Stated defaults** (decision D5 of `Resolve-EpicProgressStepDefault`, restated as constants in the new module): execution 5 minutes per plan task, review 14, pr 3, ci 17, merge 5. Remediation default: the config `speed_first.remediation_minutes` (committed 60).
- **Plan task count.** The number of distinct task IDs matching `[P<n>-T<m>]` at the start of a checklist line (`- [ ] [P` or `- [x] [P`) in the item's plan text.
- **Per-item remaining minutes.** `5 x plan_task_count + review + pr + ci + merge`, where review, pr, and ci are the measured medians of `S7_feature_review`, `S8_create_pr`, and `S9_ci_green` when available and the defaults otherwise; merge is always the default 5. An item with no plan path, or whose plan has no task ID, gets no estimate, and the engine uses its band duration.
- **Output** (JSON on stdout): `{ remediation_minutes: <int or null>, remediation_source: "measured"|"default", stage_minutes: { review, pr, ci, merge }, stage_sources: { review, pr, ci, merge: "measured"|"default" }, items: { "<issue_num>": { estimated_minutes, plan_task_count } } }`. `remediation_minutes` is null when `remediation_source` is `default`; the planner then records the config value.

### Records

- **Planner checkpoint** `artifacts/orchestration/parallel-planner-state.json` and **orchestrator checkpoint** `artifacts/orchestration/parallel-orchestrator-state.json`: optional top-level `scheduling_mode` (enum); optional top-level `duration_estimates` `{ remediation_minutes: integer >= 1, remediation_source: "measured"|"default" }`; optional `items[].estimated_minutes` (integer >= 1); optional `cost_class` (enum `read_only`, `mergeable`, `remediation`) on `conflict_edges[]` and `tolerated_overlaps[]`.
- **Run manifest** `.dev/parallel/<slug>/parallel.md`: new invariant **M10 — Scheduling mode (optional)**: top-level `scheduling_mode`, when present, must be `speed_first` or `safety_first`; absent reads `safety_first` and contributes zero errors. **M9** gains optional `cost_class` on each `pair_decisions[]` entry, checked against the enum when present. M9's rule `hard: true requires verdict: edge` is unchanged; speed-first entries carry `hard: false`.
- **Durable record** `.dev/parallel/<slug>/parallel-scheduling.json`: top-level `scheduling_mode` and edge/overlap `cost_class` are projected only when present (through the existing `-OptionalKey` projection), so a record without them is byte-identical to today.
- `cost` and `benefit` keep their names and meaning (integer minutes: reconciliation cost and time saved). No second field name is added for the same quantity.
- Neither `scheduling_mode` nor `cost_class` is added to the enums listed in `## Enum Ownership (F6/F7/F8 consume, never extend)` of the rule (precedent: #1164 `kind` and `verdict`).

### Concurrency cap

Decision: the `max_concurrency` default changes from 4 to **32**, the schema maximum.

- Rationale: 32 is the upper bound already validated by orchestrator invariant 4, planner invariant P2, and manifest invariant M4. On the installed Claude Code (2.1.358, at or above 2.1.349) the per-session concurrent subagent limit is documented as 64 on hosts with more than 4 GB of memory, and excess subagent starts wait rather than fail. An in-flight item holds at least two subagents (its child `orchestrator` and one specialist), so 32 items is at the limit on such a host, and the overflow queues. GitHub Actions concurrency and the per-machine test-suite lock (#1158) also queue rather than fail (A7). The value is a stated default, not a runtime probe; the images pin Claude Code 2.1.318, for which the limit is not stated here.
- Change set: `DEFAULT_MAX_CONCURRENCY = 32` in `scripts/dev_tools/parallel_manifest_contract.py`; `PM_DEFAULT_MAX_CONCURRENCY=32` in `.claude/lib/bash/parallel-manifest-validate.sh` and its bundle copy; A7 and M4 prose; the default stated in `parallel-plan` (`### Seeding procedure` step 6, `## Manifest Authoring`) and `parallel-orchestrate` (`## Parallel Manifest Consumption`).
- Bounded fixture churn: only tests that assert the default value change. These are the `tests/shell/parallel_manifest_validate.bats` cases that expect `4` for an absent, boolean, or non-integer value (their names change from "falls back to 4" to "falls back to 32"), and the `tests/fixtures/parallel_manifest_bash/*.json` cases whose manifest omits or malformats `max_concurrency` (by two searches on 2026-12-30: `manifest_accessor_defaults_absent.json`, `manifest_m4_boolean_rejected.json`, `manifest_m4_non_integer.json`; the plan task re-derives this set by comparing files with `"expected_max_concurrency": 4` against files whose manifest states `max_concurrency: 4`). Fixtures and test builders that state `max_concurrency: 4` explicitly do not change. `tests/scripts/dev_tools/test_parallel_manifest_contract.py` references the constant and follows it without edit.
- Bounds (1 through 32, booleans rejected) and the checkpoint validators are unchanged. `max_concurrency` is independent of `scheduling_mode`.

### Integration

Overlapping items are integrated by merging `main` into the later item and resolving the conflict (the regenerate path and the additive index pass where they apply), never by rebasing. This is the existing `## Per-Item Merge to Main` behavior and is stated, not changed.

## Inputs / Outputs

- Inputs:
  - `/parallel-plan` flag `--scheduling safety-first|speed-first` (optional; added to `argument-hint`).
  - Owner directive of class `scheduling` naming a mode (optional).
  - `config/blast-radius.json` optional member `conflict_tolerance.speed_first`.
  - Stage-timing evidence files and per-item plan paths (for `estimate-durations`).
- Outputs:
  - `scheduling_mode`, `duration_estimates`, `items[].estimated_minutes`, and `cost_class` on the records listed under `### Records`.
  - `estimate-durations` and `scheduling-mode` JSON on stdout.
  - `reuse-edges` reason `scheduling_mode_changed`.
- Config keys and defaults (`conflict_tolerance.speed_first`, committed in `config/blast-radius.json` and its bundle copy, byte-equal):
  - `merge_pass_minutes`: integer >= 1, committed 15.
  - `remediation_minutes`: integer >= 1, committed 60.
  - `regenerated_paths`: list of exact entries and `**` globs, committed `["poetry.lock", "package-lock.json", "**/package-lock.json", ".claude/rules/**", ".github/instructions/**"]`.
  - The readers `config_conflict_tolerance` (Python) and `Get-ConfigConflictTolerance` (PowerShell) accept the member through the existing optional-member pattern (as for `combination_threshold_percent` and `separable`) and fail fast with an error naming the key for any other shape; booleans are rejected where an integer is required.
- Backward compatibility: every new record key is optional, and absence reads as today's behavior. Every engine call without a mode argument returns today's output.

## API / CLI Surface

- `schedule_conflict_edges(items, config, *, mode="safety_first", remediation_minutes=None)`; `SchedulingItem` gains optional `estimated_minutes: int | None = None`. `decide_pair(..., mode="safety_first", estimated_a=None, estimated_b=None, remediation_minutes=None)`.
- `Get-BlastRadiusConflictEdge -Item -Config -Relation [-Mode safety_first|speed_first] [-RemediationMinutes <int>]`; items may carry `estimated_minutes`. `Get-BlastRadiusPairDecision` gains the same parameters.
- New Python module `scripts/dev_tools/_blast_radius_speed_first.py`: `speed_first_config(config)`, `classify_pair(...)`, `decide_pair_speed_first(...)`.
- New PowerShell module `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1`: `Get-BlastRadiusSpeedFirstConfig`, `Get-BlastRadiusSpeedFirstPairDecision`.
- New PowerShell module `.claude/lib/parallel-admission/ParallelSchedulingInput.psm1`: `Resolve-ParallelSchedulingMode`, `Get-ParallelPlanTaskCount`, `Get-ParallelStageMedian`, `Get-ParallelDurationEstimate`.
- `Invoke-ParallelAdmission.ps1` new subcommands (dispatch lines only; bodies live in the new module):
  - `scheduling-mode [-Flag <safety-first|speed-first>] [-DirectiveMode <safety_first|speed_first>]` -> `{ "scheduling_mode": "<value>", "source": "directive"|"flag"|"default" }`.
  - `estimate-durations [-PlanPath <issue_num>=<path> ...]` -> the output shape under `### Duration estimates`.
- `test-precedence` and `reuse-edges` gain `-Mode`. `test-precedence` accepts a `kind: "cost"` entry only when its pair is an edge under the given mode, and its rejection message reports the gain computed under that mode. `reuse-edges` returns `recompute` with reason `scheduling_mode_changed` when the recorded record's `scheduling_mode` (absent read as `safety_first`) differs from `-Mode`.
- Drift: `observed_pair_is_edge` (`scripts/dev_tools/_parallel_drift_scheduling.py`, called from `parallel_drift_detection.py`) and `Test-ParallelDriftObservedPairEdge` (`.claude/lib/parallel-drift/ParallelDrift.psm1`) read the checkpoint's `scheduling_mode`, `items[].estimated_minutes`, and `duration_estimates.remediation_minutes` and pass them to the pair decision.

## Data & State

- Invariants:
  - Under both modes, the edge set is a subset of the detected-conflict set, and the pair decision for (a, b) equals the decision for (b, a).
  - Under `speed_first`, every pair records `hard: false`, and at `tolerance_percent >= 100` every edge has `cost > benefit`.
  - Under `safety_first` and under an absent mode, output is byte-identical to the pre-change output.
- Validator changes (Python authority, TypeScript and bash ports, byte-identical error strings across ports, each following its file's existing enum and integer error format):
  - `_parallel_state_records.py` and `extensions/drm-harness/src/lib/validate/parallel-state-records.ts`: `scheduling_mode` enum; `cost_class` enum; `duration_estimates` shape; `items[].estimated_minutes` integer >= 1 (booleans rejected). The rule that a `tolerated_overlaps` entry must not contain a hard reason (`HARD_EDGE_REASONS`) is applied only when `scheduling_mode` is absent or `safety_first`.
  - `parallel_manifest_contract.py` and `.claude/lib/bash/parallel-manifest-pairs.sh` / `parallel-manifest-validate.sh`: M10 and the optional M9 `cost_class`.
- Persistence: all new values live in the existing checkpoint, manifest, and durable-record files. No migration or backfill: existing records stay valid and read as `safety_first`.
- Files near the size tiers receive dispatch lines only: `scripts/dev_tools/_blast_radius_scheduling.py` (663 lines), `Invoke-ParallelAdmission.ps1` (711), `parallel-state-records.ts` (658), `_parallel_state_records.py` (581), `BlastRadiusScheduling.psm1` (542). No file may reach 801 lines.

## Dependencies

- **#1288 (read-only citations counted as writes).** #1294 assumes that read-only access reaches scheduling through each item's `read_paths` list (derived by `Invoke-ParallelAdmission.ps1 access-paths`) and that write sets reach it through `blast_radius.paths`, `shared_surfaces`, and `contracts`. #1294 changes no extraction, normalization, or detection code and consumes those fields exactly as recorded.
  - If #1288 has landed: fewer cited-only paths reach the radius, so fewer pairs are detected. #1294's pricing is unchanged.
  - If #1288 has not landed: one-sided reads listed in `read_paths` still cost 0, and under `speed_first` this now also applies to a shared surface listed in `read_paths` (today such a pair is a hard edge). Cited-only paths that `access-paths` does not classify as reads stay priced as writes; that residual is #1288's to fix and is not an acceptance condition of #1294.
  - If #1288 renames or replaces `read_paths`, #1294's `read_only` class reads the field #1288 lands. The `read_only` matching code in `_blast_radius_speed_first.py` and `BlastRadiusSpeedFirst.psm1` is the merge-conflict point, integrated by merging `main`, never by rebasing.
  - #1294's tests construct radii and access lists directly in fixtures and do not depend on extraction behavior.
- **#1287 (the coordinator must stay responsive to merge items as they finish).** No #1294 file depends on #1287's code. A higher default concurrency increases the number of children the coordinator merges, so the realized wall-clock gain depends on #1287; the acceptance criteria below do not.
- **#1293.** No #1294 file depends on #1293's code. Out of scope.

## Constraints & Risks

- More concurrent items produce more merge-conflict remediation. The `remediation` class prices it at a measured median remediation-cycle duration where available. Reading `tolerated_overlaps[].observed_resolution` back to calibrate `merge_pass_minutes` and `remediation_minutes` is a follow-up and is not required here.
- Cohort colouring (`compute-cohorts.sh`, `compute-concurrency-batches.sh`), the recomputation-parity check, and the cohort barrier hook re-colour or read recorded edges and contain no decision rule. They are not changed; they are consistent with either mode as long as the recorded edges are the entry point's output. The places that recompute decisions (planner seeding, `/parallel-add`, `test-precedence`, drift detection, `reuse-edges`) all take the run's recorded mode.
- Stage-timing medians are wall-clock and include idle time (for example a `remediation_cycle_1` of 3446 minutes); the median with a minimum sample of 5 limits the effect.
- Heading pins: `parallel-orchestrate` keeps exactly 17 `##` headings and `parallel-orchestrator` keeps its nine pinned headings; new text goes under `###` subsections.
- The speed-first default is a behavior change for every new run and must be stated in the PR with the owner-directed rationale.

## Change Surface Inventory

Surfaces that change together. A `.claude/` edit and its bundle copy under `extensions/drm-harness/resources/claude-customizations/` change in the same task.

| Surface | Hand-edited source | Generated or mirrored copies | Pinning tests |
| --- | --- | --- | --- |
| Rule | `scripts/harness-generation/sources/rules/parallel-orchestration.md` (`### Integration-cost scheduling`, `## Concurrency Bound (A7)`, M4, M9, new M10, planner and orchestrator invariant text) | `.claude/rules/parallel-orchestration.md` (generated by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; never hand-edited); bundle copy of the generated rule | `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`; `test_push_down_claude_resource_contracts.py`; `parallel-scheduling-rule-wording.Tests.ps1` |
| Skills | `.claude/skills/parallel-plan/SKILL.md`, `parallel-add/SKILL.md`, `parallel-run/SKILL.md`, `parallel-orchestrate/SKILL.md` | bundle copies | `parallel-scheduling-rule-wording.Tests.ps1`; `test_parallel_orchestrator_surface_contracts.py`; `parallel-gate-wording.Tests.ps1`; resource contracts |
| Agents | `.claude/agents/parallel-planner.md`, `.claude/agents/parallel-orchestrator.md` | bundle copies | wording test; surface contracts (nine headings); resource contracts |
| Engine | `_blast_radius_scheduling.py` (dispatch), `_blast_radius_speed_first.py` (new); `BlastRadiusScheduling.psm1` (dispatch), `BlastRadiusSpeedFirst.psm1` (new) | bundle copies of both `.psm1` files | pytest and Pester parity over `tests/fixtures/blast_radius/scheduling/*.json` and `historical-runs/*.json` |
| Drift | `_parallel_drift_scheduling.py`, `parallel_drift_detection.py`, `ParallelDrift.psm1` | bundle copy of `ParallelDrift.psm1` | `test_parallel_drift_scheduling.py`, `test_parallel_drift_detection*.py`, `ParallelDrift*.Tests.ps1` |
| Validators | `_parallel_state_records.py`, `parallel-state-records.ts`, `parallel_manifest_contract.py`, `parallel-manifest-pairs.sh`, `parallel-manifest-validate.sh` | bundle copies of both `.sh` files | `test_parallel_state_scheduling_parity.py`, `parallel-state-scheduling-parity.test.ts`, `test_parallel_manifest_bash_parity.py`, `parallel_manifest_parity.bats`, `parallel_manifest_validate.bats` |
| Admission | `ParallelAdmissionPrecedence.psm1`, `ParallelAdmissionPrecedenceGate.psm1`, `Invoke-ParallelAdmission.ps1`, `ParallelSchedulingInput.psm1` (new) | bundle copies | admission Pester suites; wording-test help cases; `tests/fixtures/parallel_admission/seed-scheduling-record.json` pin |
| Config | `config/blast-radius.json` | bundle `config/blast-radius.json` (`conflict_tolerance` byte-equal) | `test_blast_radius_config_tolerance_keys.py` (`COMMITTED_CONFLICT_TOLERANCE`), `test_blast_radius_config_parity.py`, `BlastRadius.KeyPartition.Tests.ps1`, `test_push_down_claude_blast_radius_default_tolerance.py`, `blast-radius-default-tolerance.test.ts`, `config-carriage.test-helpers.ts` (pinned test data only; `claude-blast-radius-derive-core.ts` carries `conflict_tolerance` opaquely) |
| Pack manifest | `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`: entries for `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` and `.claude/lib/parallel-admission/ParallelSchedulingInput.psm1` | n/a | `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` |
| Wording contract | `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`: the element `Hard classes are always edges` and the pinned rule paragraph are rewritten to the two-mode wording on all pinned source files and mirrors in one task | n/a | itself |

Not affected: `PINNED_FROZEN_SURFACE_HASHES` surfaces (epic orchestrator, `epic-orchestrate` skill, `validate-orchestrator-output.ps1`); `.agents/skills/` and Codex variants (no parallel surface); cohort colouring scripts and their bats suites.

## Implementation Strategy

- Scope: one new pricing path beside the unchanged one in each runtime, a mode argument threaded through the entry points, drift, admission, and validators, a duration estimator, the `max_concurrency` default, and documentation.
- New logic lives in the three new modules; existing files near the size tiers receive dispatch lines and optional-key handling only.
- No dependency changes.
- Telemetry: `estimate-durations` output and the replay output are recorded as evidence under `<FEATURE>/evidence/other/`.
- Rollout: the speed-first default applies to runs planned after merge. Runs in flight keep their recorded (or absent, hence `safety_first`) mode. Fallback: `--scheduling safety-first` or a `scheduling` owner directive.
- The production-file count (hand-edited sources, bundle copies, generated rule, pack manifest) exceeds three PowerShell and three Python files, so the run uses the `large` route.

## Acceptance Criteria

Mode selection

- [x] AC-1: `Invoke-ParallelAdmission.ps1 scheduling-mode` returns `speed_first` with source `default` when neither `-Flag` nor `-DirectiveMode` is given; returns `safety_first` with source `flag` for `-Flag safety-first`; returns the directive's mode with source `directive` when `-DirectiveMode` and a conflicting `-Flag` are both given; and exits non-zero with a message naming `safety-first` and `speed-first` for any other flag value (Pester).
- [x] AC-2: The `parallel-plan` skill and `parallel-planner` agent instruct the planner to resolve the mode with `scheduling-mode`, pass it to the scheduling entry point, and record it as `scheduling_mode` on the planner checkpoint, the manifest, and `parallel-scheduling.json`; and the `parallel-plan` `argument-hint` lists `--scheduling safety-first|speed-first` (wording contract test).

Safety-first identity

- [x] AC-3: For every fixture in `tests/fixtures/blast_radius/scheduling/` and `tests/fixtures/blast_radius/historical-runs/`, and for every existing aggregate-cap test case, the scheduling entry point in Python and PowerShell called with `safety_first` and called with no mode returns edges, tolerated overlaps, reasons, `hard`, `cost`, and `benefit` equal to the existing pinned expectations, with no `cost_class` key.

Speed-first pricing

- [x] AC-4: Under `speed_first` with the committed configuration and band durations, a pair whose only overlap elements are classified `read_only` or `mergeable` (one-side read, append-only path, `regenerated_paths` match, both-sides separable path, glob or directory-prefix overlap, or module-only overlap) is a tolerated overlap with `cost` 0 or 15 and the matching `cost_class`; and a run whose items overlap only in such elements is placed in the same cohort by `compute-cohorts.sh` over the returned edges (pytest and Pester, shared fixtures).
- [x] AC-5: Under `speed_first`, a shared surface listed in one item's `read_paths` is `read_only`; a shared surface matching `append_only_paths` or `regenerated_paths` is `mergeable`; a shared surface written by both items, a same-file write on both sides, and a shared contract are `remediation`; and every such pair records `hard: false` and is an edge only when its cost exceeds its benefit (pytest and Pester).
- [x] AC-6: Under `speed_first`, each class contributes once: a pair with several append-only paths costs `merge_pass_minutes`, and a pair with both a mergeable and a remediation element costs `merge_pass_minutes + remediation_minutes` (pytest and Pester).
- [x] AC-7: Under `speed_first`, a pair whose cost equals its benefit is tolerated; at `tolerance_percent` 0 every detected conflict is an edge; with no `conflict_tolerance` key the output equals the `safety_first` output; and a run in which one item's summed tolerated cost exceeds its band duration keeps every pairwise-tolerated overlap tolerated (no aggregate cap) (pytest and Pester).
- [x] AC-8: Under `speed_first`, `benefit` is the smaller `estimated_minutes` of the pair when both are supplied, and falls back per item to the band duration (absent band reads `default_band`) when `estimated_minutes` is absent (pytest and Pester).
- [x] AC-9: For generated item sets under `speed_first` at `tolerance_percent` 100, every returned edge has `cost > benefit`, every edge and tolerated overlap carries integer `cost`, integer `benefit`, `cost_class`, and `hard: false`, the edge set is a subset of the detected conflicts, and the result is invariant to input order and pair symmetric (hypothesis property tests).
- [x] AC-10: `config_conflict_tolerance` and `Get-ConfigConflictTolerance` accept the committed `conflict_tolerance.speed_first` member, apply the built-in defaults when it is absent, and fail with an error naming the key for a non-integer, boolean, or below-1 `merge_pass_minutes` or `remediation_minutes` and for a non-list `regenerated_paths`; the committed member is byte-equal in `config/blast-radius.json` and its bundle copy (pytest, Pester, config parity tests).

Duration estimates

- [x] AC-11: `Get-ParallelDurationEstimate` returns, for an item whose plan has task IDs, `estimated_minutes = 5 x plan_task_count + review + pr + ci + 5`, using the median of `S7_feature_review`, `S8_create_pr`, and `S9_ci_green` samples when at least 5 distinct issues supply each and the defaults 14, 3, and 17 otherwise, with the per-stage source reported as `measured` or `default` (Pester, parsed records supplied in memory).
- [x] AC-12: `Get-ParallelDurationEstimate` returns `remediation_minutes` equal to the median of attempt-1 `remediation_cycle_1` durations with source `measured` when at least 5 distinct issues supply one, and null with source `default` otherwise; uses only the latest-stamped file per issue; skips entries with missing, unparseable, or reversed timestamps; and returns no `estimated_minutes` for an item without a plan or without task IDs (Pester).
- [x] AC-13: `Invoke-ParallelAdmission.ps1 estimate-durations` reads stage-timing files under `active/**/evidence/other/` and `completed/**/evidence/other/` of the development-docs root through the helper's read seam and prints the documented JSON shape (Pester with the read seam mocked).

Running runs, admission, and drift

- [x] AC-14: A `/parallel-add` admission over a checkpoint recorded `speed_first` returns a tolerated overlap for a new item that shares a shared surface which the existing item only reads, and the same admission over a checkpoint with no `scheduling_mode` returns an edge for that pair; `test-precedence -Mode speed_first` rejects a `kind: "cost"` entry for that tolerated pair with `precedence_not_justified` and reports the speed-first gain (Pester).
- [x] AC-15: Drift detection in Python and PowerShell does not report a pair as newly conflicting when the checkpoint is `speed_first` and the observed overlap of a tolerated pair is a write-write shared surface whose remediation cost does not exceed the recorded estimates' benefit, and reports the same pair as newly conflicting when the checkpoint has no `scheduling_mode` (pytest and Pester parity).
- [x] AC-16: `reuse-edges -Mode speed_first` returns `recompute` with reason `scheduling_mode_changed` for a record whose `scheduling_mode` is `safety_first` or absent, and returns the recorded edges for a record whose `scheduling_mode` is `speed_first` and whose `plan_hash` matches (Pester).

Records and validators

- [x] AC-17: The planner and orchestrator checkpoint validators in Python and TypeScript accept `scheduling_mode`, `cost_class`, `duration_estimates`, and `items[].estimated_minutes` when well-formed; reject out-of-enum, non-integer, boolean, and below-1 values with byte-identical error strings across the Python and TypeScript ports; accept a tolerated overlap with `shared_surface_overlap` or `contract_dependency` when `scheduling_mode` is `speed_first`; and still reject it with the existing message when the mode is absent or `safety_first` (`test_parallel_state_scheduling_parity.py`, `parallel-state-scheduling-parity.test.ts`).
- [x] AC-18: The manifest validators in Python and bash accept a manifest with `scheduling_mode` and `pair_decisions[].cost_class` in their enums, reject out-of-enum values under M10 and M9 with byte-identical messages, and report zero additional errors for a manifest without either key, over the shared corpus `tests/fixtures/parallel_manifest_bash/*.json` (`test_parallel_manifest_bash_parity.py`, `parallel_manifest_parity.bats`).
- [x] AC-19: `New-ParallelSchedulingRecord` projects `scheduling_mode` and `cost_class` when present and omits them when absent, and the output for `tests/fixtures/parallel_admission/seed-scheduling-record.json` inputs stays byte-identical to the pinned fixture (Pester).

Replay

- [x] AC-20: A new fixture `tests/fixtures/blast_radius/historical-runs/harness-learnings-2026-11-09.json`, built from the radii in `.dev/parallel/harness-learnings-2026-11-09/parallel.md` and `estimated_minutes` derived from the `plan_tasks` of `parallel-scheduling-policy.json` with the stated defaults, pins a `safety_first` section equal to the entry point's output under today's rule and a `speed_first` section in which every detected pair is a tolerated overlap and `compute-cohorts.sh` places every item in the same cohort; the `speed_first` edge set is a subset of the `safety_first` edge set; and Python and PowerShell produce the same member sets for both sections (pytest and Pester historical-run suites).

Concurrency cap

- [x] AC-21: For a manifest with `max_concurrency` absent, boolean, or non-integer, `manifest_max_concurrency`, `pm_manifest_max_concurrency`, and `parallel-manifest-validate.sh --print-max-concurrency` return 32; explicit values 1 through 32 are returned unchanged; and values outside 1 through 32 are still rejected (pytest, bats, shared corpus).

Documentation and mirrors

- [x] AC-22: The `parallel-plan` and `parallel-orchestrate` skills and the `parallel-planner` and `parallel-orchestrator` agents state that `speed_first` is the default, that an owner directive of class `scheduling` or `--scheduling safety-first` selects `safety_first`, and that `safety_first` applies the pre-#1294 rule; the pinned files of `parallel-scheduling-rule-wording.Tests.ps1` (skills `parallel-plan`, `parallel-add`, `parallel-run`, both agents, the rule, and their bundle copies) state the two-mode rule in place of "Hard classes are always edges"; A7 and M4 state the default 32; and the wording test, `test_parallel_orchestrator_surface_contracts.py`, and `parallel-gate-wording.Tests.ps1` pass.
- [x] AC-23: `Invoke-HarnessGeneration.ps1 -Check` reports no drift for `.claude/rules/parallel-orchestration.md`; every changed `.claude/` file is byte-identical to its bundle copy; `core.json` lists both new `.psm1` files; and the resource-contract, pack-manifest completeness, and dependency-closure tests pass.

## Definition of Done

- [x] Acceptance criteria documented and mapped to tests
- [x] Behavior matches acceptance criteria in all documented environments
- [x] Tests updated/added (unit/integration as applicable)
- [x] Edge cases and error handling covered by tests
- [x] Docs updated (rule source and generated rule, skills, agents, bundle mirrors)
- [x] Evidence of the replay and of `estimate-durations` output recorded under `<FEATURE>/evidence/other/`
- [x] Toolchain pass completed (format, lint, type-check, test)

## Seeded Test Conditions (from potential)

- [x] Planner tests: read-only, append-style, and same-function overlaps produce the expected verdicts (AC-4, AC-5, AC-6).
- [x] Admission tests for a mid-run `parallel-add` under the same rule (AC-14).
- [x] A replay of a recorded run whose items were serialized, showing the new cohorts (AC-20; the 2026-12-10 run cannot be replayed because no `origin/parallel/*-plan` branch remains, so the 2026-11-09 recorded run is used).
