# Preflight Fixes — Issue #1287 (merged tree, round two)

Timestamp: 2026-12-31T22-57
Plan: .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
Command: python3 scripts/dev_tools/validate_orchestration_artifacts.py plan .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
EXIT_CODE: 0
Output Summary: plan validation passed after the fixes below; 20 canonical tasks, 99 physical lines. No task was added, removed, or reordered, and no asserted value changed.

## Fixes (preamble only)

1. Preamble `Existing tests that read the edited files, and their disposition:` | citation completeness | Added two existing suites that read the `AGENT` frontmatter, each unchanged because unaffected: `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` (hook commands of each manifested agent) and `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1` (hook registrations inventoried from the real tree). The phase-gate selection rule reads this list, so both join the phase-gate unions.
2. `## Pre-Mortem`, `Test isolation` bullet | environment precondition | Stated that the full Pester runs of [P0-T2] and [P4-T2] need an interpreter named `python` or `py` on `PATH`. The recorded runs of issue #1288 in this worktree (`pester-baseline.2026-12-31T16-13.md` and `pester-final.2026-12-31T17-37.md`) each have one failure for that reason, which also prevents the merged JUnit and coverage files that [P0-T2] reads. `review-rerun.2026-12-31T17-55.md` of the same issue records the failing case passing with a `python` link on `PATH` in a selection run. The acceptance conditions of both tasks are unchanged. A full run with the link has not been recorded.
