# Task Check: [P3-T1]

Timestamp: 2026-12-31T18-36

## Changed files

- New `scripts/dev_tools/_parallel_state_scheduling_fields.py` and `extensions/drm-harness/src/lib/validate/parallel-state-scheduling-fields.ts`. Both define `validate_scheduling_fields` / `validateSchedulingFields` and `hard_reason_rule_applies` / `hardReasonRuleApplies`. The validated fields are top-level `scheduling_mode` (enum `safety_first`, `speed_first`), top-level `duration_estimates` (must be an object; `remediation_minutes` an integer of 1 or more, `remediation_source` enum `measured`, `default`), `items[].estimated_minutes` (an integer of 1 or more, booleans rejected), and `cost_class` (enum `read_only`, `mergeable`, `remediation`) on `conflict_edges[]` and `tolerated_overlaps[]`. Every check is presence-gated. Enum errors use the shared `enum_error` / `enumError` format. Integer errors use the existing "must be a ... integer; found: <repr>." format with "positive integer".
- `scripts/dev_tools/_parallel_state_records.py` and `extensions/drm-harness/src/lib/validate/parallel-state-records.ts`: dispatch lines. `validate_scheduling_decisions` / `validateSchedulingDecisions` passes `reject_hard=hard_reason_rule_applies(state)` to the tolerated-overlap check and appends the field errors last. The `HARD_EDGE_REASONS` rule applies only when `scheduling_mode` is absent (or null) or `safety_first`. An out-of-enum mode is reported by its enum error and does not apply the rule.
- `extensions/drm-harness/jest.config.cjs`: a `coverageThreshold` entry for `./src/lib/validate/parallel-state-scheduling-fields.ts`, set to 85 lines and 75 branches, the same as the `parallel-state-records.ts` entry.
- 14 new corpus fixtures under `tests/fixtures/parallel_state_scheduling/`: `accept-planner-speed-first-fields-valid`, `accept-speed-first-hard-reason-tolerated`, `reject-overlap-hard-reason-safety-first`, `reject-scheduling-mode-out-of-enum`, `reject-duration-estimates-not-an-object`, `reject-remediation-minutes-{zero,boolean,not-integer}`, `reject-remediation-source-out-of-enum`, `reject-item-estimated-minutes-{zero,boolean,not-integer}`, `reject-edge-cost-class-out-of-enum`, `reject-overlap-cost-class-out-of-enum`. They were generated from existing cases by SCRATCH/issue-1294-gen-state-fixtures.py, with `expected_errors` from the Python validator. The TypeScript lane reproduces them byte for byte. `reject-overlap-hard-reason.json` is unchanged and keeps its message.
- Tests: new `tests/scripts/dev_tools/test_parallel_state_scheduling_fields.py` and `extensions/drm-harness/test/lib/validate/parallel-state-scheduling-fields.test.ts`. `test_parallel_state_scheduling_parity.py` and `parallel-state-scheduling-parity.test.ts` are extended with a check that every issue #1294 case is in the corpus. `test_validate_parallel_state_tolerated_edge_fields.py` and `parallel-state-tolerated-edge-fields.test.ts` are unchanged.

## Selection and rule

The named tests, plus every pytest and Jest file that imports a changed validator module or validates a planner or orchestrator checkpoint. That is 19 pytest files and 14 Jest suites; both lists are in the commands below.

## Static

- Python: `sh SCRATCH/issue-1294-pystatic.sh <4 py files>` exited 0. The first pass let Black rewrite the new files; the second pass reported "4 files left unchanged.", Ruff "All checks passed!", and Pyright 0 errors.
- TypeScript: `npx prettier --write` on the 5 changed files (one test file rewritten), then `sh SCRATCH/issue-1294-static.sh typescript`: prettier=0, eslint=0, tsc=0, tsc-test=0.

## Tests

- pytest: `sh artifacts/issue-1294-retry2.sh p3t1-pytest pytest <19 files> --cov=scripts.dev_tools._parallel_state_scheduling_fields --cov=scripts.dev_tools._parallel_state_records --cov-branch`. EXIT_CODE 0, 618 passed. `_parallel_state_scheduling_fields.py` 56/56 lines, 24/24 branches. `_parallel_state_records.py` 193/193 lines, 96/96 branches.
- Jest: `sh artifacts/issue-1294-retry2.sh p3t1-jest-nocov jest-extension --testPathPattern <14 suites>`. EXIT_CODE 0, 14 suites, 458 passed. An earlier run with `--coverage --collectCoverageFrom "src/lib/validate/parallel-state-*.ts"` also passed every test, with `parallel-state-scheduling-fields.ts` and `parallel-state-records.ts` at 100% lines and branches. It exited 1 only because the per-file `coverageThreshold` entries of files outside the collection report "Coverage data ... was not found", which is a selection-run artifact, not a defect.
- The launcher ran with `XDG_STATE_HOME=<worktree>/artifacts/test-state` per owner directive OD-5, which gives a per-worktree lock.

## Acceptance

- AC-17 is verified: both ports accept the well-formed fields and reject out-of-enum, non-integer, boolean, and below-1 values with byte-identical strings over the shared corpus. They accept a hard-reason tolerated overlap under `speed_first` and reject it with the existing message when the mode is absent or `safety_first`.
- File sizes: `_parallel_state_records.py` 601 and `parallel-state-records.ts` 677, both below 700. The new modules are 198 and 224 lines; the new tests are 323 and 299.
