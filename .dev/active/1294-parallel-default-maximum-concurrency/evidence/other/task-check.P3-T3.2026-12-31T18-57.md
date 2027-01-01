# Task Check: [P3-T3]

Timestamp: 2026-12-31T18-57

## Changed files

- `scripts/dev_tools/parallel_manifest_contract.py`: `DEFAULT_MAX_CONCURRENCY = 32`. The module docstring and the `manifest_max_concurrency` docstring named the default `4` and now name `32`. This is a mechanical consistency micro-action in the file the plan names.
- `.claude/lib/bash/parallel-manifest-validate.sh`: `PM_DEFAULT_MAX_CONCURRENCY=32`.
- `.claude/lib/bash/validate-parallel-manifest.sh`: the usage text is now `--print-max-concurrency   Print the resolved fan-out cap (default: 32).`, and the header comment names the documented defaults `closed` and `32`.
- The bundle copies of both bash files under `extensions/drm-harness/resources/claude-customizations/.claude/lib/bash/` were re-copied and are byte-identical.
- New fixture `tests/fixtures/parallel_manifest_payload/parallel-default-concurrency.md`. It is the `parallel.md` manifest without its `max_concurrency` line, with slug `payload-default-concurrency`.
- `tests/shell/parallel_manifest_validate.bats`:
  - The absent case, the boolean case, and the non-integer case now expect `32`.
  - The boolean and non-integer case names now say "falls back to 32".
  - A new case, "the CLI resolves the default cap of 32 for a manifest without max_concurrency", checks that `validate-parallel-manifest.sh` exits 0 silently for the new fixture and that `--print-max-concurrency` prints `32` (AC-21).

## Fixture derivation

- Command: `grep -l '"expected_max_concurrency": 4' tests/fixtures/parallel_manifest_bash/*.json`. It matched 60 files.
- Filter: `grep -L 'max_concurrency: 4'` over those 60 files, which keeps the files whose manifest does not state `max_concurrency: 4`.
- Result: 3 files, `manifest_accessor_defaults_absent.json`, `manifest_m4_boolean_rejected.json`, and `manifest_m4_non_integer.json`. This is the set the spec names. In each, `expected_max_concurrency` is now 32.
- The four P3-T2 fixtures state `max_concurrency: 4` and are unchanged.

## Unchanged, as the plan states

`test_parallel_manifest_contract.py` references the constant. The fixtures and builders that state `max_concurrency: 4` explicitly, the bounds checks, and the `--print-max-concurrency` cases over `parallel.md` that expect `4` (in `parallel_manifest_validate.bats` and `parallel_payload_only.bats`) are also unchanged.

## Static

- Python: `sh SCRATCH/issue-1294-pystatic.sh scripts/dev_tools/parallel_manifest_contract.py` gave black=0, ruff=0, pyright=0.
- bash: `bash scripts/bash/shell-qc.sh check` gave 0.

## Tests

- pytest: `sh artifacts/issue-1294-retry2.sh p3t3-pytest pytest test_parallel_manifest_bash_parity.py test_parallel_manifest_contract.py test_push_down_claude_resource_contracts.py test_push_down_claude_pack_manifest_completeness.py` gave EXIT_CODE 0: 255 passed, and 5 skipped (pre-existing M1 fixtures with no accessor expectation).
- bats: the launcher `bats` suite takes no file selection, so the full suite ran. It is a superset of `parallel_manifest_validate.bats`, `parallel_manifest_parity.bats`, and `parallel_payload_only.bats`. `sh artifacts/issue-1294-retry2.sh p3t3-bats bats` gave EXIT_CODE 0: 1..816, 816 ok, 0 not ok. Cases 167, 170, 171, and 175 are the changed and added cases.
- The launcher ran with `XDG_STATE_HOME=<worktree>/artifacts/test-state` (owner directive OD-5).

## Acceptance

AC-21 is verified:
- An absent, boolean, or non-integer `max_concurrency` resolves to 32 in Python, in bash, and through `--print-max-concurrency`.
- Explicit values are returned unchanged (`parallel.md` prints 4, and the present-value case prints 32).
- The 1 through 32 bounds checks still reject out-of-range values (the case with 33).
