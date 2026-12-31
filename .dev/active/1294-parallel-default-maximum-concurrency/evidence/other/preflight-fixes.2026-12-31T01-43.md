# Preflight Fixes — Issue #1294 (round two)

Timestamp: 2026-12-31T01-43
Plan: .dev/active/1294-parallel-default-maximum-concurrency/plan.2026-12-30T19-37.md
Validator: `scripts/dev_tools/validate_orchestration_artifacts.py plan` (branch-current, Poetry), EXIT_CODE: 0 before and after the fixes.

## Round-One Defects Re-Checked

- P4-T2 wording tokens: AC-22 tokens and the two-mode rule elements are present; one AC-2 clause remains without a token (returned as a substantive defect).
- P1-T5 aggregate fixtures in the PowerShell AC-3 check: resolved.
- P1-T1 remediation-minutes order, built-in defaults, shared-module read_only, first match wins: resolved (fixtures (a) to (d)).
- P1-T3 `hard` on overlaps: resolved (read from the pair decision).
- P2-T1 duration-estimate rule tests: resolved.
- P2-T4 non-object stage-timing roots and CLI `-Mode` pass-through tests: resolved.
- P3-T3 usage text and committed fixture: resolved.

## Fixes Applied In Place

1. [P1-T2] Design citation completion. `PairDecision` in `scripts/dev_tools/_blast_radius_scheduling.py` has no `cost_class` field, and `schedule_conflict_edges` builds both records from the pair decision. Change: the task names an optional trailing `cost_class` on `PairDecision`. Same file; no asserted outcome changes.
2. [P1-T2] Fixture enumeration made explicit. `test_blast_radius_historical_runs.py` (`RUNS`) and `BlastRadius.HistoricalRuns.Tests.ps1` enumerate three historical runs by name. Change: the AC-3 loop names those three runs, and the P4-T1 fixture is pinned by its own `safety_first` section. At the point P1-T2 runs, the set is unchanged.
3. [P1-T5] The same enumeration change as fix 2 for the PowerShell AC-3 identity check.
4. [P2-T2] Mechanism citation correction. `ConvertTo-ParallelSchedulingProjection -OptionalKey` projects list entries only and cannot project a top-level key. Change: top-level `scheduling_mode` is projected through a new optional `-SchedulingMode` parameter, emitted only when supplied; `cost_class` keeps the `-OptionalKey` route. The asserted outcome (AC-19) is unchanged.
5. [P3-T3] Citation completion. The header comment of `.claude/lib/bash/validate-parallel-manifest.sh` names the documented default `4`. Change: the task updates that comment with the usage text. Same file.
6. [P3-T3] Test-name correction. The absent case in `tests/shell/parallel_manifest_validate.bats` is named "the accessors resolve the documented defaults when both keys are absent" and has no "falls back to 4" name. Change: only the boolean and non-integer case names change; all three cases expect `32`.
7. [P4-T3] Citation completion. The rule source paragraph after the `conflict_edges` reason enum states that `tolerated_overlaps` carry no hard reason, which P3-T1 makes conditional on the mode. Change: the task updates that paragraph in the same file. No asserted token changes.

## Substantive Defects Returned (not fixed in place)

See the preflight return: P2-T4 (durable-record `scheduling_mode` producer) and P4-T2 (AC-2 "pass it to the scheduling entry point" clause).
