# Preflight Fixes — Issue #1287 (merged tree, round one)

Timestamp: 2026-12-31T22-49
Plan: .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
Command: python3 scripts/dev_tools/validate_orchestration_artifacts.py plan .dev/active/1287-parallel-coordinator-blocks-on-one-child/plan.2026-12-30T19-33.md
EXIT_CODE: 0
Output Summary: plan validation passed after the fixes below; 20 canonical tasks, 99 physical lines. Substantive defects are returned in the preflight reply, not fixed here.

## Fixes (preamble only; no task added, removed, or reordered)

1. Preamble `Existing tests that read the edited files, and their disposition:` | citation completeness | Added seven existing suites that read the edited files, each unchanged because unaffected: `test_push_down_issue_824_follow_ups.py` and `test_scratch_location_contracts.py` under `tests/scripts/dev_tools/`; `subagentstop-envelope-orchestrator-family.Registration.Tests.ps1` and `mcp-tool-name-matchers.Tests.ps1` under `tests/scripts/claude-hooks/`; `parallel-gate-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, and `policy-toolchain-naming.Tests.ps1` under `tests/scripts/claude-runtime/`. The phase-gate selection rule reads this list, so the seven files join the phase-gate unions.
2. Same paragraph, search statement | citation correction | `await_item` appears in no test file; only `run_in_background` appears in `test_epic_orchestrate_main_sync_contract.py`. The former text attributed both to that file.
