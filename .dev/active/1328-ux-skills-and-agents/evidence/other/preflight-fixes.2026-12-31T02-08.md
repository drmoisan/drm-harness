# Preflight Fixes - Issue #1328 (round two)

Timestamp: 2026-12-31T02-08
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. `## Design Decisions Carried Into This Plan` | ordering of expected failures (validator-blind) | Added one preamble bullet naming the repository-wide gates that fail in task checks while generation, bundle copies, and pack-manifest entries are incomplete: `HarnessParityMatrix.RepoGate.Tests.ps1` (`committed matrix has no violation against the live inventory`) until [P1-T8]; `HarnessGeneration.RepoGate.Tests.ps1` (`reports no drift for any generated target in the working tree`) from [P1-T4] or [P1-T6] until [P1-T7]; `test_codex_full_migration_inventory.py` (`test_all_repo_agent_skills_are_bundled_and_identical`) and `test_push_down_codex_and_agents_resource_contracts.py` until [P1-T7]; both pack-manifest completeness tests from [P1-T7] until [P1-T9]; and, in Phase 2, `HarnessParityMatrix.RepoGate.Tests.ps1` and `test_push_down_claude_pack_manifest_completeness.py` from [P2-T1] until [P2-T3]. Each is recorded by test name in task-check evidence, and the [P1-T12] and [P2-T4] gates require each to pass. No task, file set, or acceptance condition changed.
2. [P1-T10] | literal clarification (asserted value left to executor selection) | The `## Not Consent` label test named no label text, while [P1-T1] and [P1-T2] require authoring "exactly the label text listed there". Stated the seven labels from the spec's `## Not Consent` item list: `Agent recommendation:`, `Planning directive:`, `Owner-directive block:`, `Validator success:`, `Hash existence:`, `Approval of a different candidate:`, `Reviewer output:`. The asserted items are those the spec enumerates; the meaning of the assertion is unchanged.

Validation after fixes: `poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan` exited 0 (run with `VIRTUAL_ENV` unset).
