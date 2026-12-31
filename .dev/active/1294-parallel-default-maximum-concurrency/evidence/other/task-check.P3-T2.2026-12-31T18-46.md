# Task Check: [P3-T2]

Timestamp: 2026-12-31T18-46

## Changed files

- `scripts/dev_tools/parallel_manifest_contract.py`: `VALID_COST_CLASSES` and `VALID_SCHEDULING_MODES` were added. `_pair_field_errors` checks an optional `cost_class` after the verdict rule. The new `_validate_scheduling_mode` (M10) runs last in `validate_parallel_manifest_text`. Both are key-gated and use `enum_error`. M9's rule `hard: true requires verdict: edge` is unchanged.
- `.claude/lib/bash/parallel-manifest-pairs.sh`: `PM_VALID_COST_CLASSES` and the optional `cost_class` check at the end of `pm_pair_fields` were added.
- `.claude/lib/bash/parallel-manifest-validate.sh`: `PM_VALID_SCHEDULING_MODES` and `pm_validate_scheduling_mode` (M10) were added, called last in `pm_validate_text`, and the header was updated. Both bundle copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/bash/` were re-copied; `cmp` shows they are identical.
- Fixtures were added to `tests/fixtures/parallel_manifest_bash/`: `manifest_m10_valid_scheduling_mode.json`, `manifest_m10_invalid_scheduling_mode.json`, `manifest_m9_valid_cost_class.json`, and `manifest_m9_cost_class_out_of_enum.json`. They are built from `manifest_m9_valid_pair_decisions.json`, and `expected_errors` comes from the Python authority (SCRATCH/issue-1294-gen-manifest-fixtures.py). The bash lane reproduces them byte for byte.
- `tests/scripts/dev_tools/test_parallel_manifest_contract.py` gains M10 cases (each mode accepted; absent yields no error; unknown, null, boolean, and integer rejected) and M9 `cost_class` cases (each member accepted; out of enum rejected; hard still requires edge).

## Selection and rule

The named tests, plus every test that imports `parallel_manifest_contract` or sources the bash validators: `test_parallel_manifest_bash_parity.py`, `test_parallel_manifest_contract.py`, `test_parallel_manifest_contract_m8.py`, and `test_validate_parallel_planner_state_bounds.py`. The bats files are `parallel_manifest_parity.bats` and `parallel_manifest_validate.bats`. The bundle-copy checks are `test_push_down_claude_resource_contracts.py` and `test_push_down_claude_pack_manifest_completeness.py`.

## Static

- Python: `sh SCRATCH/issue-1294-pystatic.sh <2 files>` exited 0. Black reported "2 files left unchanged.", Ruff passed, and Pyright reported 0 errors.
- bash: `bash scripts/bash/shell-qc.sh check` (shfmt diff and shellcheck) exited 0 with 0 findings.

## Tests

- pytest: `sh artifacts/issue-1294-retry2.sh p3t2-pytest pytest <6 files> --cov=scripts.dev_tools.parallel_manifest_contract --cov-branch` exited 0 with 286 passed and 5 skipped. The 5 skips are pre-existing M1 fixtures with no accessor expectation. `parallel_manifest_contract.py` covers 181/181 lines and 88/88 branches.
- bats: the launcher `bats` suite (`shell-qc.sh test`) takes no file selection, so the whole suite ran as a superset of the two named files. `sh artifacts/issue-1294-retry2.sh p3t2-bats bats` exited 0: 1..815, 815 ok, 0 not ok. The BW01 warnings come from the pre-existing exit-127 stubs.
- The launcher ran with `XDG_STATE_HOME=<worktree>/artifacts/test-state`, per owner directive OD-5.

## Acceptance

- AC-18 is verified. Both validators accept `scheduling_mode` and `pair_decisions[].cost_class` in their enums and reject out-of-enum values under M10 and M9 with byte-identical messages. The corpus fixtures without either key report no additional errors: every pre-existing fixture is unchanged and passes.
- File sizes: `parallel_manifest_contract.py` 641, `parallel-manifest-validate.sh` 325, `parallel-manifest-pairs.sh` 151, `test_parallel_manifest_contract.py` 592.
