# Preflight Fixes

Timestamp: 2026-12-31T02-13
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md

Confirming preflight (round two). The entry below is a trivial in-place fix to task text. No task was added, removed, or reordered. The plan was validated after the fix with the installed MCP validator (`artifact_type: "plan"`) and with the branch-current Python CLI.

## Fixes

1. P6-T11 | phase-gate union completion | The union omitted `test_push_down_claude_pack_manifest_completeness.py` and `test_push_down_codex_and_agents_pack_manifest_completeness.py`, which P6-T4 names in its own acceptance and which read the two `core.json` manifests that Phase 6 changes. Both files were added to the pytest list. The task now also states that the named files are the minimum and that the union holds every other contract suite that the test-selection rule of `## Test Cadence (Mandatory)` derives for the registry, settings, config, manifest, matrix, and brief paths that Phase 6 changes. Other suites read those paths without being named (for example `docs-authoring-roles.Registration.Tests.ps1`, `owner-directive-pass-down.Registration.Tests.ps1`, and `mcp-tool-name-matchers.Tests.ps1`, which compare a registry with its bundle copy, and the brief wording suites listed in `## Contract Tests That Pin Mirrored Files`). The acceptance condition (one clean pass over the union, no `[expect-fail]` tag left) is unchanged.

## Substantive defect returned, not fixed

- P2-T2, P2-T4 (AC-10, DD-5): no test fails when a capture hook reads an environment variable for the store location. P1-T2 scans only the library module text. Adding the check to the hook suites adds an assertion, so it was not made in place.
