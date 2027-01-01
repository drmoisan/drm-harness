# Research: Parallel Default Maximum Concurrency (Issue #1294)

- Issue: #1294
- Branch: `feature/parallel-default-maximum-concurrency-1294`
- Requirements source: `.dev/active/1294-parallel-default-maximum-concurrency/issue.md`
- Date: 2026-12-30
- Tool limits: this research used Read, Grep, Glob, and WebFetch only. Facts that need `git show`, `git log`, or `gh` are marked **[orchestrator to confirm]**.

## Summary

Most of the machinery the issue asks for already exists, because issue #1164 (owner directive OD-1164-1) landed a time-unit edge rule: weights and band durations are integer minutes, the committed `tolerance_percent` of 100 means "edge iff merge time > gain", every detected pair is recorded with `cost` (merge time), `benefit` (gain), and a verdict (manifest invariant M9 `pair_decisions`, checkpoint `conflict_edges` / `tolerated_overlaps`, and `parallel-scheduling.json`), and one-sided reads cost 0 through the `read_paths` access list.

The issue text describes a pre-#1164 state ("`same_file` 8 against a C3 benefit of 4"); the tree now has `same_file` 90 and C3 90 in `config/blast-radius.json`. The spec must restate the problem against the current values.

What still serializes items under today's rule, and what #1294 therefore has to change:

1. **Hard classes override time.** `shared_surface_overlap` and `contract_dependency` are edges at every tolerance (`HARD_REASON_KINDS` in `scripts/dev_tools/_blast_radius_scheduling.py`, `$script:HardReasonKind` in `.claude/lib/blast-radius/BlastRadiusScheduling.psm1`). A one-sided read of a shared surface (for example `.claude/settings.json`) is still hard, because `read_paths` lowers path weights only and never removes a shared-surface reason.
2. **Per-path summation.** Cost sums one weight per overlapping path pair, so N append-only files cost N x 10 and two items sharing several mirrors or registries exceed a C1 gain of 30.
3. **Aggregate cap.** `select_capped_pairs` / `Get-AggregateCappedPair` promote tolerated overlaps to edges when an item's summed tolerated cost exceeds its own band duration.
4. **Gain uses band durations only** (C1 30, C2 45, C3 90, C4 180, from a small sample per #1164 decision D2). Measured stage durations are hours, so gain is understated.
5. **`max_concurrency` defaults to 4** (`DEFAULT_MAX_CONCURRENCY` in `scripts/dev_tools/parallel_manifest_contract.py`, `PM_DEFAULT_MAX_CONCURRENCY` in `.claude/lib/bash/parallel-manifest-validate.sh`).
6. **No mode switch.** There is no run setting that selects between today's rule and a speed-first rule.

Direct evidence of items 1 and 3: `.dev/parallel/harness-learnings-2026-11-09/parallel-scheduling-policy.json` records an owner directive for maximum parallelization that was implemented by raising `tolerance_percent` to 21625 for the run (to defeat the aggregate cap), while 16 of its 28 pairs stayed edges with `implemented_as: edge_kept_hard_class_owner_review` although the owner estimated each merge cost at 0.25 h to 1.5 h against gains of 2.9 h to 5.1 h. The same record states the residual risk that drift detection and re-seeding read the committed truth table, not the run value.

Recommendation: add a run-level `scheduling_mode` (`speed_first` default, `safety_first` reproducing today's code path exactly), implemented as a second pricing path beside the unchanged one in each runtime, with class-once reconciliation pricing, no hard override, no aggregate cap, and per-item measured remaining-duration estimates; raise the default `max_concurrency` to the schema maximum 32.

## 1. Current Cohort and Edge Computation

### Pipeline (planner seeding, `## Cohort Seeding` of `.claude/skills/parallel-plan/SKILL.md`)

1. Detection (unchanged since #489/#643): `conflicts` in `scripts/dev_tools/_blast_radius_conflicts.py` and `Test-BlastRadiusConflict` (facade `.claude/lib/blast-radius/BlastRadius.psm1`, implementation `BlastRadiusConflict.psm1`). Reasons in fixed order: `path_overlap` (after the `mergeable_paths` exclusion), `module_overlap`, `shared_surface_overlap` (intersection of the `shared_surfaces` lists), `contract_dependency` (intersection of `contracts`).
2. Scheduling entry point: `schedule_conflict_edges(items, config)` (Python reference, re-exported by `compute_blast_radius.py`) and `Get-BlastRadiusConflictEdge -Item -Config -Relation` (PowerShell port, the one agents call). Per pair it calls `decide_pair` / `Get-BlastRadiusPairDecision`, then applies the aggregate cap (`_apply_aggregate_cap` with `select_capped_pairs` in `_blast_radius_aggregate.py`; `Get-AggregateCappedPair` in `BlastRadiusAggregate.psm1`).
3. Precedence gate: `Invoke-ParallelAdmission.ps1 test-precedence` (`Test-ParallelPrecedenceJustified` in `ParallelAdmissionPrecedenceGate.psm1`) accepts a `kind: "cost"` entry only when its pair is a returned edge; its rejection message recomputes gain with `Get-BlastRadiusPairBenefit` for a non-conflicting pair.
4. Coloring: `bash .claude/lib/bash/compute-cohorts.sh --keys --edges` (bash port `pcoh_compute_cohorts` in `parallel-cohorts.sh` of `scripts/dev_tools/parallel_cohort_computation.py::compute_cohorts`). It takes the edge list as input and contains no decision rule. Then `Invoke-ParallelAdmission.ps1 order-cohorts` applies the precedence lift.
5. Batching: `compute-concurrency-batches.sh` (`pcoh_compute_concurrency_batches`) chunks a cohort by `max_concurrency`.
6. Recomputation parity (`### Recomputation parity (planner-owned check)`): re-invokes `compute-cohorts.sh` over the *recorded* `conflict_edges` plus precedence pairs and `order-cohorts`, then `test-cohorts`. Because it re-colors recorded edges, it is rule-agnostic: parity holds for any decision rule as long as the recorded edges are the entry point's output. The issue's constraint that `compute-cohorts.sh` and `Invoke-ParallelAdmission.ps1` "use the same decision rule" is therefore satisfied structurally for coloring; the places that recompute decisions are the scheduling entry point (planner seeding and `/parallel-add` step), drift detection, and `reuse-edges`.

### The exact decision rule today

`decide_pair` / `Get-BlastRadiusPairDecision`:

- Inputs: both radii, parsed `config/blast-radius.json`, both `complexity_band` values (absent reads `default_band` C1), both items' `read_paths` / `separable_paths`.
- `hard` = reasons contain `shared_surface_overlap` or `contract_dependency`.
- `cost` = sum over overlapping path-entry pairs (after mergeable exclusion, enumerated with `_entries_overlap` / `Get-OverlappingPathPair`) of `_path_pair_weight` / `Get-BlastRadiusAccessPathPairWeight` (first match wins: either side's `read_paths` -> 0; a concrete entry matching `append_only_paths` -> `append_only` 10; both sides `separable_paths` and weight present -> `separable` 15; two equal concrete entries -> `same_file` 90; else `possible_overlap` 20), plus `module` 10 x shared modules, plus `contract` 90 x distinct shared contracts.
- `benefit` = `min(band_durations[band_a], band_durations[band_b])`.
- `edge` = `hard or tolerance_percent == 0 or cost * 100 > benefit * tolerance_percent`. A tie is tolerated.
- Absent `conflict_tolerance` key -> `STRICT_CONFLICT_TOLERANCE` (tolerance 0), so every conflict is an edge.
- After all pairs: aggregate cap promotes the minimum-key tolerated overlap of the smallest-key over-cap item (`total(i) * 100 > band_duration(i) * tolerance_percent`) until no item is over its cap.

### Consumers of the rule and where each reads it

| Consumer | Reads | Mode-sensitive today |
| --- | --- | --- |
| Planner seeding | `Get-BlastRadiusConflictEdge` over declared radii, bands, access lists; committed config | yes |
| `/parallel-add` step (`.claude/skills/parallel-add/SKILL.md`) | same entry point over the running checkpoint items plus the new item | yes |
| `test-precedence` | returned `edges` / `tolerated_overlaps`; `Get-ConfigConflictTolerance` + `Get-BlastRadiusPairBenefit` for the message | message only |
| Drift: `observed_pair_is_edge` (`scripts/dev_tools/_parallel_drift_scheduling.py`, called from `parallel_drift_detection.py`) and `Test-ParallelDriftObservedPairEdge` (`.claude/lib/parallel-drift/ParallelDrift.psm1`) | `decide_pair` / `Get-BlastRadiusPairDecision` with checkpoint bands and the peer's access lists; committed config | yes |
| `reuse-edges` (`Get-ParallelSchedulingRecordReuse` in `ParallelAdmissionPrecedence.psm1`) | committed record's edges when `plan_hash` matches | yes (reuses edges computed under the record's rule) |
| Combination (`find_combinations` / `Get-BlastRadiusCombination`) | pair cost vs `combination_threshold_percent` | indirectly |
| Cohort barrier hook (`Test-ParallelCohortBarrierClear` in `.claude/hooks/enforce-parallel-cohort-barrier-helpers.ps1`) | recorded `conflict_edges[]` only | no |
| `compute-cohorts.sh`, `compute-concurrency-batches.sh`, recomputation parity | recorded edges / keys | no |

## 2. Records and Validators That Pin the Edge Shapes

| Record | Shape today | Validators |
| --- | --- | --- |
| Planner checkpoint `artifacts/orchestration/parallel-planner-state.json` | `conflict_edges[] {a,b,reason,hard,cost,benefit}`, `tolerated_overlaps[] {a,b,reasons,cost,benefit}`, `precedence[]`, items with `read_paths`, `separable_paths`, `complexity_band` | `scripts/dev_tools/validate_parallel_planner_state.py` -> `validate_scheduling_decisions` in `scripts/dev_tools/_parallel_state_records.py`; TS port `validateSchedulingDecisions` in `extensions/drm-harness/src/lib/validate/parallel-state-records.ts` (dispatched by `parallel-planner-state-core.ts`) |
| Orchestrator checkpoint `artifacts/orchestration/parallel-orchestrator-state.json` | same fields plus `tolerated_overlaps[].observed_resolution` telemetry (unvalidated) | `validate_parallel_orchestrator_state.py` -> same records module; TS `parallel-orchestrator-state-core.ts` |
| Run manifest `.dev/parallel/<slug>/parallel.md` | M9 `pair_decisions[] {a,b,reasons,hard,cost,benefit,verdict}`; `max_concurrency` (M4) | `_validate_pair_decisions` / `_pair_field_errors` in `scripts/dev_tools/parallel_manifest_contract.py`; bash `.claude/lib/bash/parallel-manifest-pairs.sh` sourced by `parallel-manifest-validate.sh`; shared corpus `tests/fixtures/parallel_manifest_bash/*.json` |
| Durable record `.dev/parallel/<slug>/parallel-scheduling.json` | exactly `schema_version`, `parallel_slug`, `edges`, `tolerated_overlaps`, `precedence`, `items`; optional edge keys projected only when present | `New-ParallelSchedulingRecord` (`ConvertTo-ParallelSchedulingProjection` with `-OptionalKey`) in `ParallelAdmissionPrecedence.psm1`; pin `tests/fixtures/parallel_admission/seed-scheduling-record.json` |

Two rules block a priced hard class and must be gated, not removed:

- Checkpoints: `_reason_errors` rejects a tolerated overlap whose `reasons` contain `shared_surface_overlap` or `contract_dependency` ("must not contain a hard reason"; `HARD_EDGE_REASONS` in `_parallel_state_records.py`, `HARD_EDGE_REASONS` in `parallel-state-records.ts`; fixture `tests/fixtures/parallel_state_scheduling/reject-overlap-hard-reason.json`).
- Manifest: `_pair_field_errors` requires `verdict: edge` when `hard: true` (bash twin in `parallel-manifest-pairs.sh`; fixture `manifest_m9_hard_requires_edge.json`).

Compatible extension (recommended):

- Reuse `cost` as `reconciliation_cost_minutes` and `benefit` as `time_saved_minutes`; both are already integer minutes and validated as non-negative integers everywhere. Adding second names for the same quantities would duplicate data. The verdict is already explicit in M9 and is list membership in the checkpoints.
- Add one optional per-pair field `cost_class` (enum `read_only`, `mergeable`, `remediation`; the highest class present) to `conflict_edges[]`, `tolerated_overlaps[]`, `pair_decisions[]`, and the durable record, checked when present in Python, TypeScript, and bash, absent-tolerant.
- Add one optional top-level `scheduling_mode` (`speed_first` | `safety_first`) to both checkpoints, the manifest, and the durable record. Absent reads as `safety_first`, so every existing record validates and drifts exactly as before.
- Under `speed_first`, no reason is hard: the engine writes `hard: false` on every pair, so M9's `hard -> edge` rule stays valid unchanged. The checkpoint "must not contain a hard reason" rule is applied only when `scheduling_mode` is absent or `safety_first` (Python and TS, byte-identical error text).
- `enum ownership`: neither `scheduling_mode` nor `cost_class` is added to the nine enums of `## Enum Ownership (F6/F7/F8 consume, never extend)`; #1164 set this precedent for `kind` and `verdict`.
- Durable record: project `scheduling_mode` and `cost_class` only when present, so the seed-record pin stays byte-identical; the "carries exactly" docstring and rule text gain the optional key.

## 3. `max_concurrency` Defaults and the Runtime Limit

Where the default is set or stated:

- Code: `DEFAULT_MAX_CONCURRENCY = 4` (`scripts/dev_tools/parallel_manifest_contract.py`, accessor `manifest_max_concurrency`, which also returns the default for a malformed value); `PM_DEFAULT_MAX_CONCURRENCY=4` (`.claude/lib/bash/parallel-manifest-validate.sh`, `pm_manifest_max_concurrency`, `--print-max-concurrency`) and its bundle copy.
- Bounds 1..32, booleans rejected: orchestrator invariant 4, planner P2, manifest M4; TS bounds in `parallel-orchestrator-state-core.ts`.
- Prose: `## Concurrency Bound (A7)` and M4 of `.claude/rules/parallel-orchestration.md` (generated from `scripts/harness-generation/sources/rules/parallel-orchestration.md`); `### Seeding procedure` step 6 and `## Manifest Authoring` of `parallel-plan`; `## Parallel Manifest Consumption` of `parallel-orchestrate`. `max_concurrency` also bounds the preparation waves of `## Preparation Fan-Out`.

What "highest value the runtime supports" means here:

- Schema: 32 is the upper bound, described in A7 as a sanity limit, not a capacity limit; A7 records that no repository constraint binds below O(100) worktrees and that GitHub Actions concurrency binds by queuing at roughly 10 to 20 items.
- Claude Code: the sub-agents documentation (code.claude.com/docs/en/sub-agents, read 2026-12-30) states that from v2.1.349 the per-session concurrent subagent limit defaults to 64 on machines with more than 4 GB of memory and 32 otherwise, configurable with `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`, and that excess starts wait ("Concurrent subagent limit reached") rather than fail. The execution-environment brief pins Claude Code 2.1.318; the limit for that version is **[orchestrator to confirm]**. An in-flight item holds at least two subagents (its child `orchestrator` plus one active specialist), so a 64 limit supports about 31 items beside the parallel-orchestrator.
- Machine test-suite lock (#1158): local test gates run one suite per machine, so concurrency above a few items mostly queues at gates; this lowers realized time saved but causes no failure.

Recommendation: default 32 (the schema maximum, which is at or below the runtime limit on a machine above 4 GB). Two implementation options:

- (a) Recommended: change both accessor defaults to 32 and restate A7/M4 ("defaults to the schema maximum, 32"). Churn: the bats cases in `tests/shell/parallel_manifest_validate.bats` that assert `4` for absent or malformed values, the parametrized cases in `tests/scripts/dev_tools/test_parallel_manifest_contract.py` (they reference the constant, so most follow automatically), and the `expected_max_concurrency` values of the absent/malformed fixtures in `tests/fixtures/parallel_manifest_bash/` (a single Grep for `"expected_max_concurrency": 4` matched 56 fixture files; this count is an effort indicator, not a proposed acceptance number, and must be re-derived per fixture because many of those manifests state `max_concurrency` explicitly).
- (b) Keep the accessor default 4 as a legacy-read default and have the planner always write an explicit `max_concurrency: 32` unless told otherwise. Less churn, but A7 would state two defaults.

## 4. Measured Durations and Stated Defaults

Sources in the repository:

- Stage timing evidence: `<feature>/evidence/other/stage-timing.<stamp>.json` (`{issue|issue-num, stage_timing: [{stage, attempt, started_at, ended_at}]}`), written per `orchestrate` skill step "Stage timing (issue #1097)". Stage names include `S4_*`, `S5_atomic_execution`, `S7_feature_review`, `remediation_cycle_<n>`, `S8_create_pr`, `S9_ci_green` (names vary across older files, for example `pr`, `ci`, `feature_review`). Figures are wall-clock including queueing; merge is not captured; files carry no complexity band.
- Report: `scripts/dev-tools/Get-StageTimingReport.ps1` over `StageTiming.psm1` (`Read-StageTimingEvidence`, `Get-StageTimingSummary`, per-stage median `Get-StageTimingMedian`). It lives under `scripts/dev-tools/`, is repository-only, and is not in the push-down payload.
- Pushed-down defaults already in use: `Resolve-EpicProgressStepDefault` in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Durations.ps1` (decision D5): research 13, spec 6, plan 11, preflight 10, execution 5 per task, review 14, pr 3, ci 17, merge 5, main-sync 60, integration-pr 45 minutes, with `Get-EpicProgressMedian`.
- Reconciliation telemetry: `tolerated_overlaps[].observed_resolution.resolution_minutes` on the orchestrator checkpoint (`## Per-Item Merge to Main` "Resolution telemetry write (issue #1013)"); written, never read. It is the direct measurement of reconciliation time for tolerated pairs, but it lives in gitignored checkpoints, so it is available only while a run's checkpoint exists.
- Owner estimates: the 2026-11-09 record above prices append-style overlaps at 0.25 h, separate sections at 0.5 h, one integration pass at 0.75 h, and a remediation pass on the same functions at 1.5 h; item durations were estimated as 1.0 h + 0.1 h per plan task.

Sample (not exhaustive, not for acceptance use): attempt-1 `remediation_cycle_1` durations found by one Grep over `.dev/active/**/stage-timing.*.json`, one value per issue: #1016 118, #1029 51, #1096 35, #1118 51, #1139 40, #1153 53, #1157 110, #1161 54, #1164 3446 (spans idle time), #1244 10, #1251 28 minutes; median 51. Wall-clock outliers such as #1164 make the median, not the mean, the usable statistic.

Recommended stated defaults (used when no measurement exists, and in destinations):

- Time saved: `remaining_minutes(item) = 5 x plan_task_count + 14 + 3 + 17 + 5` (the D5 execution, review, pr, ci, and merge defaults); when the task count is unknown, the existing `band_durations`. Measured medians of `S7_feature_review`, `S8_create_pr`, and `S9_ci_green` replace the corresponding defaults when the evidence holds at least a stated minimum sample count (recommend 5).
- Reconciliation: `read_only` 0; `mergeable` one merge pass, default 15 (the current `separable` weight; the owner's 0.25 h); `remediation` one remediation cycle, default 60, replaced by the measured median of attempt-1 `remediation_cycle_1` durations when at least 5 issues supply one.
- Pair benefit stays `min(remaining_a, remaining_b)` (the shorter item's remaining duration, as the issue states).

Measurement must not be computed by an agent by hand. Recommended: a pure module (proposed `.claude/lib/parallel-admission/ParallelDurationEstimate.psm1`) that turns parsed stage-timing records and plan task counts into the estimates, plus one admission subcommand (`estimate-durations`) that reads `stage-timing.*.json` under the development-docs root through the existing read seam and prints `{remediation_minutes, stage_medians, items: {issue_num: remaining_minutes}, source: measured|default}`. The planner passes the result to the scheduling entry point as per-item `estimated_minutes` and as the run's `remediation_minutes`, and records the values and their source on the planner checkpoint.

## 5. Safety-First Selection

- Owner directive: `scheduling` is an honorable class in the `owner-directives` skill ("Ordering or timing of work within the item"). A directive such as "run this batch safety-first" is recorded by the coordinator (in the parallel checkpoint's `owner_directives` or the coordinator ledger `artifacts/orchestration/owner-directives.jsonl`), relayed in an `Owner directives:` block to `parallel-planner` (or `parallel-orchestrator` for `/parallel-add`), and honored by writing the run setting. The planner checkpoint is not one of the three checkpoint types that carry `owner_directives`, so the decision record lives in the parallel orchestrator checkpoint or the ledger; the planner records its `OWNER-DIRECTIVE-DECISION:` line in its return and decision file. Honoring it changes no hook or gate.
- Run setting: a `/parallel-plan` flag (recommended `--scheduling safety-first|speed-first`, added to `argument-hint`) recorded as manifest `scheduling_mode` and on both checkpoints and the durable record. An owner directive maps to the same setting.
- Precedence: recorded owner directive > flag > default `speed_first`. A `/parallel-add` admission and drift detection use the run's recorded `scheduling_mode`, never the default, so an in-flight run keeps one rule. Absent `scheduling_mode` on an existing checkpoint reads as `safety_first`.
- Mapping to today's rule: `safety_first` calls the existing `decide_pair` / `Get-BlastRadiusPairDecision` / aggregate-cap path with no change, so its edges, costs, benefits, and tolerated overlaps are byte-identical to today on every existing fixture, including `tests/fixtures/blast_radius/historical-runs/*.json` and `tests/fixtures/blast_radius/scheduling/*.json`. `max_concurrency` is independent of the mode (an operator may still set any value 1..32).
- `reuse-edges`: a recorded `scheduling_mode` different from the run's current mode must force recompute (new reason `scheduling_mode_changed`), so a re-seed never reuses edges computed under the other rule.

## 6. Surfaces That Change Together

Hand-edited sources versus generated or mirrored copies:

| Surface | Source (hand-edited) | Generated / mirrored copies | Pinning tests |
| --- | --- | --- | --- |
| Rule | `scripts/harness-generation/sources/rules/parallel-orchestration.md` (sections listed in `parallel-orchestration.json`) | `.claude/rules/parallel-orchestration.md` (generated by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, disposition `generated` in `config/harness-parity-matrix.json`); bundle `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` | `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`; `test_push_down_claude_resource_contracts.py`; `parallel-scheduling-rule-wording.Tests.ps1` |
| Skills `parallel-plan`, `parallel-add`, `parallel-run`, `parallel-orchestrate` | `.claude/skills/<name>/SKILL.md` (disposition `shared`; no `.agents/skills/parallel-*` file exists) | bundle copies under `claude-customizations/.claude/skills/` | `parallel-scheduling-rule-wording.Tests.ps1`; `test_parallel_orchestrator_surface_contracts.py` (parallel-orchestrate must keep exactly 17 `##` headings with the pinned first 13 and last 3; add `###` subsections only); `parallel-gate-wording.Tests.ps1`; resource contracts |
| Agents `parallel-planner`, `parallel-orchestrator` | `.claude/agents/*.md` (native, Claude-only; no Codex variant, Codex has no parallel surface per the parity matrix notes) | bundle copies | parallel-orchestrator must keep exactly the nine `AGENT_HEADINGS`; wording test; resource contracts |
| Scheduling engine | `scripts/dev_tools/_blast_radius_scheduling.py` (reference, 663 lines), `.claude/lib/blast-radius/BlastRadiusScheduling.psm1` (542 lines) | bundle `.psm1` | Pester/pytest parity over shared fixtures |
| Drift | `scripts/dev_tools/_parallel_drift_scheduling.py`, `parallel_drift_detection.py`; `.claude/lib/parallel-drift/ParallelDrift.psm1` (477 lines) | bundle `.psm1` | drift parity suites |
| Validators | `_parallel_state_records.py` (581 lines), `parallel_manifest_contract.py`, `.claude/lib/bash/parallel-manifest-pairs.sh`, `parallel-manifest-validate.sh`; TS `parallel-state-records.ts` (658 lines) | bundle bash copies | `test_parallel_state_scheduling_parity.py`, `parallel-state-scheduling-parity.test.ts`, `test_parallel_manifest_bash_parity.py`, `parallel_manifest_parity.bats` |
| Durable record / admission | `ParallelAdmissionPrecedence.psm1`, `ParallelAdmissionPrecedenceGate.psm1`, `Invoke-ParallelAdmission.ps1` (711 lines) | bundle copies | admission Pester suites; wording test help-content cases |
| Config | `config/blast-radius.json` | bundle `extensions/drm-harness/resources/claude-customizations/config/blast-radius.json` (`conflict_tolerance` must be byte-equal across the two) | `test_blast_radius_config_tolerance_keys.py` (`COMMITTED_CONFLICT_TOLERANCE`), `test_blast_radius_config_parity.py`, `BlastRadius.KeyPartition.Tests.ps1`, `test_push_down_claude_blast_radius_default_tolerance.py`, `blast-radius-default-tolerance.test.ts`, `config-carriage.test-helpers.ts` |
| Pack manifest | `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (lists every new `.claude/lib` file) | n/a | `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (new `Import-Module` targets must be in core) |

Not affected:

- `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` pins `.claude/agents/epic-orchestrator.md`, `.claude/skills/epic-orchestrate/SKILL.md`, and `.claude/hooks/validate-orchestrator-output.ps1`; none is in scope.
- Codex variants and `.agents/skills/`: no parallel surface exists there.
- The execution-environment brief states no scheduling or `max_concurrency` fact; listing a new wording test in its contract-test list is optional (precedent: #1164 decision D8). If the plan adds that listing, all four byte-identical copies change in one task.
- TypeScript push-down derivation (`claude-blast-radius-derive-core.ts`) carries `conflict_tolerance` opaquely, so a new nested member needs no source change; only the pinned test data changes.

## 7. Existing Tests and Launcher Suites

| Suite (launcher name) | Files the change touches or extends |
| --- | --- |
| `pester` | `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1`, `BlastRadiusScheduling.PairCost.Tests.ps1`, `BlastRadiusScheduling.ContractWeight.Tests.ps1`, `BlastRadiusAggregate.Tests.ps1`, `BlastRadiusAccess.Tests.ps1`, `BlastRadius.HistoricalRuns.Tests.ps1`, `BlastRadius.Parity.Tests.ps1`, `BlastRadius.KeyPartition.Tests.ps1`; `tests/scripts/claude-lib/parallel-drift/ParallelDrift.Tests.ps1`, `ParallelDriftAccess.Tests.ps1`, `ParallelDrift.Parity.Tests.ps1`; `tests/scripts/claude-lib/parallel-admission/ParallelAdmissionPrecedence.Tests.ps1`, `ParallelAdmissionPrecedenceGate.Tests.ps1`, `Invoke-ParallelAdmission.Tests.ps1`, `Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1` (and `Invoke-ParallelAdmission.Integration.Tests.ps1`, integration lane, CI only); `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`; `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` |
| `pytest` | `tests/scripts/dev_tools/test_blast_radius_scheduling.py`, `test_blast_radius_scheduling_properties.py`, `test_blast_radius_aggregate.py`, `test_blast_radius_aggregate_properties.py`, `test_blast_radius_historical_runs.py`, `test_blast_radius_access_weights.py`, `test_blast_radius_config_tolerance_keys.py`, `test_blast_radius_config_parity.py`, `test_parallel_drift_scheduling.py`, `test_parallel_drift_detection*.py`, `test_parallel_state_scheduling_parity.py`, `test_validate_parallel_state_tolerated_edge_fields.py`, `test_parallel_manifest_contract.py`, `test_parallel_manifest_bash_parity.py`, `test_parallel_orchestrator_surface_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_claude_blast_radius_default_tolerance.py` |
| `jest-extension` | `extensions/drm-harness/test/lib/validate/parallel-state-scheduling-parity.test.ts`, `parallel-state-tolerated-edge-fields.test.ts`; `extensions/drm-harness/test/lib/push-down/blast-radius-default-tolerance.test.ts`, `blast-radius-derive-tolerance-keys.test.ts`, `config-carriage.test-helpers.ts` |
| `bats` | `tests/shell/parallel_manifest_validate.bats`, `parallel_manifest_parity.bats`, `parallel_payload_only.bats`; `parallel_cohorts.bats` and `parallel_cohorts_parity.bats` are unaffected (no rule in the cohort scripts) |

Shared fixture corpora: `tests/fixtures/blast_radius/scheduling/*.json`, `tests/fixtures/blast_radius/historical-runs/*.json` (replay of recorded runs with pinned before/after edges and cohorts: the natural home for the issue's "replay of a recorded run" condition, adding a `speed_first` section), `tests/fixtures/parallel_state_scheduling/*.json`, `tests/fixtures/parallel_manifest_bash/*.json`, `tests/fixtures/parallel_drift/*.json`, `tests/fixtures/parallel_admission/*.json`.

## 8. Scope Boundary and Dependencies

Out of scope: #1288 (read-only citations counted as writes), #1287 (parallel-orchestrator waits on one child), #1293 (adopting externally launched children). Their designs are not on this branch; their current issue text is **[orchestrator to confirm with `gh issue view`]**.

Dependency on #1288, stated precisely:

- #1294 consumes `blast_radius.paths`, `shared_surfaces`, `contracts`, and the per-item `read_paths` / `separable_paths` exactly as recorded. It changes no extraction, normalization, or detection code.
- If #1288 has landed: fewer cited-only paths reach the radius, so fewer pairs are detected at all; #1294's pricing is unchanged.
- If #1288 has not landed: #1294 still prices one-sided reads at 0 through the existing `read_paths` list (`Invoke-ParallelAdmission.ps1 access-paths`), and in `speed_first` that zero now also applies to a shared surface named in `read_paths` (today a one-sided read of a shared surface stays a hard edge). Cited-only paths that `access-paths` does not classify as reads remain priced as writes; that residual is #1288's to fix.
- Tests for #1294 construct radii and access lists directly in fixtures and do not depend on extraction behavior from either side of #1288.
- If #1288 changes the `read_paths` shape or replaces it, #1294's `read_only` class reads whichever field #1288 lands; the plan should name that file as a merge-conflict point and integrate by merging `main` (never rebasing).
- #1287 is a coordinator-responsiveness fix; a higher default `max_concurrency` increases the number of children the coordinator must merge, so the realized speed gain depends on it, but no #1294 file depends on #1287's code.

## 9. Recommended Design

### Candidate approaches

- **A. Mode switch with a second pricing path (recommended).** Add `scheduling_mode`; `safety_first` routes to today's unchanged functions; `speed_first` routes to a new pure pricing function (class-once reconciliation cost, per-item time saved, no hard override, no aggregate cap). Advantages: safety-first is byte-identical by construction; new logic lives in new modules, so files near the size tiers barely grow; the 2026-11-09 workaround (inflated tolerance) is no longer needed. Limitations: one more parameter threads through drift, admission, and validators.
- **B. Retune configuration only** (raise `tolerance_percent`, lower weights, demote shared surfaces to `append_only_paths`). Rejected: hard classes ignore tolerance, the aggregate cap still binds, it changes today's rule for every run (no safety-first path), drift and re-seed already diverge from run-level values (recorded residual risk), and it is not in units of time.
- **C. Remove hard classes and the cap globally.** Rejected: no way to reproduce today's behavior (AC4), and it rewrites pinned historical expectations.

### Speed-first rule (per detected pair; detection unchanged)

- `time_saved` (recorded as `benefit`) = `min(remaining_minutes(a), remaining_minutes(b))`, `remaining_minutes` = the item's `estimated_minutes` when supplied, else its band duration.
- `reconciliation_cost` (recorded as `cost`) = sum over the distinct classes present, each counted once:
  - `read_only` 0: every overlapping path pair, shared surface, and contract of the pair is named in one side's `read_paths`.
  - `mergeable` (`merge_pass_minutes`, default 15): an append-only path, a separable pair, a path matching the speed-first `regenerated_paths` list (lock files and generated harness targets; `extensions/drm-harness/resources/**` is already append-only), a `possible_overlap` (glob or directory-prefix) pair, or a module-only overlap.
  - `remediation` (`remediation_minutes`, measured median or default 60): a write-write same-file overlap not covered above, a write-write shared surface not covered above, or a shared contract.
- `cost_class` = the highest class present. `hard` = false.
- Verdict: edge iff `tolerance_percent == 0` or `cost * 100 > benefit * tolerance_percent` (committed 100: cost > benefit; a tie runs in parallel). No aggregate cap. An absent `conflict_tolerance` key stays strict in both modes.
- Configuration: one optional member `conflict_tolerance.speed_first` `{merge_pass_minutes, remediation_minutes, regenerated_paths}` read by a new reader that only `speed_first` calls; `config_conflict_tolerance` / `Get-ConfigConflictTolerance` accept the member through the existing optional-member pattern (as `combination_threshold_percent` and `separable` do). Committed in both copies byte-equal.

With the defaults, AC1 holds for every band: read-only 0, mergeable 15, both below the smallest gain (C1 30, or any `estimated_minutes` of at least 39). A same-file write pair costs 60 (or 75 with a mergeable overlap) and is serialized only when the shorter item's remaining duration is below that.

### Files (minimal set)

Code, hand-edited (new modules hold the new logic):

1. `scripts/dev_tools/_blast_radius_speed_first.py` (new): speed-first config reader, class pricing, pair decision.
2. `scripts/dev_tools/_blast_radius_scheduling.py`: `mode` keyword on `schedule_conflict_edges` and `decide_pair`, optional `estimated_minutes` on `SchedulingItem`, accept the optional `speed_first` member; dispatch only.
3. `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` (new): PowerShell port of 1.
4. `.claude/lib/blast-radius/BlastRadiusScheduling.psm1`: `-Mode` on `Get-BlastRadiusConflictEdge` / `Get-BlastRadiusPairDecision`, optional `estimated_minutes` item field, optional member acceptance.
5. `scripts/dev_tools/_parallel_drift_scheduling.py` and `scripts/dev_tools/parallel_drift_detection.py`: pass the checkpoint's `scheduling_mode` and estimates.
6. `.claude/lib/parallel-drift/ParallelDrift.psm1`: same.
7. `scripts/dev_tools/_parallel_state_records.py` and `extensions/drm-harness/src/lib/validate/parallel-state-records.ts`: `scheduling_mode` enum, mode-gated hard-reason rule, `cost_class` enum.
8. `scripts/dev_tools/parallel_manifest_contract.py` and `.claude/lib/bash/parallel-manifest-pairs.sh` (plus `parallel-manifest-validate.sh` for the top-level key): optional `scheduling_mode` and `cost_class`; `DEFAULT_MAX_CONCURRENCY` / `PM_DEFAULT_MAX_CONCURRENCY` 32 under option (a).
9. `.claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1`: project `scheduling_mode` and `cost_class`; `reuse-edges` mode check.
10. `.claude/lib/parallel-admission/ParallelDurationEstimate.psm1` (new) and `Invoke-ParallelAdmission.ps1` (`estimate-durations` subcommand, `-Mode` pass-through for `test-precedence`; the script is at 711 lines, so the subcommand body must stay in the new module and the script grows only by dispatch lines).
11. `config/blast-radius.json`.

Documentation, hand-edited: the rule source, the four parallel skills, the two parallel agents (speed-first default stated in each; the pinned sentence and the "Hard classes are always edges" element of `parallel-scheduling-rule-wording.Tests.ps1` are rewritten to the two-mode wording in the same change).

Copies: generated `.claude/rules/parallel-orchestration.md`; bundle copies of every changed `.claude/` file, of `config/blast-radius.json`, and of the two new `.psm1` files; `core.json` entries for the two new `.psm1` files.

Estimate: about 14 hand-edited code/config files (3 new) and 7 hand-edited documentation sources, plus about 16 copies (generated rule, bundle mirrors, pack manifest), roughly 37 production files in total. PowerShell production files (including bundle copies) and Python production files each exceed three, so the run needs the `large` route (batch-budget exemption under `Test-BatchBudgetLargePathRoute`).

## Rejected Alternatives (brief)

- Configuration-only retune (approach B): no time units for hard classes, no safety-first path, drift divergence.
- Global removal of hard classes and the cap (approach C): cannot reproduce today's behavior.
- New per-edge field names `time_saved_minutes` and `reconciliation_cost_minutes`: duplicate the existing integer-minute `benefit` and `cost`.
- Reading `StageTiming.psm1` from the scheduler: repository-only, not in the push-down payload, and I/O inside a pure module.

## Risks

- File size: `_blast_radius_scheduling.py` 663 lines, `Invoke-ParallelAdmission.ps1` 711, `parallel-state-records.ts` 658, `_parallel_state_records.py` 581, `BlastRadiusScheduling.psm1` 542 (counts from the Read tool's last line number). New logic must go into the new modules; only dispatch lines go into these files. The 800-line hard block applies to all of them; 700 is advisory.
- Batch budget: large route required; bundle copies count.
- Mirror parity: every `.claude/` edit needs its bundle copy in the same task; the rule must be edited at its source and regenerated.
- Heading pins: `parallel-orchestrate` must keep 17 `##` headings and `parallel-orchestrator` its nine; use `###` subsections.
- Drift divergence: drift must use the run's `scheduling_mode`; otherwise a speed-first tolerated pair is reported as newly conflicting and halts an item.
- Wall-clock medians include idle time; the estimator must use medians with a minimum sample count and fall back to defaults.
- More concurrent items increase merge-conflict remediation; `observed_resolution` telemetry should be read back in a follow-up to calibrate `merge_pass_minutes` and `remediation_minutes` (not required by the ACs).
- The 2026-12-10 run that executed three items one at a time is not recorded under `.dev/parallel/` on this branch; its slug, edges, and cause (hard class, cap, summation, or #1287) are **[orchestrator to confirm via `git log` on `origin/parallel/*-plan` branches]**. A replay of it would be the strongest regression case.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion in this research. The counts above (56 fixture files, 11 remediation samples, file line counts, about 37 production files) are effort indicators from a single search each and must not be used as acceptance numbers without a primary and cross-check derivation.

## Testing Implications

- Unit (pytest and Pester, shared fixture corpus): speed-first verdicts for read-only (cost 0), append-only, regenerated, separable, module-only (mergeable), same-file write, shared-surface write, shared-surface one-sided read, and contract pairs; class-once pricing with many append-only files; tie runs in parallel; tolerance 0 strict in both modes; absent `conflict_tolerance` strict in both modes; `estimated_minutes` present and absent.
- Safety-first identity: every existing scheduling, aggregate, and historical-run fixture produces byte-identical output with `mode=safety_first` and with the mode omitted from a legacy call.
- Property tests (hypothesis): speed-first edge set is a subset of detected conflicts; order invariance; symmetry of the pair decision.
- Replay: extend `tests/fixtures/blast_radius/historical-runs/*.json` with a `speed_first` section pinning edges and cohorts; Python and PowerShell must agree on the member set before pinning.
- Admission: `/parallel-add` path under the recorded mode; `reuse-edges` returns `recompute` with `scheduling_mode_changed`; `test-precedence` message uses the speed-first gain.
- Drift: a speed-first tolerated shared-surface pair does not halt; the same pair under safety-first does.
- Validators: Python, TypeScript, and bash cases for `scheduling_mode` and `cost_class` presence, enum errors, and the mode-gated hard-reason rule, with byte-identical error strings.
- Wording: rewrite `parallel-scheduling-rule-wording.Tests.ps1` elements for the two modes and the speed-first default; add the default-concurrency statement.
- Tests create no temporary files; fixtures are read in place.

## Pre-Mortem

- Review checklists: a reviewer may flag a speed-first path that changes today's outputs, or a skill that states the old "Hard classes are always edges" rule; mitigation: safety-first identity tests over every existing fixture, and one task that rewrites the pinned sentence and rule paragraph on all twelve pinned files at once.
- Coverage: the new Python and PowerShell modules and the TS validator change need 85% line coverage (75% branch for Python/TS); mitigation: per-module unit tests with every class and both modes, and the TS change covered by the existing parity test file with new cases; no `coverageThreshold` entry is needed unless a new TS production file is added.
- Mirror parity: a `.claude/` edit without its bundle copy, a hand edit of the generated rule, or a missing `core.json` entry fails the resource, generation, and pack-manifest contract tests; mitigation: each task names source, regenerate step, bundle copy, and `core.json` together, and the plan's final QA runs the contract tests.
- File size: `Invoke-ParallelAdmission.ps1` (711) and `_blast_radius_scheduling.py` (663) can cross 800 if logic is added inline; mitigation: new logic only in new modules, line-count check per task.
- Test isolation: Pester modules imported with `-Force` (for example the scheduling module re-imported by the precedence gate) can leak state between files in one shard; mitigation: import order as documented in `Invoke-ParallelAdmission.ps1`, `Invoke-PoshQCLeakScan` clean, fixtures read in place.
- CI-only behavior: the Linux hook job and case-sensitive paths affect only fixture paths; `Invoke-ParallelAdmission.Integration.Tests.ps1` runs only in CI; mitigation: forward-slash relative fixture paths, no reliance on gitignored `artifacts/` state, no `origin/main` diff in bats.
- Evidence: the speed-first default is a behavior change for every new run and must be called out in the PR with the owner-directed rationale; the measured-duration defaults must cite their evidence files; mitigation: record the replay output and the duration-estimate output as evidence under `<FEATURE>/evidence/other/`.

## Automation Feasibility

Fully automatable. Every change is to repository files (Python, PowerShell, bash, TypeScript, JSON, Markdown) verified by the existing pester, pytest, jest-extension, and bats launcher suites and CI. No third-party UI, credential, or manual step is required. The only external facts (the Claude Code concurrent-subagent limit for the pinned version, the 2026-12-10 run record, and the current text of #1287, #1288, and #1293) are confirmations for the orchestrator, not implementation steps.
