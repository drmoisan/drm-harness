# `parallel-default-maximum-concurrency` — User Story

- Issue: #1294
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-30T19-37
- Work Mode: full-feature
- Spec: `.dev/active/1294-parallel-default-maximum-concurrency/spec.md`

## Story Statement

- As the repository owner running a parallel batch, I want the planner to run items concurrently unless reconciling their overlap would take longer than running them in sequence, so that a batch finishes in the least wall-clock time without restating the instruction in every run.
- As the repository owner, I want to select a safety-first mode for a specific run with a flag or an owner directive, so that I can still choose today's conservative scheduling when a batch warrants it.
- As a reviewer of a completed run, I want every pair decision recorded with its time saved, its reconciliation cost, its cost class, and its verdict in minutes, so that I can check why two items were or were not serialized.

## Problem / Why

The owner's standing instruction is that parallel runs prioritize speed: execute as many items concurrently as possible, and serialize two items only when the expected time to reconcile their overlapping changes exceeds the time that running them in sequence would add.

Issue #1164 moved the scheduling estimates to integer minutes, but the current rule still serializes items whose overlap would take minutes to reconcile:

- A shared surface or a shared contract is an edge at every tolerance, even when one side only reads the surface.
- Cost is summed per overlapping path, so many append-only or mirrored files outweigh a small item's gain although one merge pass reconciles them.
- The aggregate cap promotes tolerated overlaps to edges.
- Gain uses band durations of 30 to 180 minutes, while measured item durations are hours.
- `max_concurrency` defaults to 4.
- No run setting selects between today's rule and a speed-first rule.

The owner restated the instruction in runs on 2026-10-10 and 2026-11-09. In the 2026-11-09 run, raising `tolerance_percent` to 21625 was needed to defeat the aggregate cap, and pairs priced by the owner at 0.25 h to 1.5 h of merge time against 2.9 h to 5.1 h of gain stayed serialized as hard classes. A run on 2026-12-10 executed three unrelated items one at a time against an explicit instruction to run them concurrently.

## Personas & Scenarios

- Persona: Repository owner and operator of parallel runs
  - Runs batches of independent bug fixes and features through `/parallel-plan` and `/parallel-run`.
  - Cares about total wall-clock time to merge the batch.
  - Constraint: each item still passes its own review, CI, and merge to `main`; overlapping items are integrated by merging `main` into the later item, never by rebasing.
  - Frustration: items that would merge in minutes are serialized by hard classes and the aggregate cap, and the instruction to parallelize has to be restated and worked around.
- Persona: Reviewer of a parallel run
  - Reads the manifest, checkpoint, and `parallel-scheduling.json` after the run.
  - Cares that each serialization is justified by stated numbers.
- Scenario: Speed-first batch
  - The owner runs `/parallel-plan` with several issues and no scheduling flag.
  - The planner resolves `speed_first`, estimates each item's remaining minutes from its plan task count and measured stage durations, and prices each detected pair by reconciliation class.
  - Items that share only read-only, append-style, or regenerated files land in the same cohort; a pair that rewrites the same function is serialized only when one remediation cycle exceeds the shorter item's remaining time.
  - The owner sees the decisions, with minutes and cost classes, in the manifest's `pair_decisions`.
- Scenario: Safety-first batch
  - The owner records an owner directive "run this batch safety-first", or passes `--scheduling safety-first`.
  - The planner records `scheduling_mode: safety_first`, and the run's edges are the same as the pre-#1294 rule produces.
  - A later `/parallel-add` and drift detection in that run use `safety_first`.
- Scenario: Mid-run admission
  - During a speed-first run, the owner adds an item with `/parallel-add`.
  - The admission prices the new item's pairs under the run's recorded `speed_first` mode, not under the default of a new run.

## Acceptance Criteria

- [ ] With no owner directive or flag selecting otherwise, a newly planned run records `scheduling_mode: speed_first`, and items whose overlaps are only one-side reads, append-only paths, regenerated paths, both-sides separable paths, glob or directory-prefix overlaps, or module-only overlaps are tolerated overlaps placed in the same cohort (spec AC-1, AC-2, AC-4).
- [ ] Under `speed_first`, a shared surface or shared contract no longer forces an edge: each pair is priced once per reconciliation class (`read_only` 0, `mergeable` one merge pass, `remediation` one remediation cycle), records `hard: false`, and is kept sequential only when its reconciliation cost exceeds the shorter item's remaining minutes; there is no aggregate cap (spec AC-5, AC-6, AC-7, AC-8, AC-10).
- [ ] Every speed-first edge at the committed `tolerance_percent` 100 records the time saved (`benefit`) and the reconciliation cost (`cost`) in integer minutes, with `cost` greater than `benefit`, and every speed-first pair decision on the checkpoints, the manifest, and `parallel-scheduling.json` carries both estimates, the `cost_class`, and the verdict (spec AC-9, AC-17, AC-18, AC-19).
- [ ] Item remaining minutes and the remediation-cycle cost use medians of measured stage-timing durations when at least 5 distinct issues supply them, and the stated defaults (5 minutes per plan task, review 14, pr 3, ci 17, merge 5, remediation 60, merge pass 15) otherwise, with each value's source reported as `measured` or `default` (spec AC-11, AC-12, AC-13).
- [ ] An owner directive of class `scheduling` or the `--scheduling safety-first` flag selects `safety_first`, whose edges, tolerated overlaps, costs, and benefits equal the pre-#1294 output on every existing scheduling, aggregate, and historical-run fixture; a record without `scheduling_mode` is read as `safety_first` (spec AC-1, AC-3).
- [ ] A running run keeps its recorded mode: `/parallel-add` admission, `test-precedence`, and drift detection use the checkpoint's `scheduling_mode`, and `reuse-edges` recomputes with reason `scheduling_mode_changed` when the recorded mode differs from the current one (spec AC-14, AC-15, AC-16).
- [ ] A replay of the recorded 2026-11-09 run shows every detected pair tolerated and every item in the same cohort under `speed_first`, beside the `safety_first` result of today's rule, with Python and PowerShell in agreement (spec AC-20).
- [ ] A manifest without a valid `max_concurrency` runs with the schema maximum, 32, in the Python and bash accessors, and the bounds of 1 through 32 are unchanged (spec AC-21).
- [ ] The `parallel-plan` and `parallel-orchestrate` skills and the `parallel-planner` and `parallel-orchestrator` agents state the speed-first default and how to select safety-first; the rule states both modes and the default concurrency of 32; generated and mirrored copies match their sources (spec AC-22, AC-23).

## Non-Goals

- Fixing read-only citations counted as writes (#1288), coordinator responsiveness while children finish (#1287), or #1293. The spec's `## Dependencies` section states what #1294 assumes about #1288.
- Changing conflict detection, radius extraction, or write-intent extraction.
- Changing cohort colouring (`compute-cohorts.sh`, `compute-concurrency-batches.sh`), the recomputation-parity check, or the cohort barrier hook; they re-colour or read recorded edges.
- Changing issue-combination pricing (`find_combinations` / `Get-BlastRadiusCombination`), which keeps today's rule in both modes.
- Calibrating `merge_pass_minutes` or `remediation_minutes` from `tolerated_overlaps[].observed_resolution` telemetry (follow-up).
- Probing the runtime's concurrent-subagent limit at run time; the default of 32 is a stated value.
- Changing the integration method: overlapping items are still integrated by merging `main` into the later item, never by rebasing.
