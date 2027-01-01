# Preflight Fixes — Issue #1287 (round two)

Timestamp: 2026-12-31T01-01
Plan: .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
EXIT_CODE: 0
Output Summary: plan validation passed after the fix below; the installed MCP validator also returns ok.

## Fixes (task text and preamble only; no task added, removed, or reordered)

1. Preamble `Invariants every prose task preserves`, write-target bullet | citation correction | The bullet described the retention rule of `test_every_prescribed_parent_write_target_has_a_persona_write_grant` as a write verb with `to`, `into`, or `under` before a path token. `_sentence_write_targets` in `tests/scripts/dev_tools/parallel_orchestrator_permission_seam_support.py` also retains a path token whose immediately preceding word is a write verb (direct-object form), and defines a path token as a backticked span containing `/` and no whitespace. The bullet now states both forms and the path-token shape. The asserted test and its expected outcome are unchanged.

## Round-one resolutions verified (no fix)

- T6 "merges each item" (R4): required verbatim in [P2-T1].
- T9 "at most one per open pull request" (R6): required verbatim in [P2-T1].
- T11 `last_updated` and `completed_steps` (R8): [P2-T1] requires the sentence "Each handled event updates `last_updated` and appends a `completed_steps` entry.", which holds no path token.
- T12 "wake signals only" (R9): required verbatim in [P2-T1].
- [P2-T2] branch-protection clause: rewording keeps the `MERGE_QUEUE_FRAGMENT_PINS` fragment "the queue replaces that `gh pr update-branch` cycle"; step 4's pinned fragment "only after the merge is confirmed by polling and ancestry check" is outside the reworded text and is preserved by the plan's invariant bullet.
